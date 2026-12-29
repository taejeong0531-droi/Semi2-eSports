package com.project2.match;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class MatchDAO {
   Connection conn;
   PreparedStatement ps;
   ResultSet rs;

	public MatchDAO() {
	}

	private void close() {
		try {
			if (rs != null) rs.close();
			if (ps != null) ps.close();
			if (conn != null) conn.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	/** 일정 추가 */
	public int MatchAdd(MatchDTO dto) {
		try {
			conn = com.project2.db.Project2DB.getConn();
			String sql = "INSERT INTO MATCH_SCHEDULE ("
			        + "    match_idx, game_idx, venue_idx, team1_idx, team2_idx,"
			        + "    match_date, round_name, best_of, status"
			        + ") VALUES ("
			        + "    SEQ_MATCH_IDX.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, '예정'"
			        + ")";
			ps = conn.prepareStatement(sql);
			ps.setInt(1, dto.getGameIdx());
			ps.setInt(2, dto.getVenueIdx());
			ps.setInt(3, dto.getTeam1Idx());
			ps.setInt(4, dto.getTeam2Idx());
			ps.setTimestamp(5, dto.getMatchDate());
			ps.setString(6, dto.getRoundName());
			ps.setInt(7, dto.getBestOf());

			return ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		} finally {
			close();
		}
	}

	/** 경기일정 전체 조회 */
	public ArrayList<MatchDTO> MatchAllList() {
		ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();

		String sql = "SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, "
		        + "       m.match_date, m.round_name, m.best_of, m.status, "
		        + "       g.game_name, v.venue_name, "
		        + "       t1.team_name AS team1_name, t2.team_name AS team2_name "
		        + "FROM MATCH_SCHEDULE m "
		        + "LEFT JOIN GAME g  ON m.game_idx  = g.game_idx "
		        + "LEFT JOIN VENUE v ON m.venue_idx = v.venue_idx "
		        + "LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx "
		        + "LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx "
		        + "ORDER BY m.match_date DESC, m.match_idx DESC";

		try {
			conn = com.project2.db.Project2DB.getConn();
			ps = conn.prepareStatement(sql);
			rs = ps.executeQuery();

			while (rs.next()) {
				MatchDTO dto = new MatchDTO();
				dto.setMatchIdx(rs.getInt("match_idx"));
				dto.setGameIdx(rs.getInt("game_idx"));
				dto.setVenueIdx(rs.getInt("venue_idx"));
				dto.setTeam1Idx(rs.getInt("team1_idx"));
				dto.setTeam2Idx(rs.getInt("team2_idx"));
				dto.setGameName(rs.getString("game_name"));
				dto.setVenueName(rs.getString("venue_name"));
				dto.setTeam1Name(rs.getString("team1_name"));
				dto.setTeam2Name(rs.getString("team2_name"));
				dto.setMatchDate(rs.getTimestamp("match_date"));
				dto.setRoundName(rs.getString("round_name"));
				dto.setBestOf(rs.getInt("best_of"));
				dto.setStatus(rs.getString("status"));
				arr.add(dto);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			close();
		}

		return arr;
	}

	/** 페이징용 전체/검색 건수 */
	public int MatchCount(String mode, String searchType, String keyword) {
		int cnt = 0;

		StringBuilder sql = new StringBuilder(
			"SELECT COUNT(*) " +
			"FROM MATCH_SCHEDULE m " +
			"LEFT JOIN GAME g  ON m.game_idx  = g.game_idx " +
			"LEFT JOIN VENUE v ON m.venue_idx = v.venue_idx " +
			"LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx " +
			"LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx " +
			"WHERE 1=1 "
		);

		String type = (searchType == null) ? "" : searchType.trim();
		boolean hasKeyword = "search".equals(mode) && keyword != null && !keyword.trim().isEmpty();
		String sqlplus = null;

		if (hasKeyword) {
			switch (type) {
				case "MATCH_IDX":
					sqlplus = "AND TO_CHAR(m.match_idx) LIKE ? ";
					break;
				case "GAME_NAME":
					sqlplus = "AND g.game_name LIKE ? ";
					break;
				case "VENUE_NAME":
					sqlplus = "AND v.venue_name LIKE ? ";
					break;
				case "TEAM1_NAME":
					sqlplus = "AND t1.team_name LIKE ? ";
					break;
				case "TEAM2_NAME":
					sqlplus = "AND t2.team_name LIKE ? ";
					break;
				case "MATCH_DATE":
					sqlplus = "AND TO_CHAR(m.match_date, 'YYYY-MM-DD') LIKE ? ";
					break;
				case "ROUND_NAME":
					sqlplus = "AND m.round_name LIKE ? ";
					break;
				case "BEST_OF":
					sqlplus = "AND TO_CHAR(m.best_of) LIKE ? ";
					break;
				case "STATUS":
					sqlplus = "AND m.status LIKE ? ";
					break;
			}
		}

		if (sqlplus != null) {
			sql.append(sqlplus);
		}

		try {
			conn = com.project2.db.Project2DB.getConn();
			ps = conn.prepareStatement(sql.toString());
			if (sqlplus != null) {
				ps.setString(1, "%" + keyword.trim() + "%");
			}
			rs = ps.executeQuery();
			if (rs.next()) {
				cnt = rs.getInt(1);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			close();
		}

		return cnt;
	}

	/** 페이징용 구간 조회 (10건씩) */
	public ArrayList<MatchDTO> MatchListPaged(int page, int pageSize, String mode, String searchType, String keyword) {
		ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();
		int startRow = (Math.max(1, page) - 1) * pageSize + 1;
		int endRow = Math.max(1, page) * pageSize;

		StringBuilder inner = new StringBuilder(
			"SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, " +
			"       m.match_date, m.round_name, m.best_of, m.status, " +
			"       g.game_name, v.venue_name, " +
			"       t1.team_name AS team1_name, t2.team_name AS team2_name, " +
			"       ROW_NUMBER() OVER (ORDER BY m.match_date DESC, m.match_idx DESC) AS rn " +
			"FROM MATCH_SCHEDULE m " +
			"LEFT JOIN GAME g  ON m.game_idx  = g.game_idx " +
			"LEFT JOIN VENUE v ON m.venue_idx = v.venue_idx " +
			"LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx " +
			"LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx " +
			"WHERE 1=1 "
		);

		String type = (searchType == null) ? "" : searchType.trim();
		boolean hasKeyword = "search".equals(mode) && keyword != null && !keyword.trim().isEmpty();
		String sqlplus = null;

		if (hasKeyword) {
			switch (type) {
				case "MATCH_IDX":
					sqlplus = "AND TO_CHAR(m.match_idx) LIKE ? ";
					break;
				case "GAME_NAME":
					sqlplus = "AND g.game_name LIKE ? ";
					break;
				case "VENUE_NAME":
					sqlplus = "AND v.venue_name LIKE ? ";
					break;
				case "TEAM1_NAME":
					sqlplus = "AND t1.team_name LIKE ? ";
					break;
				case "TEAM2_NAME":
					sqlplus = "AND t2.team_name LIKE ? ";
					break;
				case "MATCH_DATE":
					sqlplus = "AND TO_CHAR(m.match_date, 'YYYY-MM-DD') LIKE ? ";
					break;
				case "ROUND_NAME":
					sqlplus = "AND m.round_name LIKE ? ";
					break;
				case "BEST_OF":
					sqlplus = "AND TO_CHAR(m.best_of) LIKE ? ";
					break;
				case "STATUS":
					sqlplus = "AND m.status LIKE ? ";
					break;
			}
		}

		if (sqlplus != null) {
			inner.append(sqlplus);
		}

		String sql = "SELECT * FROM (" + inner + ") WHERE rn BETWEEN ? AND ? ORDER BY rn";

		try {
			conn = com.project2.db.Project2DB.getConn();
			ps = conn.prepareStatement(sql);

			int pIdx = 1;
			if (sqlplus != null) {
				ps.setString(pIdx++, "%" + keyword.trim() + "%");
			}
			ps.setInt(pIdx++, startRow);
			ps.setInt(pIdx, endRow);

			rs = ps.executeQuery();
			while (rs.next()) {
				MatchDTO dto = new MatchDTO();
				dto.setMatchIdx(rs.getInt("match_idx"));
				dto.setGameIdx(rs.getInt("game_idx"));
				dto.setVenueIdx(rs.getInt("venue_idx"));
				dto.setTeam1Idx(rs.getInt("team1_idx"));
				dto.setTeam2Idx(rs.getInt("team2_idx"));
				dto.setGameName(rs.getString("game_name"));
				dto.setVenueName(rs.getString("venue_name"));
				dto.setTeam1Name(rs.getString("team1_name"));
				dto.setTeam2Name(rs.getString("team2_name"));
				dto.setMatchDate(rs.getTimestamp("match_date"));
				dto.setRoundName(rs.getString("round_name"));
				dto.setBestOf(rs.getInt("best_of"));
				dto.setStatus(rs.getString("status"));
				arr.add(dto);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			close();
		}

		return arr;
	}

   /** 경기일정 선택 조회 */
   public ArrayList<MatchDTO> MatchSelect(String searchType, String keyword) {
      ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();

		StringBuilder sql = new StringBuilder(
			"SELECT m.match_idx, m.match_date, m.round_name, m.best_of, m.status, " +
			"       g.game_name, v.venue_name, " +
			"       t1.team_name AS team1_name, t2.team_name AS team2_name " +
			"FROM MATCH_SCHEDULE m " +
			"LEFT JOIN GAME g  ON m.game_idx  = g.game_idx " +
			"LEFT JOIN VENUE v ON m.venue_idx = v.venue_idx " +
			"LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx " +
			"LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx " +
			"WHERE 1=1 "
		);

      String type = (searchType == null) ? "" : searchType.trim();
      boolean hasKeyword = keyword != null && !keyword.trim().isEmpty();
      String sqlplus = null;

		if (hasKeyword) {
			switch (type) {
				case "MATCH_IDX":
					sqlplus = "AND TO_CHAR(m.match_idx) LIKE ? ";
					break;
				case "GAME_NAME":
					sqlplus = "AND g.game_name LIKE ? ";
					break;
				case "VENUE_NAME":
					sqlplus = "AND v.venue_name LIKE ? ";
					break;
				case "TEAM1_NAME":
					sqlplus = "AND t1.team_name LIKE ? ";
					break;
				case "TEAM2_NAME":
					sqlplus = "AND t2.team_name LIKE ? ";
					break;
				case "MATCH_DATE":
					sqlplus = "AND TO_CHAR(m.match_date, 'YYYY-MM-DD') LIKE ? ";
					break;
				case "ROUND_NAME":
					sqlplus = "AND m.round_name LIKE ? ";
					break;
				case "BEST_OF":
					sqlplus = "AND TO_CHAR(m.best_of) LIKE ? ";
					break;
				case "STATUS":
					sqlplus = "AND m.status LIKE ? ";
					break;
			}
		}

      if (sqlplus != null) {
         sql.append(sqlplus);
      }
      sql.append("ORDER BY m.match_date DESC, m.match_idx DESC");

      try {
         conn = com.project2.db.Project2DB.getConn();
         ps = conn.prepareStatement(sql.toString());

         if (sqlplus != null) {
            ps.setString(1, "%" + keyword.trim() + "%");
         }

			rs = ps.executeQuery();
			while (rs.next()) {
				MatchDTO dto = new MatchDTO();
				dto.setMatchIdx(rs.getInt("match_idx"));
				dto.setGameName(rs.getString("game_name"));
				dto.setVenueName(rs.getString("venue_name"));
				dto.setTeam1Name(rs.getString("team1_name"));
				dto.setTeam2Name(rs.getString("team2_name"));
				dto.setMatchDate(rs.getTimestamp("match_date"));
				dto.setRoundName(rs.getString("round_name"));
				dto.setBestOf(rs.getInt("best_of"));
				dto.setStatus(rs.getString("status"));

				arr.add(dto);
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			close();
		}

		return arr;
	}

	/** 경기일정 조회 */
	public MatchDTO MatchList(int idx) {
		String sql = "SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, "
		        + "       m.match_date, m.round_name, m.best_of, m.status, "
		        + "       g.game_name, v.venue_name, "
		        + "       t1.team_name AS team1_name, t2.team_name AS team2_name "
		        + "FROM MATCH_SCHEDULE m "
		        + "LEFT JOIN GAME g  ON m.game_idx  = g.game_idx "
		        + "LEFT JOIN VENUE v ON m.venue_idx = v.venue_idx "
		        + "LEFT JOIN TEAM t1 ON m.team1_idx = t1.team_idx "
		        + "LEFT JOIN TEAM t2 ON m.team2_idx = t2.team_idx "
		        + "WHERE m.match_idx = ?";

		try {
			conn = com.project2.db.Project2DB.getConn();
			ps = conn.prepareStatement(sql);
			ps.setInt(1, idx);
			rs = ps.executeQuery();

			if (rs.next()) {
				MatchDTO dto = new MatchDTO();
				dto.setMatchIdx(rs.getInt("match_idx"));
				dto.setGameIdx(rs.getInt("game_idx"));
				dto.setVenueIdx(rs.getInt("venue_idx"));
				dto.setTeam1Idx(rs.getInt("team1_idx"));
				dto.setTeam2Idx(rs.getInt("team2_idx"));
				dto.setGameName(rs.getString("game_name"));
				dto.setVenueName(rs.getString("venue_name"));
				dto.setTeam1Name(rs.getString("team1_name"));
				dto.setTeam2Name(rs.getString("team2_name"));
				dto.setMatchDate(rs.getTimestamp("match_date"));
				dto.setRoundName(rs.getString("round_name"));
				dto.setBestOf(rs.getInt("best_of"));
				dto.setStatus(rs.getString("status"));
				return dto;
			}
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			close();
		}
		return null;
	}

	/** 경기일정 업데이트 */
	public int MatchUpdate(MatchDTO dto) {
		String sql = "UPDATE MATCH_SCHEDULE SET "
		        + "    game_idx = ?, "
		        + "    venue_idx = ?, "
		        + "    team1_idx = ?, "
		        + "    team2_idx = ?, "
		        + "    match_date = ?, "
		        + "    round_name = ?, "
		        + "    best_of = ?, "
		        + "    status = ? "
		        + "WHERE match_idx = ?";

		try {
			conn = com.project2.db.Project2DB.getConn();
			ps = conn.prepareStatement(sql);
			ps.setInt(1, dto.getGameIdx());
			ps.setInt(2, dto.getVenueIdx());
			ps.setInt(3, dto.getTeam1Idx());
			ps.setInt(4, dto.getTeam2Idx());
			ps.setTimestamp(5, dto.getMatchDate());
			ps.setString(6, dto.getRoundName());
			ps.setInt(7, dto.getBestOf());
			ps.setString(8, dto.getStatus());
			ps.setInt(9, dto.getMatchIdx());

			return ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		} finally {
			close();
		}
	}

	/**일정 삭제*/
	public int MatchDel(int matchIdx) {
		String[] deleteSqls = {
			"DELETE FROM match_seat_block WHERE match_idx = ?",
			"DELETE FROM match_result WHERE match_idx = ?",
			"DELETE FROM match_schedule WHERE match_idx = ?"
		};

		try (Connection conn = com.project2.db.Project2DB.getConn()) {
			
			int count = 0;

			try {
				for (int i = 0; i < deleteSqls.length; i++) {
					try (PreparedStatement ps = conn.prepareStatement(deleteSqls[i])) {
						ps.setInt(1, matchIdx);
						count = ps.executeUpdate();
					}
				}
				return count;
			} catch (Exception e) {
				e.printStackTrace();
				return -1;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			return -1;
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		}
	}

	/** 팀별 최근 종료 경기 조회 */
	public ArrayList<MatchDTO> getRecentMatchesByTeam(int teamIdx, int limit) {
	    ArrayList<MatchDTO> list = new ArrayList<>();

	    String sql =
	        "SELECT * FROM ( " +
	        "  SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, " +
	        "         m.match_date, m.round_name, m.best_of, m.status, " +
	        "         t1.team_name AS team1_name, t1.team_logo AS team1_logo, " +
	        "         t2.team_name AS team2_name, t2.team_logo AS team2_logo, " +
	        "         mr.result_idx, mr.winner_team_idx, mr.team1_score, mr.team2_score " +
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
	                dto.setTeam1Name(rs.getString("team1_name"));
	                dto.setTeam1Logo(rs.getString("team1_logo"));
	                dto.setTeam2Name(rs.getString("team2_name"));
	                dto.setTeam2Logo(rs.getString("team2_logo"));
	                dto.setMatchDate(rs.getTimestamp("match_date"));
	                dto.setRoundName(rs.getString("round_name"));
	                dto.setBestOf(rs.getInt("best_of"));
	                dto.setStatus(rs.getString("status"));

	                int resIdx = rs.getInt("result_idx");
	                dto.setResultIdx(rs.wasNull() ? null : resIdx);

	                int winIdx = rs.getInt("winner_team_idx");
	                dto.setWinnerTeamIdx(rs.wasNull() ? null : winIdx);

	                dto.setTeam1Score(rs.getInt("team1_score"));
	                dto.setTeam2Score(rs.getInt("team2_score"));

	                list.add(dto);
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }

	    return list;
	}

	/** 최신 2경기 뽑아오기 */
	public ArrayList<MatchDTO> getUpcomingMatchesByTeam(int teamIdx, int limit) {
	    ArrayList<MatchDTO> list = new ArrayList<>();

	    String sql =
	        "SELECT * FROM ( " +
	        "  SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, " +
	        "         m.match_date, m.round_name, m.best_of, m.status, " +
	        "         g.game_name, v.venue_name, " +
	        "         t1.team_name AS team1_name, t2.team_name AS team2_name " +
	        "  FROM MATCH_SCHEDULE m " +
	        "  LEFT JOIN GAME g   ON m.game_idx  = g.game_idx " +
	        "  LEFT JOIN VENUE v  ON m.venue_idx = v.venue_idx " +
	        "  LEFT JOIN TEAM t1  ON m.team1_idx = t1.team_idx " +
	        "  LEFT JOIN TEAM t2  ON m.team2_idx = t2.team_idx " +
	        "  WHERE (m.team1_idx = ? OR m.team2_idx = ?) " +
	        "    AND m.status IN ('예정', '진행중') " +
	        "  ORDER BY m.match_date ASC, m.match_idx ASC " +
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
	                dto.setGameName(rs.getString("game_name"));
	                dto.setVenueName(rs.getString("venue_name"));
	                dto.setTeam1Name(rs.getString("team1_name"));
	                dto.setTeam2Name(rs.getString("team2_name"));
	                dto.setMatchDate(rs.getTimestamp("match_date"));
	                dto.setRoundName(rs.getString("round_name"));
	                dto.setBestOf(rs.getInt("best_of"));
	                dto.setStatus(rs.getString("status"));
	                list.add(dto);
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }

	    return list;
	}
}
