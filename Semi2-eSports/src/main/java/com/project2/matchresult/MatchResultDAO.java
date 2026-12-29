package com.project2.matchresult;
import com.project2.db.Project2DB;
import com.project2.match.*;
import com.project2.ranking.*;
import java.sql.*;
import java.util.*;
public class MatchResultDAO {
	Connection conn;
	ResultSet rs;
	PreparedStatement ps;
	
	//**랭킹 관리//
	public ArrayList<RankingDTO> getRankingByGame(int gameIdx) {
		ArrayList<RankingDTO> list = new ArrayList<RankingDTO>();

		String sql = "SELECT t.team_idx, t.team_name, t.team_logo, "
				+ "       COUNT(DECODE(mr.winner_team_idx, t.team_idx, 1)) AS wins, "
				+ "       COUNT(DECODE(mr.result_idx, NULL, NULL, DECODE(mr.winner_team_idx, NULL, 1))) AS draws, "
				+ "       COUNT(CASE WHEN mr.result_idx IS NOT NULL AND mr.winner_team_idx <> t.team_idx THEN 1 END) AS losses "
				+ "FROM TEAM t "
				+ "LEFT JOIN MATCH_SCHEDULE ms ON t.team_idx IN (ms.team1_idx, ms.team2_idx) AND ms.game_idx = ? AND ms.status = '종료' "
				+ "LEFT JOIN MATCH_RESULT mr ON mr.match_idx = ms.match_idx "
				+ "WHERE t.game_idx = ? "
				+ "GROUP BY t.team_idx, t.team_name, t.team_logo";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setInt(1, gameIdx);
			pstmt.setInt(2, gameIdx);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					RankingDTO dto = new RankingDTO();
					int wins = rs.getInt("wins");
					int draws = rs.getInt("draws");
					int losses = rs.getInt("losses");

					dto.setTeamIdx(rs.getInt("team_idx"));
					dto.setTeamName(rs.getString("team_name"));
					dto.setTeamLogo(rs.getString("team_logo"));
					dto.setWins(wins);
					dto.setDraws(draws);
					dto.setLosses(losses);
					dto.setPoints(wins * 3 + draws);
					list.add(dto);
				}
			}

			for (int i = 0; i < list.size() - 1; i++) {
				for (int j = i + 1; j < list.size(); j++) {
					RankingDTO a = list.get(i);
					RankingDTO b = list.get(j);

					boolean swap = false;

					if (a.getPoints() != b.getPoints()) {
						swap = a.getPoints() < b.getPoints(); // 승점 큰 게 앞
					} else if (a.getWins() != b.getWins()) {
						swap = a.getWins() < b.getWins(); // 승수 큰 게 앞
					} else if (a.getLosses() != b.getLosses()) {
						swap = a.getLosses() > b.getLosses(); // 패수 적은 게 앞
					} else {
						swap = a.getTeamIdx() > b.getTeamIdx(); // 팀 번호 작은 게 앞
					}

					if (swap) {
						list.set(i, b);
						list.set(j, a);
					}
				}
			}

			for (int i = 0; i < list.size(); i++) {
				list.get(i).setRank(i + 1);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}

		return list;
	}
	
	//관리자 페이지 승점입력
	public int insertMatchResult(MatchResultDTO dto, List<Integer> sets) {
	    int result = 0;
	    PreparedStatement checkPs = null;
	    PreparedStatement insertPs = null;

	    try {
	        conn = com.project2.db.Project2DB.getConn();

	        // 1. 경기결과 중복 방지
	        String checkSql = "SELECT COUNT(*) FROM match_result WHERE match_idx = ?";
	        checkPs = conn.prepareStatement(checkSql);
	        checkPs.setInt(1, dto.getMatch_idx());
	        rs = checkPs.executeQuery();

	        if (rs.next() && rs.getInt(1) > 0) {
	            return -2;
	        }

	        // 여기부터 두 작업을 하나로 묶음
	        conn.setAutoCommit(false);

	        // 2. 경기결과 INSERT
	        String insertSql =
	            "INSERT INTO match_result (result_idx, match_idx, team1_score, team2_score, winner_team_idx) " +
	            "VALUES (seq_match_result.nextval, ?, ?, ?, ?)";
	        insertPs = conn.prepareStatement(insertSql);
	        insertPs.setInt(1, dto.getMatch_idx());
	        insertPs.setInt(2, dto.getTeam1_score());
	        insertPs.setInt(3, dto.getTeam2_score());

	        Integer winnerIdx = dto.getWinner_team_idx();
	        if (winnerIdx == null || winnerIdx == 0) {
	            insertPs.setNull(4, java.sql.Types.NUMERIC);
	        } else {
	            insertPs.setInt(4, winnerIdx);
	        }

	        result = insertPs.executeUpdate();

	        // 3. 경기일정의 점수와 상태 UPDATE
	        String updateSql = "UPDATE match_schedule SET status = '종료' WHERE match_idx = ?";
	        try (PreparedStatement up = conn.prepareStatement(updateSql)) {
	            up.setInt(1, dto.getMatch_idx());
	            up.executeUpdate();
	        }
	        
	        String setSql = "INSERT INTO match_set_result (set_result_idx, match_idx, set_no, winner_team_idx) VALUES "
	                + "(seq_match_set_result.nextval, ?, ?, ?)";
			  try (PreparedStatement sp = conn.prepareStatement(setSql)) {
			      for (int i = 0; i < sets.size(); i++) {
			          sp.setInt(1, dto.getMatch_idx());
			          sp.setInt(2, i + 1);
			          sp.setInt(3, sets.get(i));
			          sp.executeUpdate();
			      }
			  }

	        conn.commit();   // 둘 다 성공하면 저장
	        return result;

	    } catch (Exception e) {
	        e.printStackTrace();
	        try { if (conn != null) conn.rollback(); } catch (SQLException ignore) {}
	        return -1;
	    } finally {
	        try {
	            if (rs != null) rs.close();
	            if (checkPs != null) checkPs.close();
	            if (insertPs != null) insertPs.close();
	            if (conn != null) conn.close();
	        } catch (Exception e2) {
	            e2.printStackTrace();
	        }
	    }
	}
	
	//**최근전적 조회
	public ArrayList<MatchDTO> getRecentMatchesByTeam(int teamIdx, int limit) {
	    ArrayList<MatchDTO> list = new ArrayList<>();

	    String sql =
	        "SELECT * FROM ( " +
	        "  SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, " +
	        "         m.match_date, m.round_name, m.best_of, m.status, " +
	        "         m.team1_score, m.team2_score, " +
	        "         t1.team_name AS team1_name, t1.team_logo AS team1_logo, " +
	        "         t2.team_name AS team2_name, t2.team_logo AS team2_logo, " +
	        "         mr.result_idx, mr.winner_team_idx " +
	        "  FROM MATCH_SCHEDULE m " +
	        "  JOIN MATCH_RESULT mr ON m.match_idx = mr.match_idx " +
	        "  LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx " +
	        "  LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx " +
	        "  WHERE m.status = '종료' " +
	        "    AND (m.team1_idx = ? OR m.team2_idx = ?) " +
	        "  ORDER BY m.match_date DESC, m.match_idx DESC " +
	        ") WHERE ROWNUM <= ?";

	    try (Connection conn = com.project2.db.Project2DB.getConn();
	         PreparedStatement pstmt = conn.prepareStatement(sql)) {

	        pstmt.setInt(1, teamIdx);
	        pstmt.setInt(2, teamIdx);
	        pstmt.setInt(3, limit);

	        try (ResultSet rs = pstmt.executeQuery()) {
	            while (rs.next()) {
	                MatchDTO dto = new MatchDTO();
	                dto.setMatchIdx(rs.getInt("match_idx"));
	                dto.setGameIdx(rs.getInt("game_idx"));
	                dto.setVenueIdx(rs.getInt("venue_idx"));
	                dto.setTeam1Idx(rs.getInt("team1_idx"));
	                dto.setTeam2Idx(rs.getInt("team2_idx"));
	                dto.setMatchDate(rs.getTimestamp("match_date"));
	                dto.setRoundName(rs.getString("round_name"));
	                dto.setBestOf(rs.getInt("best_of"));
	                dto.setStatus(rs.getString("status"));

	                dto.setTeam1Name(rs.getString("team1_name"));
	                dto.setTeam1Logo(rs.getString("team1_logo"));
	                dto.setTeam2Name(rs.getString("team2_name"));
	                dto.setTeam2Logo(rs.getString("team2_logo"));

	                dto.setTeam1Score(rs.getInt("team1_score"));
	                dto.setTeam2Score(rs.getInt("team2_score"));

	                int resIdx = rs.getInt("result_idx");
	                dto.setResultIdx(rs.wasNull() ? null : resIdx);

	                int winnerIdx = rs.getInt("winner_team_idx");
	                dto.setWinnerTeamIdx(rs.wasNull() ? null : winnerIdx);

	                list.add(dto);
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }

	    return list;
	}
	
	// 팀 스코어 조회
	public MatchResultDTO GetMatchResult(int matchIdx) {
		String sql =
			"SELECT m.result_idx, m.match_idx, m.team1_score, m.team2_score, m.winner_team_idx " +
			"FROM MATCH_RESULT m " +
			"WHERE m.match_idx = ?";

		MatchResultDTO dto = null;

		try (Connection conn = com.project2.db.Project2DB.getConn();
		     PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, matchIdx);

			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					dto = new MatchResultDTO();
					dto.setResult_idx(rs.getInt("result_idx"));
					dto.setMatch_idx(rs.getInt("match_idx"));
					dto.setTeam1_score(rs.getInt("team1_score"));
					dto.setTeam2_score(rs.getInt("team2_score"));
					dto.setWinner_team_idx(rs.getInt("winner_team_idx"));
				} else {
					dto = new MatchResultDTO();
					dto.setMatch_idx(matchIdx);
					dto.setTeam1_score(0);
					dto.setTeam2_score(0);
				}

			}
			return dto;
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	
	
}
