<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.comment.CommentDAO" %>
<%
    int commentIdx = Integer.parseInt(request.getParameter("commentIdx"));
    int boardIdx = Integer.parseInt(request.getParameter("boardIdx"));

    CommentDAO dao = new CommentDAO();
    int result = dao.deleteCommentWithRole(commentIdx, loginMemberIdx, isAdmin);

    if (result > 0) {
        response.sendRedirect("boardContent.jsp?boardIdx=" + boardIdx);
    } else {
%>
<script>
  alert("댓글 삭제에 실패했거나 권한이 없습니다.");
  location.href = "boardContent.jsp?boardIdx=" + <%= boardIdx %>;
</script>
<%
    }
%>