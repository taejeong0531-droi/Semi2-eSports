package com.project2.match;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class MatchDAO {
	Connection conn;
	PreparedStatement ps;
	ResultSet rs;

	public MatchDAO() {
		// TODO Auto-generated constructor stub
	}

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

			int count = ps.executeUpdate();
			return count;

		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		} finally {
			try {
				if (ps != null) ps.close();
				if (conn != null) conn.close();
			} catch (Exception e2) {
				e2.printStackTrace();
			}
		}
	}

	public ArrayList<MatchDTO> MatchList() {



		try {
			conn = com.project2.db.Project2DB.getConn();		
			String sql = "SELECT m.MATCH_IDX, g.GAME_NAME, v.VENUE_NAME,t1.TEAM_NAME AS TEAM1_NAME, t2.TEAM_NAME AS TEAM2_NAME, "
					+ "m.MATCH_DATE,m.ROUND_NAME,m.BEST_OF,m.TEAM1_SCORE,m.TEAM2_SCORE, m.STATUS "
					+ "FROM MATCH_SCHEDULE m "
					+ "JOIN GAME g  ON m.GAME_IDX  = g.GAME_IDX "
					+ "JOIN VENUE v ON m.VENUE_IDX = v.VENUE_IDX "
					+ "JOIN TEAM t1 ON m.TEAM1_IDX = t1.TEAM_IDX "
					+ "JOIN TEAM t2 ON m.TEAM2_IDX = t2.TEAM_IDX "
					+ "ORDER BY m.MATCH_DATE DESC";
			ps = conn.prepareStatement(sql);
			rs = ps.executeQuery();

			ArrayList<MatchDTO> arr = new ArrayList<MatchDTO>();
			while (rs.next()) {
				MatchDTO dto = new MatchDTO();
				dto.setMatchIdx(rs.getInt("MATCH_IDX"));
				dto.setGameName(rs.getString("GAME_NAME"));
				dto.setVenueName(rs.getString("VENUE_NAME"));
				dto.setTeam1Name(rs.getString("TEAM1_NAME"));
				dto.setTeam2Name(rs.getString("TEAM2_NAME"));
				dto.setMatchDate(rs.getTimestamp("MATCH_DATE"));
				dto.setRoundName(rs.getString("ROUND_NAME"));
				dto.setBestOf(rs.getInt("BEST_OF"));
				dto.setTeam1Score(rs.getInt("TEAM1_SCORE"));
				dto.setTeam2Score(rs.getInt("TEAM2_SCORE"));
				dto.setStatus(rs.getString("STATUS"));
				arr.add(dto);
			}
			
			return arr;
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		} finally {
			try {
				if (rs != null) rs.close();
				if (ps != null) ps.close();
				if (conn != null) conn.close();
			} catch (Exception e2) {
				e2.printStackTrace();
			}
		}

	}
}
