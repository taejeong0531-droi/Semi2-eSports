<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.comment.CommentDAO, com.project2.comment.CommentDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    int boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    String content = request.getParameter("content");

    if (content == null || content.trim().isEmpty()) {
%>
<script>
  alert("댓글 내용을 입력하세요.");
  history.back();
</script>
<%
        return;
    }

    CommentDTO dto = new CommentDTO();
    dto.setBoardIdx(boardIdx);
    dto.setMemberIdx(loginMemberIdx);
    dto.setContent(content.trim());

    CommentDAO dao = new CommentDAO();
    int result = dao.insertComment(dto);

    if (result > 0) {
        response.sendRedirect("boardContent.jsp?boardIdx=" + boardIdx);
    } else {
%>
<script>
  alert("댓글 등록에 실패했습니다.");
  history.back();
</script>
<%
    }
%>