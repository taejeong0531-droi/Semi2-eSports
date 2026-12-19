package com.project2.team;
import java.sql.*;

public class TeamDAO {
	Connection conn;
	ResultSet rs;
	PreparedStatement ps;
	
	//**IDX로 LCK 팀 불러오기**(미완성)
	public TeamDTO selectTeamByIdx(int teamIdx) {
		try {
			TeamDTO dto = null;
			conn = com.project2.db.Project2DB.getConn();
			String sql = "select * from team where idx = ?";
			ps = conn.prepareStatement(sql);
			ps.setInt(1, teamIdx);
			rs = ps.executeQuery();
			
			if(rs.next()) {
				dto = new TeamDTO();
				dto.setTeam_idx(rs.getInt("team_idx"));
				dto.setGame_idx(rs.getInt("game_idx"));
				dto.setTeam_name(rs.getString("team_name"));
				dto.setTeam_logo(rs.getString("team_logo"));
			}
			return dto;
		}catch(Exception e) {
			e.printStackTrace();
			return null;
		}finally {
			try {
			}catch(Exception e2) {
			}
		}
		
	}
	
}