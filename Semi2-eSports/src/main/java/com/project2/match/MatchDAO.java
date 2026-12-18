package com.project2.match;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;


public class MatchDAO {
	Connection conn;
	PreparedStatement ps;
	ResultSet rs;
	
	
	public MatchDAO() {
		// TODO Auto-generated constructor stub
	}
	public int MatchAdd(MatchDTO dto) {
		try {
			conn=com.project2.db.Project2DB.getConn();
			String sql="INSERT INTO MATCH_SCHEDULE ("
					+ "    match_idx, game_idx, venue_idx, team1_idx, team2_idx, match_date, round_name, best_of,"
					+ "    team1_score, team2_score, status"
					+ ") VALUES ( SEQ_MATCH_SCHEDULE.NEXTVAL,"
					+ "    ?, ?, ?, ?, ?, ?, ?, 0, 0, '예정'"
					+ ")";
			
			ps=conn.prepareStatement(sql);
			ps.setInt(1, dto.getGameIdx());
			ps.setInt(2, dto.getVenueIdx());
			ps.setInt(3, dto.getTeam1Idx());
			ps.setInt(4, dto.getTeam2Idx());
			ps.setTimestamp(5, dto.getMatchDate());
			ps.setString(6, dto.getRoundName());
			ps.setInt(7, dto.getBestOf());
			int count=ps.executeUpdate();
			return count;
	
			
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
			return -1;
		}finally {
			try {
				if(ps!=null)ps.close();
				if(conn!=null)conn.close();
			} catch (Exception e2) {
				// TODO: handle exception
				e2.printStackTrace();
				
			}
		}
		
	}

}
