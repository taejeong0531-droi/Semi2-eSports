package com.project2.board;

import java.sql.*;
import java.util.*;
import com.project2.db.Project2DB;

public class BoardDAO {

    public int getTotalCount(String category) {
        boolean hasCategory = category != null && !category.isBlank();
        String sql = hasCategory
                ? "SELECT COUNT(*) FROM BOARD WHERE CATEGORY = ?"
                : "SELECT COUNT(*) FROM BOARD";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            if (hasCategory) {
                pstmt.setString(1, category);
            }
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<BoardDTO> getBoardList(int startRow, int endRow, String category) {
        List<BoardDTO> list = new ArrayList<>();
        boolean hasCategory = category != null && !category.isBlank();
        String whereSql = hasCategory ? " WHERE B.CATEGORY = ? " : " ";

        String sql =
            "SELECT * FROM ( " +
            "  SELECT ROWNUM AS RNUM, A.* FROM ( " +
            "    SELECT B.BOARD_IDX, B.MEMBER_IDX, NVL(M.USER_NAME, '알 수 없음') AS WRITER_NAME, " +
            "           B.MATCH_IDX, B.CATEGORY, B.TITLE, B.HIT_CNT, B.REG_DATE, " +
            "           (SELECT COUNT(*) FROM BOARD_LIKE L WHERE L.BOARD_IDX = B.BOARD_IDX) AS LIKE_CNT " +
            "    FROM BOARD B " +
            "    LEFT JOIN MEMBER M ON B.MEMBER_IDX = M.MEMBER_IDX" + whereSql +
            "    ORDER BY B.BOARD_IDX DESC " +
            "  ) A WHERE ROWNUM <= ? " +
            ") WHERE RNUM >= ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            int idx = 1;
            if (hasCategory) pstmt.setString(idx++, category);
            pstmt.setInt(idx++, endRow);
            pstmt.setInt(idx, startRow);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    BoardDTO dto = new BoardDTO();
                    dto.setBoardIdx(rs.getInt("BOARD_IDX"));
                    dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                    dto.setWriterName(rs.getString("WRITER_NAME"));
                    int matchVal = rs.getInt("MATCH_IDX");
                    dto.setMatchIdx(rs.wasNull() ? null : matchVal);
                    dto.setCategory(rs.getString("CATEGORY"));
                    dto.setTitle(rs.getString("TITLE"));
                    dto.setHitCnt(rs.getInt("HIT_CNT"));
                    dto.setRegDate(rs.getDate("REG_DATE"));
                    dto.setLikeCnt(rs.getInt("LIKE_CNT"));
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public BoardDTO getBoard(int boardIdx) {
        String sql =
            "SELECT B.BOARD_IDX, B.MEMBER_IDX, NVL(M.USER_NAME, '알 수 없음') AS WRITER_NAME, " +
            "       B.MATCH_IDX, B.CATEGORY, B.TITLE, B.CONTENT, B.HIT_CNT, B.REG_DATE, " +
            "       (SELECT COUNT(*) FROM BOARD_LIKE L WHERE L.BOARD_IDX = B.BOARD_IDX) AS LIKE_CNT " +
            "FROM BOARD B " +
            "LEFT JOIN MEMBER M ON B.MEMBER_IDX = M.MEMBER_IDX " +
            "WHERE B.BOARD_IDX = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    BoardDTO dto = new BoardDTO();
                    dto.setBoardIdx(rs.getInt("BOARD_IDX"));
                    dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                    dto.setWriterName(rs.getString("WRITER_NAME"));
                    int matchVal = rs.getInt("MATCH_IDX");
                    dto.setMatchIdx(rs.wasNull() ? null : matchVal);
                    dto.setCategory(rs.getString("CATEGORY"));
                    dto.setTitle(rs.getString("TITLE"));
                    dto.setContent(rs.getString("CONTENT"));
                    dto.setHitCnt(rs.getInt("HIT_CNT"));
                    dto.setRegDate(rs.getDate("REG_DATE"));
                    dto.setLikeCnt(rs.getInt("LIKE_CNT"));
                    return dto;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public int insertBoard(BoardDTO dto) {
        String sql =
            "INSERT INTO BOARD (BOARD_IDX, MEMBER_IDX, MATCH_IDX, CATEGORY, TITLE, CONTENT, HIT_CNT, REG_DATE) " +
            "VALUES (SEQ_BOARD.NEXTVAL, ?, ?, ?, ?, ?, 0, SYSDATE)";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, dto.getMemberIdx());
            if (dto.getMatchIdx() == null) pstmt.setNull(2, Types.NUMERIC);
            else pstmt.setInt(2, dto.getMatchIdx());
            pstmt.setString(3, dto.getCategory());
            pstmt.setString(4, dto.getTitle());
            pstmt.setString(5, dto.getContent());
            return pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public void updateHitCnt(int boardIdx) {
        String sql = "UPDATE BOARD SET HIT_CNT = NVL(HIT_CNT, 0) + 1 WHERE BOARD_IDX = ?";
        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public int updateBoardWithRole(BoardDTO dto, int loginMemberIdx, boolean isAdmin) {
        String sql = isAdmin
                ? "UPDATE BOARD SET CATEGORY = ?, MATCH_IDX = ?, TITLE = ?, CONTENT = ? WHERE BOARD_IDX = ?"
                : "UPDATE BOARD SET CATEGORY = ?, MATCH_IDX = ?, TITLE = ?, CONTENT = ? WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, dto.getCategory());
            if (dto.getMatchIdx() == null) pstmt.setNull(2, Types.NUMERIC);
            else pstmt.setInt(2, dto.getMatchIdx());
            pstmt.setString(3, dto.getTitle());
            pstmt.setString(4, dto.getContent());
            pstmt.setInt(5, dto.getBoardIdx());
            if (!isAdmin) pstmt.setInt(6, loginMemberIdx);
            return pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int deleteBoardWithRole(int boardIdx, int loginMemberIdx, boolean isAdmin) {
        String sql = isAdmin
                ? "DELETE FROM BOARD WHERE BOARD_IDX = ?"
                : "DELETE FROM BOARD WHERE BOARD_IDX = ? AND MEMBER_IDX = ?";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, boardIdx);
            if (!isAdmin) pstmt.setInt(2, loginMemberIdx);
            return pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    public List<BoardDTO> getBoardsByMemberId(String memberId) {
        List<BoardDTO> list = new ArrayList<>();
        String sql =
            "SELECT B.BOARD_IDX, B.MEMBER_IDX, B.MATCH_IDX, B.CATEGORY, B.TITLE, " +
            "       B.HIT_CNT, B.REG_DATE, " +
            "       (SELECT COUNT(*) FROM BOARD_LIKE L WHERE L.BOARD_IDX = B.BOARD_IDX) AS LIKE_CNT " +
            "FROM BOARD B " +
            "JOIN MEMBER M ON B.MEMBER_IDX = M.MEMBER_IDX " +
            "WHERE M.USER_ID = ? " +
            "ORDER BY B.BOARD_IDX DESC";

        try (Connection conn = Project2DB.getConn();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, memberId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    BoardDTO dto = new BoardDTO();
                    dto.setBoardIdx(rs.getInt("BOARD_IDX"));
                    dto.setMemberIdx(rs.getInt("MEMBER_IDX"));
                    int matchVal = rs.getInt("MATCH_IDX");
                    dto.setMatchIdx(rs.wasNull() ? null : matchVal);
                    dto.setCategory(rs.getString("CATEGORY"));
                    dto.setTitle(rs.getString("TITLE"));
                    dto.setHitCnt(rs.getInt("HIT_CNT"));
                    dto.setRegDate(rs.getDate("REG_DATE"));
                    dto.setLikeCnt(rs.getInt("LIKE_CNT"));
                    list.add(dto);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}