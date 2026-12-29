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

	// 선수 + 팀 이름, 게임, 기록 수. 무소속은 팀이 없으므로 포지션으로 게임을 구분
	private static final String DETAIL_SQL =
			"SELECT p.player_idx, p.team_idx, p.player_nick, p.position, p.player_pic, t.team_name, "
			+ "NVL(t.game_idx, CASE WHEN p.position IN ('duelist', 'initiator', 'controller', 'sentinel') "
			+ "THEN 2 ELSE 1 END) AS game_idx, "
			+ "(SELECT COUNT(*) FROM player_stat s WHERE s.player_idx = p.player_idx) AS stat_count "
			+ "FROM player p LEFT JOIN team t ON t.team_idx = p.team_idx ";

	private PlayerDTO toDetailDTO(ResultSet rs) throws SQLException {
		PlayerDTO dto = toDTO(rs);
		dto.setTeam_name(rs.getString("team_name"));
		dto.setGame_idx(rs.getInt("game_idx"));
		dto.setStat_count(rs.getInt("stat_count"));
		return dto;
	}

	/** 게임별 포지션 {DB 값 : 화면 이름} */
	public static Map<String, String> getPositions(int gameIdx) {
		Map<String, String> map = new LinkedHashMap<String, String>();
		if (gameIdx == 2) {
			map.put("duelist", "타격대");
			map.put("initiator", "척후대");
			map.put("controller", "전략가");
			map.put("sentinel", "감시자");
		} else {
			map.put("top", "탑");
			map.put("jgl", "정글");
			map.put("mid", "미드");
			map.put("adc", "원딜");
			map.put("sup", "서폿");
		}
		return map;
	}

	/** 전체 선수 목록 (게임, 팀 순. 무소속은 맨 뒤) */
	public ArrayList<PlayerDTO> getAllPlayers() {
		ArrayList<PlayerDTO> list = new ArrayList<PlayerDTO>();
		String sql = DETAIL_SQL + "ORDER BY p.team_idx NULLS LAST, "
				+ "DECODE(p.position, 'top', 1, 'jgl', 2, 'mid', 3, 'adc', 4, 'sup', 5, 6), p.player_idx";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql);
			 ResultSet rs = ps.executeQuery()) {
			while (rs.next()) {
				list.add(toDetailDTO(rs));
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return list;
	}

	/** 선수 수정. team_idx가 0이면 무소속 (성공 1, 선수 없음 0, 같은 팀에 같은 이름이 있으면 -2, 오류 -1) */
	public int updatePlayer(PlayerDTO dto) {
		String checkSql = "SELECT COUNT(*) FROM player "
				+ "WHERE team_idx = ? AND LOWER(player_nick) = LOWER(?) AND player_idx <> ?";
		String updateSql = "UPDATE player SET team_idx = ?, player_nick = ?, position = ?, player_pic = ? "
				+ "WHERE player_idx = ?";

		try (Connection conn = com.project2.db.Project2DB.getConn()) {
			try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
				ps.setInt(1, dto.getTeam_idx());
				ps.setString(2, dto.getPlayer_nick());
				ps.setInt(3, dto.getPlayer_idx());
				try (ResultSet rs = ps.executeQuery()) {
					if (rs.next() && rs.getInt(1) > 0) {
						return -2;
					}
				}
			}
			try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
				if (dto.getTeam_idx() > 0) ps.setInt(1, dto.getTeam_idx());
				else ps.setNull(1, Types.NUMERIC);
				ps.setString(2, dto.getPlayer_nick());
				ps.setString(3, dto.getPosition());
				ps.setString(4, dto.getPlayer_pic());
				ps.setInt(5, dto.getPlayer_idx());
				return ps.executeUpdate();
			}
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		}
	}

	/** 선수 삭제. 경기 기록이 있는 선수는 삭제하지 않음 (성공 1, 기록이 있거나 없는 선수 0, 오류 -1) */
	public int deletePlayer(int playerIdx) {
		String sql = "DELETE FROM player WHERE player_idx = ? "
				+ "AND NOT EXISTS (SELECT 1 FROM player_stat WHERE player_idx = ?)";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, playerIdx);
			ps.setInt(2, playerIdx);
			return ps.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
			return -1;
		}
	}

	/** 선수 1명 조회 (없으면 null) */
	public PlayerDTO getPlayerByIdx(int playerIdx) {
		String sql = DETAIL_SQL + "WHERE p.player_idx = ?";

		try (Connection conn = com.project2.db.Project2DB.getConn();
			 PreparedStatement ps = conn.prepareStatement(sql)) {
			ps.setInt(1, playerIdx);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					return toDetailDTO(rs);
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

	/** rows 한 줄 - 롤 : {player_idx, team_idx, kills, deaths, assists, cs}
	 *           발로란트 : {player_idx, team_idx, kills, deaths, assists, acs, adr}
	 *  이미 있는 기록은 수정, 없으면 추가 */
	public boolean saveSetStats(int matchIdx, int setNo, List<double[]> rows, boolean isVal) {
		String[] cols = isVal
				? new String[] { "kills", "deaths", "assists", "acs", "adr" }
				: new String[] { "kills", "deaths", "assists", "cs" };
		int n = cols.length;

		String sql = "MERGE INTO player_stat s "
				+ "USING (SELECT ? match_idx, ? set_no, ? player_idx FROM dual) n "
				+ "ON (s.match_idx = n.match_idx AND s.set_no = n.set_no AND s.player_idx = n.player_idx) "
				+ "WHEN MATCHED THEN UPDATE SET " + String.join(" = ?, ", cols) + " = ? "
				+ "WHEN NOT MATCHED THEN INSERT "
				+ "(match_idx, set_no, player_idx, team_idx, " + String.join(", ", cols) + ") "
				+ "VALUES (n.match_idx, n.set_no, n.player_idx, ?" + ", ?".repeat(n) + ")";

		try (Connection conn = com.project2.db.Project2DB.getConn()) {
			conn.setAutoCommit(false);
			try (PreparedStatement ps = conn.prepareStatement(sql)) {
				for (double[] r : rows) {
					ps.setInt(1, matchIdx);
					ps.setInt(2, setNo);
					ps.setInt(3, (int) r[0]);
					for (int i = 0; i < n; i++) {
						ps.setDouble(4 + i, r[2 + i]);       // 수정할 값
						ps.setDouble(5 + n + i, r[2 + i]);   // 추가할 값
					}
					ps.setInt(4 + n, (int) r[1]);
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

	/** 발로란트 선수 {세트 수, KDA, ACS, ADR}. ACS, ADR은 세트 평균이고 기록이 없으면 -1 */
	public double[] getValPlayerStat(int playerIdx) {
		String sql = "SELECT COUNT(*), "
				+ " (SUM(kills) + SUM(assists)) / GREATEST(SUM(deaths), 1), "
				+ " NVL(AVG(acs), -1), NVL(AVG(adr), -1) "
				+ "FROM player_stat WHERE player_idx = ?";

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
