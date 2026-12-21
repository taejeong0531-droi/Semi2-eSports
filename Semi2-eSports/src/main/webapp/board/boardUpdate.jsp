<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%
    int boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    BoardDAO dao = new BoardDAO();
    BoardDTO board = dao.getBoard(boardIdx);

    if (board == null) {
        response.sendRedirect("boardList.jsp");
        return;
    }
    if (!isAdmin && board.getMemberIdx() != loginMemberIdx) {
%>
<script>
  alert("수정 권한이 없습니다.");
  location.href = "boardContent.jsp?boardIdx=<%= boardIdx %>";
</script>
<%
        return;
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>게시글 수정</title>
</head>
<body>
  <jsp:include page="/header.jsp" />

  <h2>게시글 수정</h2>
  <form action="boardUpdate_ok.jsp" method="post">
    <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
    <p>
      카테고리:
      <select name="category" required>
        <option value="FREE" <%= "FREE".equals(board.getCategory()) ? "selected" : "" %>>자유</option>
        <option value="MATCH" <%= "MATCH".equals(board.getCategory()) ? "selected" : "" %>>경기</option>
        <option value="NOTICE" <%= "NOTICE".equals(board.getCategory()) ? "selected" : "" %>>공지</option>
      </select>
    </p>
    <p>경기번호(선택): <input type="number" name="matchIdx" value="<%= board.getMatchIdx() != null ? board.getMatchIdx() : "" %>"></p>
    <p>제목: <input type="text" name="title" value="<%= board.getTitle() %>" required></p>
    <p>내용:<br><textarea name="content" rows="8" cols="60" required><%= board.getContent() %></textarea></p>
    <button type="submit">수정 완료</button>
    <a href="boardContent.jsp?boardIdx=<%= board.getBoardIdx() %>">취소</a>
  </form>

  <jsp:include page="/footer.jsp" />
</body>
</html>