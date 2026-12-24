package com.project2.team;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;

public class TeamDAO {

	public TeamDAO() {
	}

	/** IDX로 LCK 팀 불러오기 */
	public TeamDTO selectTeamByIdx(int teamIdx) {
		String sql = "SELECT team_idx, game_idx, team_name, team_logo FROM team WHERE team_idx = ?";
		TeamDTO dto = null;

		try (Connection conn = com.project2.db.Project2DB.getConn();
		     PreparedStatement ps = conn.prepareStatement(sql)) {

			ps.setInt(1, teamIdx);

			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					dto = new TeamDTO();
					dto.setTeam_idx(rs.getInt("team_idx"));
					dto.setGame_idx(rs.getInt("game_idx"));
					dto.setTeam_name(rs.getString("team_name"));
					dto.setTeam_logo(rs.getString("team_logo"));
				}
			}
			return dto;
		} catch (Exception e) {
			e.printStackTrace();
			return null;
		}
	}

	/** 팀 목록 출력 */
	public ArrayList<TeamDTO> TeamNameList() {
		String sql = "SELECT team_idx, game_idx, team_name, team_logo FROM team ORDER BY team_idx";
		ArrayList<TeamDTO> arr = new ArrayList<>();

		try (Connection conn = com.project2.db.Project2DB.getConn();
		     PreparedStatement ps = conn.prepareStatement(sql);
		     ResultSet rs = ps.executeQuery()) {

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
		}
	}
}
	