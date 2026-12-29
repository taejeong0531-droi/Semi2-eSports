package com.project2.matchresult;

public class MatchResultDTO {
	private int result_idx;
	private int match_idx;
	private int team1_score;
	private int team2_score;
	private int winner_team_idx;
	
	public MatchResultDTO() {
		// TODO Auto-generated constructor stub
	}
	
	

	public MatchResultDTO(int result_idx, int match_idx, int team1_score, int team2_score, int winner_team_idx) {
		super();
		this.result_idx = result_idx;
		this.match_idx = match_idx;
		this.team1_score = team1_score;
		this.team2_score = team2_score;
		this.winner_team_idx = winner_team_idx;
	}



	public int getResult_idx() {
		return result_idx;
	}

	public void setResult_idx(int result_idx) {
		this.result_idx = result_idx;
	}

	public int getMatch_idx() {
		return match_idx;
	}

	public void setMatch_idx(int match_idx) {
		this.match_idx = match_idx;
	}

	public int getTeam1_score() {
		return team1_score;
	}

	public void setTeam1_score(int team1_score) {
		this.team1_score = team1_score;
	}

	public int getTeam2_score() {
		return team2_score;
	}

	public void setTeam2_score(int team2_score) {
		this.team2_score = team2_score;
	}

	public int getWinner_team_idx() {
		return winner_team_idx;
	}

	public void setWinner_team_idx(int winner_team_idx) {
		this.winner_team_idx = winner_team_idx;
	}
	
	

}
