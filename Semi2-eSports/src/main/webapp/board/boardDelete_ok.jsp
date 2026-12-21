<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.board.BoardDAO" %>
<%
    int boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    BoardDAO dao = new BoardDAO();
    int result = dao.deleteBoardWithRole(boardIdx, loginMemberIdx, isAdmin);

    if (result > 0) {
        response.sendRedirect("boardList.jsp");
    } else {
%>
<script>
  alert("게시글 삭제에 실패했거나 권한이 없습니다.");
  location.href = "boardContent.jsp?boardIdx=" + <%= boardIdx %>;
</script>
<%
    }
%>