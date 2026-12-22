package com.project2.matchresult;
import com.project2.db.Project2DB;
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
	public int insertMatchResult(MatchResultDTO dto) {
		int result = 0;
		try {
			conn = com.project2.db.Project2DB.getConn();
			String sql = "insert into match_result values(seq_match_result.nextval,?,?,?,?)";
			ps = conn.prepareStatement(sql);
		//	ps.setInt(1, dto.getResult_idx());
			ps.setInt(1, dto.getMatch_idx());
			ps.setInt(2, dto.getTeam1_score()); 
			ps.setInt(3, dto.getTeam2_score());
			ps.setInt(4, dto.getWinner_team_idx()); //무승부일 시 NULL 패배시 0
			result = ps.executeUpdate();
			return result;
		}catch(Exception e) {
			e.printStackTrace();
			return -1;
		}finally {
			
			try {
				
				if(ps!=null)ps.close();
				if(conn!=null)conn.close();
				
			}catch(Exception e2) {
				
			}
		}
	}
}
