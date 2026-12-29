<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection, java.sql.PreparedStatement, com.project2.db.Project2DB" %>
<%@ include file="adminAuth.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("boardManage.jsp");
        return;
    }

    String[] boardIdxArr = request.getParameterValues("boardIdx");
    if (boardIdxArr == null || boardIdxArr.length == 0) {
        out.println("<script>alert('삭제할 게시글을 선택해 주세요.'); location.href='boardManage.jsp';</script>");
        return;
    }

    int deletedCount = 0;
    Connection conn = null;
    PreparedStatement pstmtComment = null;
    PreparedStatement pstmtLike = null;
    PreparedStatement pstmtBoard = null;

    try {
        conn = Project2DB.getConn();
        conn.setAutoCommit(false);

        String sqlComment = "delete from board_comment where board_idx = ?";
        String sqlLike = "delete from board_like where board_idx = ?";
        String sqlBoard = "delete from board where board_idx = ?";

        pstmtComment = conn.prepareStatement(sqlComment);
        pstmtLike = conn.prepareStatement(sqlLike);
        pstmtBoard = conn.prepareStatement(sqlBoard);

        for (String idxStr : boardIdxArr) {
            int boardIdx;
            try {
                boardIdx = Integer.parseInt(idxStr);
            } catch (NumberFormatException e) {
                continue;
            }

            pstmtComment.setInt(1, boardIdx);
            pstmtComment.executeUpdate();

            pstmtLike.setInt(1, boardIdx);
            pstmtLike.executeUpdate();

            pstmtBoard.setInt(1, boardIdx);
            deletedCount += pstmtBoard.executeUpdate();
        }

        conn.commit();
        out.println("<script>alert('" + deletedCount + "건의 게시글이 삭제되었습니다.'); location.href='boardManage.jsp';</script>");
    } catch (Exception e) {
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ignore) {}
        }
        e.printStackTrace();
        out.println("<script>alert('삭제 중 오류가 발생했습니다.'); history.back();</script>");
    } finally {
        if (pstmtBoard != null) try { pstmtBoard.close(); } catch (Exception ignore) {}
        if (pstmtLike != null) try { pstmtLike.close(); } catch (Exception ignore) {}
        if (pstmtComment != null) try { pstmtComment.close(); } catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>