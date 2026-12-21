package com.project2.board;

import java.sql.*;
import com.project2.db.Project2DB;

public class BoardLikeDAO {

    public boolean isLiked(int boardIdx, int memberIdx) {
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

    public int toggleLike(int boardIdx, int memberIdx) {
        if (isLiked(boardIdx, memberIdx)) {
            String delSql = "DELETE FROM BOARD_LIKE WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";
            try (Connection conn = Project2DB.getConn();
                 PreparedStatement pstmt = conn.prepareStatement(delSql)) {
                pstmt.setInt(1, boardIdx);
                pstmt.setInt(2, memberIdx);
                return pstmt.executeUpdate() > 0 ? -1 : 0;
            } catch (Exception e) {
                e.printStackTrace();
            }
            return 0;
        }

        String insSql =
            "INSERT INTO BOARD_LIKE (LIKE_IDX, BOARD_IDX, MEMBER_IDX, REG_DATE) " +
            "VALUES (BOARD_LIKE_SEQ.NEXTVAL, ?, ?, SYSDATE)";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(insSql)) {
            pstmt.setInt(1, boardIdx);
            pstmt.setInt(2, memberIdx);
            return pstmt.executeUpdate() > 0 ? 1 : 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}