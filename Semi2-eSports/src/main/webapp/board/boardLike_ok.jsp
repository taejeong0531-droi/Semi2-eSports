<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.board.BoardLikeDAO" %>
<%
    request.setCharacterEncoding("UTF-8");
    int boardIdx = 0;
    try {
        boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    } catch (NumberFormatException e) {
        response.sendRedirect("boardList.jsp");
        return;
    }

    BoardLikeDAO likeDAO = new BoardLikeDAO();
    int state = likeDAO.toggleLike(boardIdx, loginMemberIdx);
    response.sendRedirect("boardContent.jsp?boardIdx=" + boardIdx + "&likeState=" + state);
%>
<%
    if (loginMemberIdx <= 0) {
        String uri = request.getRequestURI();
        String qs = request.getQueryString();
        session.setAttribute("returnUrl", uri + (qs != null ? "?" + qs : ""));
%>
<script>
  alert("로그인 후 이용할 수 있습니다.");
  location.href = "<%= request.getContextPath() %>/member/login.jsp";
</script>
<%
        return;
    }
%>