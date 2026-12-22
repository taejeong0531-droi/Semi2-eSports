package com.project2.board;

import java.sql.*;
import com.project2.db.Project2DB;

public class BoardLikeDAO {

    public boolean isLiked(int boardIdx, int memberIdx) {
        if (memberIdx <= 0) return false;
        String sql = "SELECT 1 FROM BOARD_LIKE WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            pstmt.setInt(2, memberIdx);
            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public int getLikeCount(int boardIdx) {
        String sql = "SELECT COUNT(*) FROM BOARD_LIKE WHERE BOARD_IDX = ?";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int toggleLike(int boardIdx, int memberIdx) {
        if (memberIdx <= 0) return 0;

        String checkSql = "SELECT 1 FROM BOARD_LIKE WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";
        String delSql   = "DELETE FROM BOARD_LIKE WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";
        String insSql   = "INSERT INTO BOARD_LIKE (LIKE_IDX, BOARD_IDX, MEMBER_IDX, REG_DATE) "
                        + "VALUES (SEQ_BOARD_LIKE.NEXTVAL, ?, ?, SYSDATE)";

        Connection conn = null;
        try {
            conn = Project2DB.getConn();
            conn.setAutoCommit(false);

            boolean alreadyLiked;
            try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                checkPs.setInt(1, boardIdx);
                checkPs.setInt(2, memberIdx);
                try (ResultSet rs = checkPs.executeQuery()) {
                    alreadyLiked = rs.next();
                }
            }

            int result;
            if (alreadyLiked) {
                try (PreparedStatement delPs = conn.prepareStatement(delSql)) {
                    delPs.setInt(1, boardIdx);
                    delPs.setInt(2, memberIdx);
                    result = delPs.executeUpdate() > 0 ? -1 : 0;
                }
            } else {
                try (PreparedStatement insPs = conn.prepareStatement(insSql)) {
                    insPs.setInt(1, boardIdx);
                    insPs.setInt(2, memberIdx);
                    result = insPs.executeUpdate() > 0 ? 1 : 0;
                }
            }

            conn.commit();
            return result;
        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            return 0;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {}
            }
        }
    }
}