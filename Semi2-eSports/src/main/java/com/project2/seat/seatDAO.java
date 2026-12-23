package com.project2.seat;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.*;

import com.project2.servlet.*;
import com.project2.match.*;


public class seatDAO {

	Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
	
	public List<MatchDTO> getMatchesByGame(int gameIdx){
		List<MatchDTO> list = new ArrayList<>();
		String sql = "SELECT MATCH_IDX, GAME_IDX, TEAM1_IDX, TEAM2_IDX, MATCH_DATE, ROUND_NAME, STATUS "
	               + "FROM match_schedule WHERE GAME_IDX = ? ORDER BY MATCH_DATE ASC, MATCH_IDX ASC";
		
		try {
            conn = com.project2.db.Project2DB.getConn();
            ps = conn.prepareStatement(sql);
            conn = com.project2.db.Project2DB.getConn();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, gameIdx); // ������ 1�� ? ���ε�
            rs = ps.executeQuery();
            rs = ps.executeQuery();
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
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
            if (rs != null) { try { rs.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (ps != null) { try { ps.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (conn != null) { try { conn.close(); } catch (SQLException e) {e.printStackTrace();} }
		}
		return list;
	}
    public Set<String> getBlockedSeatCodes() throws Exception {
        Set<String> blockedSeats = new HashSet<>();
        String sql = "SELECT seat_code FROM seat WHERE is_usable = 'N'";
        
        try {
            conn = com.project2.db.Project2DB.getConn();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                String code = rs.getString("seat_code");
                if (code != null) {
                    blockedSeats.add(code.trim());
                }
            }
        } finally {
            if (rs != null) { try { rs.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (ps != null) { try { ps.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (conn != null) { try { conn.close(); } catch (SQLException e) {e.printStackTrace();} }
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
        
        try {
            conn = com.project2.db.Project2DB.getConn();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, matchIdx);
            rs = ps.executeQuery();
            while (rs.next()) {
                String code = rs.getString("seat_code");
                if (code != null) {
                    reservedSeats.add(code.trim());
                }
            }
        } finally {
            if (rs != null) { try { rs.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (ps != null) { try { ps.close(); } catch (SQLException e) {e.printStackTrace();} }
            if (conn != null) { try { conn.close(); } catch (SQLException e) {e.printStackTrace();} }
        }
        return reservedSeats;
    }  
    
}