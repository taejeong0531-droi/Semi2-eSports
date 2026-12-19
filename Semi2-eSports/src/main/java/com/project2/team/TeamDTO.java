package com.project2.team;

public class TeamDTO {
	private int team_idx;
	private int game_idx;
	private String team_name;
	private String team_logo;
	
	public TeamDTO() {
		// TODO Auto-generated constructor stub
	}

	public TeamDTO(int team_idx, int game_idx, String team_name, String team_logo) {
		super();
		this.team_idx = team_idx;
		this.game_idx = game_idx;
		this.team_name = team_name;
		this.team_logo = team_logo;
	}

	public int getTeam_idx() {
		return team_idx;
	}

	public void setTeam_idx(int team_idx) {
		this.team_idx = team_idx;
	}

	public int getGame_idx() {
		return game_idx;
	}

	public void setGame_idx(int game_idx) {
		this.game_idx = game_idx;
	}

	public String getTeam_name() {
		return team_name;
	}

	public void setTeam_name(String team_name) {
		this.team_name = team_name;
	}

	public String getTeam_logo() {
		return team_logo;
	}

	public void setTeam_logo(String team_logo) {
		this.team_logo = team_logo;
	}
	
	
	

}
