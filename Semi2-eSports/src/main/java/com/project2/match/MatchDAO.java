package com.project2.match;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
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
			        + "    match_date, round_name, best_of, team1_score, team2_score, status"
			        + ") VALUES ("
			        + "    SEQ_MATCH_IDX.NEXTVAL, ?, ?, ?, ?, ?, ?, ?, 0, 0, '예정'"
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
	public ArrayList<MatchDTO> MatchList() {

		ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();

		String sql = "SELECT m.match_idx, m.game_idx, m.venue_idx, m.team1_idx, m.team2_idx, "
		        + "       m.match_date, m.round_name, m.best_of, "
		        + "       m.team1_score, m.team2_score, m.status, "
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
			    dto.setGameName(rs.getString("game_name"));
			    dto.setVenueName(rs.getString("venue_name"));
			    dto.setTeam1Name(rs.getString("team1_name"));
			    dto.setTeam2Name(rs.getString("team2_name"));
			    dto.setMatchDate(rs.getTimestamp("match_date"));
			    dto.setRoundName(rs.getString("round_name"));
			    dto.setBestOf(rs.getInt("best_of"));
			    dto.setTeam1Score(rs.getInt("team1_score"));
			    dto.setTeam2Score(rs.getInt("team2_score"));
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
	public ArrayList<MatchDTO> MatchSearch(String searchType, String keyword) {
		ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();

		StringBuilder sql = new StringBuilder(
			"SELECT m.match_idx, m.match_date, m.round_name, m.best_of, " +
			"       m.team1_score, m.team2_score, m.status, " +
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
				case "TEAM1_SCORE":
					sqlplus = "AND TO_CHAR(m.team1_score) LIKE ? ";
					break;
				case "TEAM2_SCORE":
					sqlplus = "AND TO_CHAR(m.team2_score) LIKE ? ";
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
			    dto.setTeam1Score(rs.getInt("team1_score"));
			    dto.setTeam2Score(rs.getInt("team2_score"));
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
		        + "    team1_score = ?, "
		        + "    team2_score = ?, "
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
			ps.setInt(8, dto.getTeam1Score());
			ps.setInt(9, dto.getTeam2Score());
			ps.setString(10, dto.getStatus());
			ps.setInt(11, dto.getMatchIdx());

			return ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		} finally {
			close();
		}
	}
	
	public int MatchDel(int matchIdx) {
		try {
			conn=com.project2.db.Project2DB.getConn();
			String sql="delete from match_schedule where match_idx=?";
			ps=conn.prepareStatement(sql);
			ps.setInt(1, matchIdx);
			int count=ps.executeUpdate();
			return count;
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
			return -1;
		}finally {
			close();
		}
		
		
		
		
	}

	
	
	

}
