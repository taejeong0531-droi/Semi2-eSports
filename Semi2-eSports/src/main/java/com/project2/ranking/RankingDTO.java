package com.project2.ranking;

public class RankingDTO {
	private int rank;
    private int teamIdx;
    private String teamName;
    private String teamLogo;
    private int wins;
    private int draws;
    private int losses;
    private int points;
    
    public RankingDTO() {
		// TODO Auto-generated constructor stub
	}

	public RankingDTO(int rank, int teamIdx, String teamName, String teamLogo, int wins, int draws, int losses,
			int points) {
		super();
		this.rank = rank;
		this.teamIdx = teamIdx;
		this.teamName = teamName;
		this.teamLogo = teamLogo;
		this.wins = wins;
		this.draws = draws;
		this.losses = losses;
		this.points = points;
	}

	public int getRank() {
		return rank;
	}

	public void setRank(int rank) {
		this.rank = rank;
	}

	public int getTeamIdx() {
		return teamIdx;
	}

	public void setTeamIdx(int teamIdx) {
		this.teamIdx = teamIdx;
	}

	public String getTeamName() {
		return teamName;
	}

	public void setTeamName(String teamName) {
		this.teamName = teamName;
	}

	public String getTeamLogo() {
		return teamLogo;
	}

	public void setTeamLogo(String teamLogo) {
		this.teamLogo = teamLogo;
	}

	public int getWins() {
		return wins;
	}

	public void setWins(int wins) {
		this.wins = wins;
	}

	public int getDraws() {
		return draws;
	}

	public void setDraws(int draws) {
		this.draws = draws;
	}

	public int getLosses() {
		return losses;
	}

	public void setLosses(int losses) {
		this.losses = losses;
	}

	public int getPoints() {
		return points;
	}

	public void setPoints(int points) {
		this.points = points;
	}
    
    

}
