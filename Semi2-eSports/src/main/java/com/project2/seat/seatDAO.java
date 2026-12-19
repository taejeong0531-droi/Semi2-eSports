package com.project2.seat;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;

import com.project2.servlet.*;

public class seatDAO {

    public Set<String> getBlockedSeatCodes() throws Exception {
        Set<String> blockedSeats = new HashSet<>();
        String sql = "SELECT seat_code FROM seat WHERE is_usable = 'N'";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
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

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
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