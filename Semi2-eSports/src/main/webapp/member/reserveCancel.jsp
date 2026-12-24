<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.project2.member.memberDAO" %>
<%@ page import="com.project2.db.Project2DB" %>
<%
    request.setCharacterEncoding("UTF-8");

    String memberId = (String) session.getAttribute("memberId");
    if (memberId == null || memberId.trim().isEmpty()) {
%>
        <script>
            alert("로그인이 필요한 페이지입니다.");
            location.href = "login.jsp";
        </script>
<%
        return;
    }

    String idxParam = request.getParameter("idx");
    int resIdx = 0;
    try {
        resIdx = Integer.parseInt(idxParam);
    } catch (Exception e) {
%>
        <script>
            alert("잘못된 예매 번호입니다.");
            location.href = "myPage.jsp";
        </script>
<%
        return;
    }

    String message = "예매 취소에 실패했습니다.";
    boolean canceled = false;

    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        memberDAO mDao = new memberDAO();
        Integer memberIdx = mDao.getMemberIdxByUserId(memberId.trim());

        if (memberIdx == null || memberIdx.intValue() <= 0) {
            message = "회원 정보를 찾을 수 없습니다.";
        } else {
            conn = Project2DB.getConn();
            conn.setAutoCommit(false);

            String sql = "DELETE FROM RESERVATION WHERE RES_IDX = ? AND MEMBER_IDX = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, resIdx);
            pstmt.setInt(2, memberIdx.intValue());

            int deleted = pstmt.executeUpdate();
            if (deleted > 0) {
                conn.commit();
                canceled = true;
                message = "예매가 취소되었습니다.";
            } else {
                conn.rollback();
                message = "본인의 예매 내역이 아니거나 이미 취소되었습니다.";
            }
        }
    } catch (Exception e) {
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ignore) {}
        }
        e.printStackTrace();
        message = "예매 취소 중 오류가 발생했습니다.";
    } finally {
        if (pstmt != null) try { pstmt.close(); } catch (Exception ignore) {}
        if (conn != null) {
            try { conn.setAutoCommit(true); } catch (Exception ignore) {}
            try { conn.close(); } catch (Exception ignore) {}
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>예매 취소 처리</title>
</head>
<body>
<script>
    alert("<%= message.replace("\"", "\\\"") %>");
    location.href = "myPage.jsp";
</script>
</body>
</html>