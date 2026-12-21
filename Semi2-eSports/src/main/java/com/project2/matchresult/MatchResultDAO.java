package com.project2.matchresult;
import com.project2.db.Project2DB;
import com.project2.ranking.*;
import java.sql.*;
import java.util.*;
public class MatchResultDAO {
	Connection conn;
	ResultSet rs;
	PreparedStatement ps;
	
	public ArrayList<RankingDTO> getRankingByGame(int gameIdx) {
		ArrayList<RankingDTO> list = new ArrayList<RankingDTO>();

		String sql = "SELECT t.team_idx, t.team_name, t.team_logo, "
				+ "       COUNT(DECODE(mr.winner_team_idx, t.team_idx, 1)) AS wins, "
				+ "       COUNT(DECODE(mr.result_idx, NULL, NULL, DECODE(mr.winner_team_idx, NULL, 1))) AS draws, "
				+ "       COUNT(CASE WHEN mr.result_idx IS NOT NULL AND mr.winner_team_idx <> t.team_idx THEN 1 END) AS losses "
				+ "FROM TEAM t "
				+ "LEFT JOIN MATCH_SCHEDULE ms ON t.team_idx IN (ms.team1_idx, ms.team2_idx) AND ms.game_idx = ? AND ms.status = '종료' "
				+ "LEFT JOIN MATCH_RESULT mr ON mr.match_idx = ms.match_idx "
				+ "WHERE t.game_idx = ? "
				+ "GROUP BY t.team_idx, t.team_name, t.team_logo";

		try (Connection conn = Project2DB.getConn();
			 PreparedStatement pstmt = conn.prepareStatement(sql)) {

			pstmt.setInt(1, gameIdx);
			pstmt.setInt(2, gameIdx);

			try (ResultSet rs = pstmt.executeQuery()) {
				while (rs.next()) {
					RankingDTO dto = new RankingDTO();
					int wins = rs.getInt("wins");
					int draws = rs.getInt("draws");
					int losses = rs.getInt("losses");

					dto.setTeamIdx(rs.getInt("team_idx"));
					dto.setTeamName(rs.getString("team_name"));
					dto.setTeamLogo(rs.getString("team_logo"));
					dto.setWins(wins);
					dto.setDraws(draws);
					dto.setLosses(losses);
					dto.setPoints(wins * 3 + draws);
					list.add(dto);
				}
			}

			list.sort((a, b) -> {
				if (b.getPoints() != a.getPoints()) return b.getPoints() - a.getPoints();
				if (b.getWins() != a.getWins()) return b.getWins() - a.getWins();
				if (a.getLosses() != b.getLosses()) return a.getLosses() - b.getLosses();
				return a.getTeamIdx() - b.getTeamIdx();
			});

			for (int i = 0; i < list.size(); i++) {
				list.get(i).setRank(i + 1);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}

		return list;
	}
}
