<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    int boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    String matchIdxStr = request.getParameter("matchIdx");

    BoardDTO dto = new BoardDTO();
    dto.setBoardIdx(boardIdx);
    dto.setCategory(request.getParameter("category"));
    if (matchIdxStr != null && !matchIdxStr.trim().isEmpty()) {
        dto.setMatchIdx(Integer.parseInt(matchIdxStr.trim()));
    }
    dto.setTitle(request.getParameter("title"));
    dto.setContent(request.getParameter("content"));

    BoardDAO dao = new BoardDAO();
    int result = dao.updateBoardWithRole(dto, loginMemberIdx, isAdmin);

    if (result > 0) {
        response.sendRedirect("boardContent.jsp?boardIdx=" + boardIdx);
    } else {
%>
<script>
  alert("게시글 수정에 실패했거나 권한이 없습니다.");
  history.back();
</script>
<%
    }
%>