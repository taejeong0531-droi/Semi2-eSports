package com.project2.player;
import java.sql.*;
import java.util.*;

public class PlayerDAO {
	Connection conn;
	PreparedStatement ps;
	ResultSet rs;
	
	private PlayerDTO toDTO(ResultSet rs) throws SQLException {
		PlayerDTO dto = new PlayerDTO();
		dto.setPlayer_idx(rs.getInt("player_idx"));
		dto.setTeam_idx(rs.getInt("team_idx"));
		dto.setPlayer_nick(rs.getString("player_nick"));
		dto.setPosition(rs.getString("position"));
		dto.setPlayer_pic(rs.getString("player_pic"));
		return dto;
	}

	/** 팀별 선수 목록 (탑, 정글, 미드, 원딜, 서폿 순) */
	public ArrayList<PlayerDTO> getPlayersByTeam(int teamIdx) {
		ArrayList<PlayerDTO> list = new ArrayList<PlayerDTO>();
		String sql = "SELECT * FROM player WHERE team_idx = ? "
				+ "ORDER BY DECODE(UPPER(position), 'TOP', 1, 'JGL', 2, 'MID', 3, "
				+ "'ADC', 4, 'BOT', 4, 'SUP', 5, 6), player_idx";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, teamIdx);
			try (ResultSet rs = ps.executeQuery()) {
				while (rs.next()) {
					list.add(toDTO(rs));
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return list;
	}

	/** 선수 1명 조회 (없으면 null) */
	public PlayerDTO getPlayerByIdx(int playerIdx) {
		String sql = "SELECT * FROM player WHERE player_idx = ?";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, playerIdx);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return toDTO(rs);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	
	/** 선수 추가 (성공 1, 같은 팀에 같은 이름이 있으면 -2, 오류 -1) */
	public int insertPlayer(PlayerDTO dto) {
		String checkSql = "SELECT COUNT(*) FROM player WHERE team_idx = ? AND LOWER(player_nick) = LOWER(?)";
		String insertSql = "INSERT INTO player (player_idx, team_idx, player_nick, position, player_pic) "
				+ "VALUES (seq_player_idx.nextval, ?, ?, ?, ?)";

		try (Connection conn = com.project2.db.Project2DB.getConn()) {
			try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
				ps.setInt(1, dto.getTeam_idx());
				ps.setString(2, dto.getPlayer_nick());
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next() && rs.getInt(1) > 0) {
						return -2;
					}
				}
			}
			try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
				ps.setInt(1, dto.getTeam_idx());
				ps.setString(2, dto.getPlayer_nick());
				ps.setString(3, dto.getPosition());
				ps.setString(4, dto.getPlayer_pic());
				return ps.executeUpdate();
			}
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		}
	}

	/** rows 한 줄 : {player_idx, team_idx, kills, deaths, assists, cs}
	 *  이미 있는 기록은 수정, 없으면 추가 */
	public boolean saveSetStats(int matchIdx, int setNo, List<int[]> rows) {
		String sql = "MERGE INTO player_stat s "
				+ "USING (SELECT ? match_idx, ? set_no, ? player_idx FROM dual) n "
				+ "ON (s.match_idx = n.match_idx AND s.set_no = n.set_no AND s.player_idx = n.player_idx) "
				+ "WHEN MATCHED THEN UPDATE SET kills = ?, deaths = ?, assists = ?, cs = ? "
				+ "WHEN NOT MATCHED THEN INSERT "
				+ "(match_idx, set_no, player_idx, team_idx, kills, deaths, assists, cs) "
				+ "VALUES (n.match_idx, n.set_no, n.player_idx, ?, ?, ?, ?, ?)";

		try (Connection conn = com.project2.db.Project2DB.getConn()) {
			conn.setAutoCommit(false);
			try (PreparedStatement ps = conn.prepareStatement(sql)) {
				for (int[] r : rows) {
					ps.setInt(1, matchIdx);
					ps.setInt(2, setNo);
					ps.setInt(3, r[0]);
					for (int i = 0; i < 4; i++) {
						ps.setInt(4 + i, r[2 + i]);   // 수정할 값
						ps.setInt(9 + i, r[2 + i]);   // 추가할 값
					}
					ps.setInt(8, r[1]);
					ps.executeUpdate();
				}
				conn.commit();
				return true;
			} catch (SQLException e) {
				conn.rollback();
				throw e;
			}
		} catch (Exception e) {
			e.printStackTrace();
			return false;
		}
	}
	
	
	/** 세트 경기 시간(분) 조회. 입력 전이면 0, 결과가 등록되지 않은 세트면 -1 */
	public double getPlayMin(int matchIdx, int setNo) {
		String sql = "SELECT play_min FROM match_set_result WHERE match_idx = ? AND set_no = ?";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, matchIdx);
			ps.setInt(2, setNo);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return rs.getDouble(1);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return -1;
	}

	/** 세트 경기 시간(분) 저장. 결과가 등록되지 않은 세트면 0 */
	public int savePlayMin(int matchIdx, int setNo, double playMin) {
		String sql = "UPDATE match_set_result SET play_min = ? WHERE match_idx = ? AND set_no = ?";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setDouble(1, playMin);
			ps.setInt(2, matchIdx);
			ps.setInt(3, setNo);
			return ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		}
	}

	/** {세트 수, KDA, 분당 CS, 킬 관여율}. 경기 시간이 입력된 세트가 없으면 분당 CS는 -1 */
	public double[] getPlayerStat(int playerIdx) {
	    String sql =
	        "SELECT COUNT(*), "
	      + " (SUM(s.kills) + SUM(s.assists)) / GREATEST(SUM(s.deaths), 1), "
	      + " NVL(SUM(CASE WHEN r.play_min > 0 THEN s.cs END) "
	      + "     / SUM(CASE WHEN r.play_min > 0 THEN r.play_min END), -1), "
	      + " (SUM(s.kills) + SUM(s.assists)) / NULLIF(SUM(t.team_kills), 0) * 100 "
	      + "FROM player_stat s "
	      + "JOIN (SELECT match_idx, set_no, team_idx, SUM(kills) AS team_kills "
	      + "      FROM player_stat GROUP BY match_idx, set_no, team_idx) t "
	      + "  ON t.match_idx = s.match_idx AND t.set_no = s.set_no AND t.team_idx = s.team_idx "
	      + "LEFT JOIN match_set_result r ON r.match_idx = s.match_idx AND r.set_no = s.set_no "
	      + "WHERE s.player_idx = ?";

	    try (Connection conn = com.project2.db.Project2DB.getConn();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setInt(1, playerIdx);
	        try (ResultSet rs = ps.executeQuery()) {
	            if (rs.next()) {
	                return new double[] { rs.getDouble(1), rs.getDouble(2),
	                                      rs.getDouble(3), rs.getDouble(4) };
	            }
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return null;
	}

}
