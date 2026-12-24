package com.project2.seat;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.project2.db.Project2DB;
import com.project2.match.MatchDTO;

public class seatDAO {

    public List<MatchDTO> getMatchesByGame(int gameIdx) {
        List<MatchDTO> list = new ArrayList<>();
        String sql = "SELECT MATCH_IDX, GAME_IDX, TEAM1_IDX, TEAM2_IDX, MATCH_DATE, ROUND_NAME, STATUS "
                   + "FROM match_schedule WHERE GAME_IDX = ? ORDER BY MATCH_DATE ASC, MATCH_IDX ASC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, gameIdx);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    MatchDTO item = new MatchDTO();
                    item.setMatchIdx(rs.getInt("MATCH_IDX"));
                    item.setGameIdx(rs.getInt("GAME_IDX"));
                    item.setTeam1Idx(rs.getInt("TEAM1_IDX"));
                    item.setTeam2Idx(rs.getInt("TEAM2_IDX"));
                    item.setMatchDate(rs.getTimestamp("MATCH_DATE"));
                    item.setRoundName(rs.getString("ROUND_NAME"));
                    item.setStatus(rs.getString("STATUS"));
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Set<String> getBlockedSeatCodes(int matchIdx) throws Exception {
        Set<String> blockedSeats = new HashSet<>();
        String sql =
                "SELECT s.seat_code " +
                "FROM match_seat_block b " +
                "JOIN seat s ON b.seat_idx = s.seat_idx " +
                "WHERE b.match_idx = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, matchIdx);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String code = rs.getString("seat_code");
                    if (code != null) {
                        blockedSeats.add(code.trim());
                    }
                }
            }
        }
        return blockedSeats;
    }

    public Set<String> getReservedSeatCodes(int matchIdx) throws Exception {
        Set<String> reservedSeats = new HashSet<>();
        String sql =
                "SELECT s.seat_code " +
                "FROM reservation r " +
                "JOIN seat s ON r.seat_idx = s.seat_idx " +
                "WHERE r.match_idx = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, matchIdx);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String code = rs.getString("seat_code");
                    if (code != null) {
                        reservedSeats.add(code.trim());
                    }
                }
            }
        }
        return reservedSeats;
    }

    public Map<String, String> getReserverMap(int matchIdx) throws Exception {
        Map<String, String> map = new HashMap<>();
        String sql =
                "SELECT s.seat_code, m.user_name, m.user_id " +
                "FROM reservation r " +
                "JOIN seat s ON r.seat_idx = s.seat_idx " +
                "LEFT JOIN member m ON r.member_idx = m.member_idx " +
                "WHERE r.match_idx = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, matchIdx);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String code = rs.getString("seat_code");
                    if (code == null) continue;
                    String name = rs.getString("user_name");
                    String id = rs.getString("user_id");
                    String display = (name != null && !name.trim().isEmpty())
                            ? (id != null && !id.trim().isEmpty() ? name.trim() + " (" + id.trim() + ")" : name.trim())
                            : (id != null && !id.trim().isEmpty() ? id.trim() : "예약자 정보 없음");
                    map.put(code.trim(), display);
                }
            }
        }
        return map;
    }
}