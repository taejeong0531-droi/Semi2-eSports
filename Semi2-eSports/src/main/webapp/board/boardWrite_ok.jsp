<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%
    request.setCharacterEncoding("UTF-8");

    if (loginMemberId == null || loginMemberId.trim().isEmpty() || loginMemberIdx <= 0) {
%>
<script>
  alert("로그인 후 게시글을 작성할 수 있습니다.");
  location.href = "<%= request.getContextPath() %>/member/login.jsp";
</script>
<%
        return;
    }

    String category = request.getParameter("category");
    if (category == null || category.trim().isEmpty()) {
        category = "FREE";
    } else {
        category = category.trim();
    }

    if ("NOTICE".equalsIgnoreCase(category) && !isAdmin) {
        category = "FREE";
    }

    Integer matchIdx = null;
    String matchIdxParam = request.getParameter("matchIdx");
    if (matchIdxParam != null && !matchIdxParam.trim().isEmpty()) {
        try {
            int parsed = Integer.parseInt(matchIdxParam.trim());
            if (parsed > 0) matchIdx = parsed;
        } catch (NumberFormatException ignored) {}
    }

    String title = request.getParameter("title");
    String content = request.getParameter("content");

    if (title == null || title.trim().isEmpty()) {
%>
<script>
  alert("제목을 입력해주세요.");
  history.back();
</script>
<%
        return;
    }

    if (content == null || content.trim().isEmpty()) {
%>
<script>
  alert("내용을 입력해주세요.");
  history.back();
</script>
<%
        return;
    }

    BoardDTO dto = new BoardDTO();
    dto.setMemberIdx(loginMemberIdx);
    dto.setMatchIdx(matchIdx);
    dto.setCategory(category);
    dto.setTitle(title.trim());
    dto.setContent(content.trim());

    int result = new BoardDAO().insertBoard(dto);
    if (result > 0) {
        response.sendRedirect("boardList.jsp");
    } else {
%>
<script>
  alert("게시글 등록에 실패했습니다.");
  history.back();
</script>
<%
    }
%>