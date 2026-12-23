<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.net.URLEncoder, com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%@ include file="adminAuth.jsp" %>
<%
    request.setCharacterEncoding("UTF-8");
    String category = request.getParameter("category");
    if (category == null) category = "";

    int pageSize = 15;
    int currentPage = 1;
    try {
        if (request.getParameter("page") != null) {
            currentPage = Integer.parseInt(request.getParameter("page"));
        }
    } catch (NumberFormatException e) {
        currentPage = 1;
    }

    BoardDAO dao = new BoardDAO();
    int totalCount = dao.getTotalCount(category);
    int totalPage = (totalCount == 0) ? 1 : ((totalCount - 1) / pageSize + 1);
    if (currentPage < 1) currentPage = 1;
    if (currentPage > totalPage) currentPage = totalPage;

    int startRow = (currentPage - 1) * pageSize + 1;
    int endRow = currentPage * pageSize;
    List<BoardDTO> list = dao.getBoardList(startRow, endRow, category);
    String encodedCategory = URLEncoder.encode(category, "UTF-8");

    String ctx = request.getContextPath();
    String loginMemberId = (String) session.getAttribute("memberId");
    String loginNickname = (String) session.getAttribute("nickname");
    String adminLabel = (loginNickname != null && !loginNickname.isBlank())
            ? loginNickname
            : (loginMemberId != null && !loginMemberId.isBlank() ? loginMemberId : "ADMIN");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>커뮤니티 관리</title>
<link rel="stylesheet" href="<%= ctx %>/css/main.css">
</head>
<body>
  <div class="page-shell">
    <header class="topbar">
      <div class="topbar-left">
        <a href="<%= ctx %>/member/index.jsp" class="brand">SEMI2<span>.GG</span></a>
        <nav class="nav-links">
          <a href="/Semi2-eSports/admin/admin.jsp" class="nav-link">관리자 홈</a>
          <a href="boardManage.jsp" class="nav-link active">커뮤니티 관리</a>
          <a href="<%= ctx %>/board/boardList.jsp" class="nav-link">사용자 게시판</a>
        </nav>
      </div>
      <div class="topbar-right">
        <div class="user-pill">
          <span><%= adminLabel %></span>
          <span class="admin-tag">ADMIN</span>
        </div>
        <a href="<%= ctx %>/logout.jsp" class="btn-ghost btn-sm">로그아웃</a>
      </div>
    </header>

    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Admin Console · Community Moderation</div>
        <h1 class="hero-title">커뮤니티 관리</h1>
        <p class="hero-sub">게시글 말머리별 조회와 일괄 삭제를 관리합니다.</p>
      </div>
      <div class="hero-stat">
        <div class="hero-stat-label">TOTAL POSTS</div>
        <div class="hero-stat-val"><%= totalCount %></div>
      </div>
    </section>

    <main class="content-area">
      <form action="boardDelete_ok.jsp" method="post" onsubmit="return confirm('선택한 게시글을 삭제할까요?');">
        <div class="toolbar">
          <div class="filter-form">
            <select name="category" class="filter-select" onchange="filterByCategory(this.value)">
              <option value="" <%= category.isEmpty() ? "selected" : "" %>>전체</option>
              <option value="NOTICE" <%= "NOTICE".equals(category) ? "selected" : "" %>>공지</option>
              <option value="MATCH" <%= "MATCH".equals(category) ? "selected" : "" %>>경기</option>
              <option value="FREE" <%= "FREE".equals(category) ? "selected" : "" %>>자유</option>
            </select>
            <button type="button" class="btn-ghost" onclick="filterByCategory(document.querySelector('select[name=category]').value)">조회</button>
          </div>

          <div class="action-group">
            <a href="<%= ctx %>/board/boardList.jsp" class="btn-ghost">사용자 게시판 보기</a>
            <button type="submit" class="btn-danger">선택 삭제</button>
          </div>
        </div>

        <div class="board-card">
          <table class="board-table">
            <thead>
              <tr>
                <th style="width: 6%;"><input type="checkbox" class="table-checkbox" onclick="toggleAll(this)"></th>
                <th style="width: 8%;">번호</th>
                <th style="width: 11%;">말머리</th>
                <th>제목</th>
                <th style="width: 12%;">작성자IDX</th>
                <th style="width: 9%;">조회수</th>
                <th style="width: 15%;">작성일</th>
              </tr>
            </thead>
            <tbody>
              <% if (list == null || list.isEmpty()) { %>
                <tr><td colspan="7" class="empty-cell">게시글이 없습니다.</td></tr>
              <% } else {
                   for (BoardDTO dto : list) {
                     String cat = dto.getCategory();
                     String catClass = "cat-free";
                     if ("NOTICE".equals(cat)) catClass = "cat-notice";
                     else if ("MATCH".equals(cat)) catClass = "cat-match";
              %>
                <tr>
                  <td><input type="checkbox" class="table-checkbox" name="boardIdx" value="<%= dto.getBoardIdx() %>"></td>
                  <td><%= dto.getBoardIdx() %></td>
                  <td><span class="cat-pill <%= catClass %>"><%= cat != null ? cat : "-" %></span></td>
                  <td class="col-title">
                    <a class="post-link" href="<%= ctx %>/board/boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>">
                      <%= dto.getTitle() %>
                    </a>
                  </td>
                  <td><%= dto.getMemberIdx() %></td>
                  <td><%= dto.getHitCnt() %></td>
                  <td><%= dto.getRegDate() %></td>
                </tr>
              <%   }
                 } %>
            </tbody>
          </table>
        </div>
      </form>

      <div class="pagination">
        <% for (int p = 1; p <= totalPage; p++) { %>
          <% if (p == currentPage) { %>
            <strong>[<%= p %>]</strong>
          <% } else { %>
            <a href="boardManage.jsp?page=<%= p %>&category=<%= encodedCategory %>">[<%= p %>]</a>
          <% } %>
        <% } %>
      </div>
    </main>
  </div>

  <script>
    function toggleAll(master) {
      document.querySelectorAll('input[name="boardIdx"]').forEach(cb => cb.checked = master.checked);
    }
    function filterByCategory(category) {
      const params = new URLSearchParams();
      if (category) params.set('category', category);
      const query = params.toString();
      location.href = query ? ('boardManage.jsp?' + query) : 'boardManage.jsp';
    }
  </script>
</body>
</html>