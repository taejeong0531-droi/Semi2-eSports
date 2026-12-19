package com.project2.comment;

import java.sql.*;
import java.util.*;
import com.project2.db.Project2DB;

public class CommentDAO {

    public List<CommentDTO> getComments(int boardIdx) {
        List<CommentDTO> list = new ArrayList<>();
        String sql =
            "SELECT COMMENT_IDX, BOARD_IDX, MEMBER_IDX, CONTENT, REG_DATE " +
            "FROM BOARD_COMMENT WHERE BOARD_IDX = ? ORDER BY COMMENT_IDX ASC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    CommentDTO dto = new CommentDTO();
                    dto.setCommentIdx(rs.getInt("COMMENT_IDX"));
                    dto.setBoardIdx(rs.getInt("BOARD_IDX"));
                    dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                    dto.setContent(rs.getString("CONTENT"));
                    dto.setRegDate(rs.getDate("REG_DATE"));
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public int insertComment(CommentDTO dto) {
        String sql =
            "INSERT INTO BOARD_COMMENT (COMMENT_IDX, BOARD_IDX, MEMBER_IDX, CONTENT, REG_DATE) " +
            "VALUES (BOARD_COMMENT_SEQ.NEXTVAL, ?, ?, ?, SYSDATE)";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, dto.getBoardIdx());
            pstmt.setInt(2, dto.getMemberIdx());
            pstmt.setString(3, dto.getContent());
            return pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int deleteCommentWithRole(int commentIdx, int loginMemberIdx, boolean isAdmin) {
        String sql = isAdmin
                ? "DELETE FROM BOARD_COMMENT WHERE COMMENT_IDX = ?"
                : "DELETE FROM BOARD_COMMENT WHERE COMMENT_IDX = ? AND MEMBER_IDX = ?";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, commentIdx);
            if (!isAdmin) pstmt.setInt(2, loginMemberIdx);
            return pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}