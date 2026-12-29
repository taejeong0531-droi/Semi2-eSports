package com.project2.match;

import java.sql.Timestamp;

public class MatchDTO {
    private int matchIdx;
    private int gameIdx;
    private String gameName;
    private int venueIdx;
    private String venueName;
    private String location;

    private int team1Idx;
    private String team1Name;
    private String team1Logo;

    private int team2Idx;
    private String team2Name;
    private String team2Logo;

    private Timestamp matchDate;
    private String roundName;
    private int bestOf;
    private int team1Score;
    private int team2Score;
    private String status;

    private Integer resultIdx;
    private Integer winnerTeamIdx;

    public MatchDTO() {
        // TODO Auto-generated constructor stub
    }

    public MatchDTO(int matchIdx, int gameIdx, String gameName, int venueIdx, String venueName, String location,
            int team1Idx, String team1Name, String team1Logo, int team2Idx, String team2Name, String team2Logo,
            Timestamp matchDate, String roundName, int bestOf, int team1Score, int team2Score, String status,
            Integer resultIdx, Integer winnerTeamIdx) {
        this(matchIdx, null, gameIdx, gameName, venueIdx, venueName, location,
                team1Idx, team1Name, team1Logo, team2Idx, team2Name, team2Logo,
                matchDate, roundName, bestOf, team1Score, team2Score, status,
                resultIdx, winnerTeamIdx);
    }

    public MatchDTO(int matchIdx, String title, int gameIdx, String gameName, int venueIdx, String venueName, String location,
            int team1Idx, String team1Name, String team1Logo, int team2Idx, String team2Name, String team2Logo,
            Timestamp matchDate, String roundName, int bestOf, int team1Score, int team2Score, String status,
            Integer resultIdx, Integer winnerTeamIdx) {
        super();
        this.matchIdx = matchIdx;
        this.gameIdx = gameIdx;
        this.gameName = gameName;
        this.venueIdx = venueIdx;
        this.venueName = venueName;
        this.location = location;
        this.team1Idx = team1Idx;
        this.team1Name = team1Name;
        this.team1Logo = team1Logo;
        this.team2Idx = team2Idx;
        this.team2Name = team2Name;
        this.team2Logo = team2Logo;
        this.matchDate = matchDate;
        this.roundName = roundName;
        this.bestOf = bestOf;
        this.team1Score = team1Score;
        this.team2Score = team2Score;
        this.status = status;
        this.resultIdx = resultIdx;
        this.winnerTeamIdx = winnerTeamIdx;
    }

    public int getMatchIdx() {
        return matchIdx;
    }

    public void setMatchIdx(int matchIdx) {
        this.matchIdx = matchIdx;
    }



    public int getGameIdx() {
        return gameIdx;
    }

    public void setGameIdx(int gameIdx) {
        this.gameIdx = gameIdx;
    }

    public String getGameName() {
        return gameName;
    }

    public void setGameName(String gameName) {
        this.gameName = gameName;
    }

    public int getVenueIdx() {
        return venueIdx;
    }

    public void setVenueIdx(int venueIdx) {
        this.venueIdx = venueIdx;
    }

    public String getVenueName() {
        return venueName;
    }

    public void setVenueName(String venueName) {
        this.venueName = venueName;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public int getTeam1Idx() {
        return team1Idx;
    }

    public void setTeam1Idx(int team1Idx) {
        this.team1Idx = team1Idx;
    }

    public String getTeam1Name() {
        return team1Name;
    }

    public void setTeam1Name(String team1Name) {
        this.team1Name = team1Name;
    }

    public String getTeam1Logo() {
        return team1Logo;
    }

    public void setTeam1Logo(String team1Logo) {
        this.team1Logo = team1Logo;
    }

    public int getTeam2Idx() {
        return team2Idx;
    }

    public void setTeam2Idx(int team2Idx) {
        this.team2Idx = team2Idx;
    }

    public String getTeam2Name() {
        return team2Name;
    }

    public void setTeam2Name(String team2Name) {
        this.team2Name = team2Name;
    }

    public String getTeam2Logo() {
        return team2Logo;
    }

    public void setTeam2Logo(String team2Logo) {
        this.team2Logo = team2Logo;
    }

    public Timestamp getMatchDate() {
        return matchDate;
    }

    public void setMatchDate(Timestamp matchDate) {
        this.matchDate = matchDate;
    }

    public String getRoundName() {
        return roundName;
    }

    public void setRoundName(String roundName) {
        this.roundName = roundName;
    }

    public int getBestOf() {
        return bestOf;
    }

    public void setBestOf(int bestOf) {
        this.bestOf = bestOf;
    }

    public int getTeam1Score() {
        return team1Score;
    }

    public void setTeam1Score(int team1Score) {
        this.team1Score = team1Score;
    }

    public int getTeam2Score() {
        return team2Score;
    }

    public void setTeam2Score(int team2Score) {
        this.team2Score = team2Score;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Integer getResultIdx() {
        return resultIdx;
    }

    public void setResultIdx(Integer resultIdx) {
        this.resultIdx = resultIdx;
    }

    public Integer getWinnerTeamIdx() {
        return winnerTeamIdx;
    }

    public void setWinnerTeamIdx(Integer winnerTeamIdx) {
        this.winnerTeamIdx = winnerTeamIdx;
    }
}
