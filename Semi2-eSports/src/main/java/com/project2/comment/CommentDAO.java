package com.project2.comment;

import java.sql.*;
import java.util.*;
import com.project2.db.Project2DB;

public class CommentDAO {

	public List<CommentDTO> getComments(int boardIdx) {
        List<CommentDTO> list = new ArrayList<>();
        String sql =
            "SELECT C.COMMENT_IDX, C.BOARD_IDX, C.MEMBER_IDX, " +
            "       NVL(M.USER_NAME, '알 수 없음') AS WRITER_NAME, C.CONTENT, C.REG_DATE " +
            "FROM BOARD_COMMENT C " +
            "LEFT JOIN MEMBER M ON C.MEMBER_IDX = M.MEMBER_IDX " +
            "WHERE C.BOARD_IDX = ? ORDER BY C.COMMENT_IDX ASC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    CommentDTO dto = new CommentDTO();
                    dto.setCommentIdx(rs.getInt("COMMENT_IDX"));
                    dto.setBoardIdx(rs.getInt("BOARD_IDX"));
                    dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                    dto.setWriterName(rs.getString("WRITER_NAME"));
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
            "VALUES (SEQ_COMMENT.NEXTVAL, ?, ?, ?, SYSDATE)";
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