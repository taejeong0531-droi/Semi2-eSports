<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="java.util.List, com.project2.board.*, com.project2.comment.*" %>
<%
    int boardIdx = 0;
    try {
        boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
    } catch (NumberFormatException e) {
        response.sendRedirect("boardList.jsp");
        return;
    }

    String likeState = request.getParameter("likeState");
    BoardDAO boardDAO = new BoardDAO();
    if (likeState == null) {
        boardDAO.updateHitCnt(boardIdx);
    }

    BoardDTO board = boardDAO.getBoard(boardIdx);
    if (board == null) {
        response.sendRedirect("boardList.jsp");
        return;
    }

    boolean canManageBoard = isAdmin || (board.getMemberIdx() == loginMemberIdx);
    BoardLikeDAO likeDAO = new BoardLikeDAO();
    boolean liked = likeDAO.isLiked(boardIdx, loginMemberIdx);

    CommentDAO commentDAO = new CommentDAO();
    List<CommentDTO> comments = commentDAO.getComments(boardIdx);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title><%= board.getTitle() %></title>
</head>
<body>
  <jsp:include page="/header.jsp" />

  <h2>[<%= board.getCategory() %>] <%= board.getTitle() %></h2>
  <p>
    작성자 회원번호: <%= board.getMemberIdx() %> |
    <% if (board.getMatchIdx() != null) { %>경기번호: <%= board.getMatchIdx() %> | <% } %>
    조회수: <%= board.getHitCnt() %> |
    작성일: <%= board.getRegDate() %>
  </p>
  <div><%= board.getContent().replace("\r\n", "<br>").replace("\n", "<br>") %></div>

  <form action="boardLike_ok.jsp" method="post" style="margin-top:12px;">
    <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
    <button type="submit"><%= liked ? "♥ 좋아요 취소" : "♡ 좋아요" %> (<%= board.getLikeCnt() %>)</button>
  </form>

  <div style="margin-top:12px;">
    <a href="boardList.jsp">목록</a>
    <% if (canManageBoard) { %>
      | <a href="boardUpdate.jsp?boardIdx=<%= board.getBoardIdx() %>">수정</a>
      | <a href="boardDelete_ok.jsp?boardIdx=<%= board.getBoardIdx() %>" onclick="return confirm('게시글을 삭제할까요?');">삭제</a>
    <% } %>
    | <a href="<%= request.getContextPath() %>/logout.jsp">로그아웃</a>
  </div>

  <hr>
  <h3>댓글 (<%= comments.size() %>)</h3>
  <ul>
  <% for (CommentDTO c : comments) {
       boolean canDeleteComment = isAdmin || (c.getMemberIdx() == loginMemberIdx);
  %>
    <li>
      회원번호 <%= c.getMemberIdx() %>: <%= c.getContent() %> (<%= c.getRegDate() %>)
      <% if (canDeleteComment) { %>
        <a href="commentDelete_ok.jsp?commentIdx=<%= c.getCommentIdx() %>&boardIdx=<%= board.getBoardIdx() %>"
           onclick="return confirm('댓글을 삭제할까요?');">삭제</a>
      <% } %>
    </li>
  <% } %>
  </ul>

  <form action="commentWrite_ok.jsp" method="post">
    <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
    <input type="text" name="content" placeholder="댓글을 입력하세요" required>
    <button type="submit">댓글 등록</button>
  </form>

  <jsp:include page="/footer.jsp" />
</body>
</html>