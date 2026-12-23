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
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>게시글 수정</title>
  <link rel="stylesheet" href="<%= ctx %>/css/main.css">
</head>
<body>
  <jsp:include page="/duoheader.jsp" />

  <div class="page-shell" style="margin-top: 16px;">
    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Community Hub · Edit Post</div>
        <h1 class="hero-title">게시글 수정</h1>
        <p class="hero-sub">게시글 #<%= board.getBoardIdx() %> 내용을 수정합니다.</p>
      </div>
    </section>

    <main class="content-area">
      <article class="post-card">
        <form action="boardUpdate_ok.jsp" method="post" class="form-card">
          <input type="hidden" name="boardIdx" value="<%= board.getBoardIdx() %>">
          <div class="form-grid-2">
            <div class="form-group">
              <label for="category" class="form-label">말머리</label>
              <select id="category" name="category" class="filter-select form-control" required>
                <option value="FREE" <%= "FREE".equals(board.getCategory()) ? "selected" : "" %>>자유</option>
                <option value="MATCH" <%= "MATCH".equals(board.getCategory()) ? "selected" : "" %>>경기</option>
                <% if (isAdmin) { %>
                  <option value="NOTICE" <%= "NOTICE".equals(board.getCategory()) ? "selected" : "" %>>공지</option>
                <% } %>
              </select>
            </div>

            <div class="form-group">
              <label for="matchIdx" class="form-label">경기 번호 (선택)</label>
              <input type="number" id="matchIdx" name="matchIdx" min="1" class="form-input" value="<%= board.getMatchIdx() != null ? board.getMatchIdx() : "" %>">
            </div>
          </div>

          <div class="form-group">
            <label for="title" class="form-label">제목</label>
            <input type="text" id="title" name="title" class="form-input" value="<%= board.getTitle() %>" required maxlength="150">
          </div>

          <div class="form-group">
            <label for="content" class="form-label">내용</label>
            <textarea id="content" name="content" rows="12" class="form-textarea" required><%= board.getContent() %></textarea>
          </div>

          <div class="form-actions">
            <a href="boardContent.jsp?boardIdx=<%= board.getBoardIdx() %>" class="btn-ghost">취소</a>
            <button type="submit" class="btn-lime">수정 완료</button>
          </div>
        </form>
      </article>
    </main>
  </div>
<jsp:include page="/duofooter.jsp" />
</body>
</html>