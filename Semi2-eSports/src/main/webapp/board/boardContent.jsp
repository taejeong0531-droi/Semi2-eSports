<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="boardAuth.jsp" %>
<%@ page import="java.util.List, java.text.SimpleDateFormat, com.project2.board.*, com.project2.comment.*, com.project2.match.*" %>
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

    String matchLabel = null;
    if (board.getMatchIdx() != null) {
        try {
            MatchDAO matchDAO = new MatchDAO();
            MatchDTO matched = matchDAO.MatchList(board.getMatchIdx());
            if (matched != null && matched.getMatchIdx() > 0) {
                SimpleDateFormat matchFmt = new SimpleDateFormat("MM/dd HH:mm");
                String dStr = (matched.getMatchDate() != null) ? matchFmt.format(matched.getMatchDate()) : "";
                String t1 = (matched.getTeam1Name() != null) ? matched.getTeam1Name() : "";
                String t2 = (matched.getTeam2Name() != null) ? matched.getTeam2Name() : "";
                matchLabel = (dStr.isEmpty() ? "" : dStr + " ") + t1 + " vs " + t2;
            } else {
                matchLabel = "경기 #" + board.getMatchIdx();
            }
        } catch (Exception e) {
            matchLabel = "경기 #" + board.getMatchIdx();
        }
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
  <jsp:include page="/duoheader.jsp" />

  <div class="page-shell">
    <main class="content-area">
      <article class="post-card">
        <div class="post-header">
          <div class="post-meta-top">
            <span class="cat-pill <%= catClass %>"><%= board.getCategory() %></span>
            <% if (matchLabel != null) { %>
              <span class="match-chip"><%= matchLabel %></span>
            <% } %>
          </div>
          <h1 class="post-title"><%= board.getTitle() %></h1>
          <div class="post-meta">
            <span>작성자: <strong><%= board.getWriterName() != null ? board.getWriterName() : board.getMemberIdx() %></strong></span>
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
                <span class="comment-author"><%= c.getWriterName() != null ? c.getWriterName() : ("회원번호 " + c.getMemberIdx()) %></span>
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
<jsp:include page="/duofooter.jsp" />
</body>
</html>