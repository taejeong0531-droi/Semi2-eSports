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
    BoardLikeDAO likedDAO = new BoardLikeDAO();
    boolean liked = likedDAO.isLiked(boardIdx, loginMemberIdx);
    int likeCount = likedDAO.getLikeCount(boardIdx);

    CommentDAO commentDAO = new CommentDAO();
    List<CommentDTO> comments = commentDAO.getComments(boardIdx);

    String ctx = request.getContextPath();
    String cat = board.getCategory();
    String catClass = "cat-free";
    if ("NOTICE".equals(cat)) catClass = "cat-notice";
    else if ("MATCH".equals(cat)) catClass = "cat-match";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title><%= board.getTitle() %></title>
  <link rel="stylesheet" href="<%= ctx %>/css/main.css">
</head>
<body>
  <div class="page-shell">
    <header class="topbar">
      <div class="topbar-left">
        <a href="<%= ctx %>/index.jsp" class="brand">SEMI2<span>.GG</span></a>
        <nav class="nav-links">
          <a href="<%= ctx %>/index.jsp" class="nav-link">홈</a>
          <a href="boardList.jsp" class="nav-link active">커뮤니티</a>
        </nav>
      </div>
      <div class="topbar-right">
        <div class="user-pill">
          <span>회원 #<%= loginMemberIdx %></span>
          <% if (isAdmin) { %>
            <span class="admin-tag">ADMIN</span>
          <% } %>
        </div>
        <a href="<%= ctx %>/Semi2-eSports/member/logout.jsp" class="btn-ghost" style="height:32px; padding:0 12px; font-size:12px;">로그아웃</a>
      </div>
    </header>

    <main class="content-area">
      <article class="post-card">
        <div class="post-header">
          <div class="post-meta-top">
            <span class="cat-pill <%= catClass %>"><%= board.getCategory() %></span>
            <% if (board.getMatchIdx() != null) { %>
              <span class="match-chip">경기 #<%= board.getMatchIdx() %></span>
            <% } %>
          </div>
          <h1 class="post-title"><%= board.getTitle() %></h1>
          <div class="post-meta">
            <span>작성자 회원번호: <strong><%= board.getMemberIdx() %></strong></span>
            <span>조회수: <strong><%= board.getHitCnt() %></strong></span>
            <span>작성일: <strong><%= board.getRegDate() %></strong></span>
          </div>
        </div>

        <div class="post-body">
          <%= board.getContent().replace("\r\n", "<br>").replace("\n", "<br>") %>
        </div>

        <div class="post-actions">
          <form action="boardLike_ok.jsp" method="post" class="action-group">
            <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
            <button type="submit" class="<%= liked ? "btn-liked" : "btn-lime" %>">
 				 <%= liked ? "♥ 좋아요 취소" : "♡ 좋아요" %> (<%= likeCount %>)
			</button>
          </form>

          <div class="action-group">
            <a href="boardList.jsp" class="btn-ghost">목록</a>
            <% if (canManageBoard) { %>
              <a href="boardUpdate.jsp?boardIdx=<%= board.getBoardIdx() %>" class="btn-ghost">수정</a>
              <a href="boardDelete_ok.jsp?boardIdx=<%= board.getBoardIdx() %>" class="btn-danger"
                 onclick="return confirm('게시글을 삭제할까요?');">삭제</a>
            <% } %>
          </div>
        </div>
      </article>

      <section class="comment-section">
        <h3 class="comment-title">댓글 <span>(<%= comments.size() %>)</span></h3>

        <ul class="comment-list">
          <% if (comments == null || comments.isEmpty()) { %>
            <li class="comment-empty">아직 등록된 댓글이 없습니다.</li>
          <% } else {
               for (CommentDTO c : comments) {
                 boolean canDeleteComment = isAdmin || (c.getMemberIdx() == loginMemberIdx);
          %>
            <li class="comment-item">
              <div>
                <span class="comment-author">회원번호 <%= c.getMemberIdx() %></span>
                <span class="comment-text"><%= c.getContent() %></span>
                <span class="comment-date"><%= c.getRegDate() %></span>
              </div>
              <% if (canDeleteComment) { %>
                <a href="commentDelete_ok.jsp?commentIdx=<%= c.getCommentIdx() %>&boardIdx=<%= board.getBoardIdx() %>"
                   class="comment-del-link"
                   onclick="return confirm('댓글을 삭제할까요?');">삭제</a>
              <% } %>
            </li>
          <%   }
             } %>
        </ul>

        <form action="commentWrite_ok.jsp" method="post" class="comment-form">
          <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
          <input type="text" name="content" class="comment-input" placeholder="댓글을 입력하세요" required>
          <button type="submit" class="btn-lime">댓글 등록</button>
        </form>
      </section>
    </main>
  </div>
</body>
</html>