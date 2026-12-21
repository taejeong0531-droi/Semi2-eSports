package com.project2.player;

public class PlayerDTO {
	private int player_idx;
	private int team_idx;
	private String player_nick;
	private String position;
	private String title;
	private String player_logo;
	private String player_pic;
	
	public PlayerDTO() {
		// TODO Auto-generated constructor stub
	}

	public PlayerDTO(int player_idx, int team_idx, String player_nick, String position, String title,
			String player_logo, String player_pic) {
		super();
		this.player_idx = player_idx;
		this.team_idx = team_idx;
		this.player_nick = player_nick;
		this.position = position;
		this.title = title;
		this.player_logo = player_logo;
		this.player_pic = player_pic;
	}

	public int getPlayer_idx() {
		return player_idx;
	}

	public void setPlayer_idx(int player_idx) {
		this.player_idx = player_idx;
	}

	public int getTeam_idx() {
		return team_idx;
	}

	public void setTeam_idx(int team_idx) {
		this.team_idx = team_idx;
	}

	public String getPlayer_nick() {
		return player_nick;
	}

	public void setPlayer_nick(String player_nick) {
		this.player_nick = player_nick;
	}

	public String getPosition() {
		return position;
	}

	public void setPosition(String position) {
		this.position = position;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getPlayer_logo() {
		return player_logo;
	}

	public void setPlayer_logo(String player_logo) {
		this.player_logo = player_logo;
	}

	public String getPlayer_pic() {
		return player_pic;
	}

	public void setPlayer_pic(String player_pic) {
		this.player_pic = player_pic;
	}
	
	
}
