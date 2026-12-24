package com.project2.team;
import java.sql.*;
import java.util.*;


public class TeamDAO {
	Connection conn;
	ResultSet rs;
	PreparedStatement ps;
	


	//**IDX로 LCK 팀 불러오기**
	public TeamDAO() {
		// TODO Auto-generated constructor stub
	}

	public TeamDTO selectTeamByIdx(int teamIdx) {
		try {
			TeamDTO dto = null;
			conn = com.project2.db.Project2DB.getConn();
			String sql = "select * from team where team_idx = ?";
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
				 if (rs != null) rs.close();
		         if (ps != null) ps.close();
		         if (conn != null) conn.close();
			}catch(Exception e2) {
			}
		}
		
	}
	/** 팀 목록출력 */
	public ArrayList<TeamDTO> TeamNameList() {
	    ArrayList<TeamDTO> arr = new ArrayList<TeamDTO>();

	    try {
	        conn = com.project2.db.Project2DB.getConn();
	        String sql = "SELECT team_idx, game_idx, team_name, team_logo FROM team ORDER BY team_idx";
	        ps = conn.prepareStatement(sql);
	        rs = ps.executeQuery();

	        while (rs.next()) {
	            TeamDTO dto = new TeamDTO();
	            dto.setTeam_idx(rs.getInt("team_idx"));
	            dto.setGame_idx(rs.getInt("game_idx"));
	            dto.setTeam_name(rs.getString("team_name"));
	            dto.setTeam_logo(rs.getString("team_logo"));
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