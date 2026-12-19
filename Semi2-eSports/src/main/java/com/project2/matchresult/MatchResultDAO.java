package com.project2.matchresult;
import java.sql.*;
import java.util.*;

import com.project2.team.*;

public class MatchResultDAO {
	Connection conn;
	ResultSet rs;
	PreparedStatement ps;
	
	//**랭킹페이지 각 팀 별 순위정렬 및 승점 계산(미완성) **
	public Map<Integer, int[]> getStatsByGame(int gameIdx, List<TeamDTO> teamList) {
        Map<Integer, int[]> statsMap = new LinkedHashMap<>();

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = com.project2.db.Project2DB.getConn();

            // 1. 팀목록만 조회
            String teamSql = "SELECT team_idx, game_idx, team_name, team_logo FROM team WHERE game_idx = ? ORDER BY team_idx ASC";
            ps = conn.prepareStatement(teamSql);
            ps.setInt(1, gameIdx);
            rs = ps.executeQuery();

            while (rs.next()) {
                TeamDTO t = new TeamDTO();
                t.setTeam_idx(rs.getInt("team_idx"));
                t.setGame_idx(rs.getInt("game_idx"));
                t.setTeam_name(rs.getString("team_name"));
                t.setTeam_logo(rs.getString("team_logo"));
                teamList.add(t);

                statsMap.put(t.getTeam_idx(), new int[]{0, 0}); // [0]=wins, [1]=score
            }
            rs.close();
            ps.close();

            // 2. 승점/점수 누적
            String resultSql = "SELECT mr.result_idx, mr.match_idx, mr.team1_score, mr.team2_score, mr.winner_team_idx, " +
                               "ms.team1_idx, ms.team2_idx " +
                               "FROM matchresult mr " +
                               "JOIN match_schedule ms ON mr.match_idx = ms.match_idx " +
                               "WHERE ms.game_idx = ?";
            ps = conn.prepareStatement(resultSql);
            ps.setInt(1, gameIdx);
            rs = ps.executeQuery();

            while (rs.next()) {
                MatchResultDTO mr = new MatchResultDTO();
                mr.setResult_idx(rs.getInt("result_idx"));
                mr.setMatch_idx(rs.getInt("match_idx"));
                mr.setTeam1_score(rs.getInt("team1_score"));
                mr.setTeam2_score(rs.getInt("team2_score"));
                mr.setWinner_team_idx(rs.getInt("winner_team_idx"));

                int team1Idx = rs.getInt("team1_idx");
                int team2Idx = rs.getInt("team2_idx");

                int[] s1 = statsMap.get(team1Idx);
                int[] s2 = statsMap.get(team2Idx);
                int[] winStats = statsMap.get(mr.getWinner_team_idx());

                if (winStats != null) {
                    winStats[0] += 1;          // 승수 +1
                    winStats[1] += 3;          // 승리 시 승점 +3
                }
                if (s1 != null) {
                    s1[1] += mr.getTeam1_score(); // 세트/득점 누적 원할 때
                }
                if (s2 != null) {
                    s2[1] += mr.getTeam2_score();
                }
            }

            // 3. 점수 내림차순 -> 승수 내림차순 -> team_idx 오름차순으로 teamList 정렬
            teamList.sort((a, b) -> {
                int[] sa = statsMap.getOrDefault(a.getTeam_idx(), new int[]{0, 0});
                int[] sb = statsMap.getOrDefault(b.getTeam_idx(), new int[]{0, 0});
                if (sb[1] != sa[1]) return Integer.compare(sb[1], sa[1]);
                if (sb[0] != sa[0]) return Integer.compare(sb[0], sa[0]);
                return Integer.compare(a.getTeam_idx(), b.getTeam_idx());
            });

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return statsMap;
    }
		
	}

