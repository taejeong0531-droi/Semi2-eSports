<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.net.URLEncoder, com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    String category = request.getParameter("category");
    if (category == null) category = "";

    int pageSize = 10;
    int pageBlock = 5;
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

    int startPage = ((currentPage - 1) / pageBlock) * pageBlock + 1;
    int endPage = Math.min(startPage + pageBlock - 1, totalPage);
    String encodedCategory = URLEncoder.encode(category, "UTF-8");

    String loginMemberId = (String) session.getAttribute("memberId");
    String loginNickname = (String) session.getAttribute("nickname");
    String loginRole = (String) session.getAttribute("role");
    boolean isLoggedIn = (loginMemberId != null && !loginMemberId.isEmpty());
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>게시판 목록</title>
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
        <% if (isLoggedIn) { %>
          <div class="user-pill">
            <span><%= (loginNickname != null && !loginNickname.isEmpty()) ? loginNickname : loginMemberId %></span>
            <% if ("ADMIN".equals(loginRole)) { %>
              <span class="admin-tag">ADMIN</span>
            <% } %>
          </div>
        <% } else { %>
          <a href="<%= ctx %>/member/login.jsp" class="btn-ghost btn-sm">로그인</a>
        <% } %>
      </div>
    </header>

    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Community Hub · Match &amp; Fan Talk</div>
        <h1 class="hero-title">게시판</h1>
        <p class="hero-sub">경기 후기, 자유 토론, 공지사항을 확인하세요.</p>
      </div>
      <div class="hero-stat">
        <div class="hero-stat-label">TOTAL POSTS</div>
        <div class="hero-stat-val"><%= totalCount %></div>
      </div>
    </section>

    <main class="content-area">
      <div class="toolbar">
        <form class="filter-form" action="boardList.jsp" method="get">
          <select name="category" class="filter-select">
            <option value="" <%= category.isEmpty() ? "selected" : "" %>>전체</option>
            <option value="FREE" <%= "FREE".equals(category) ? "selected" : "" %>>자유</option>
            <option value="MATCH" <%= "MATCH".equals(category) ? "selected" : "" %>>경기</option>
            <option value="NOTICE" <%= "NOTICE".equals(category) ? "selected" : "" %>>공지</option>
          </select>
          <button type="submit" class="btn-lime">조회</button>
        </form>

        <div>
          <% if (isLoggedIn) { %>
            <a href="boardWrite.jsp" class="btn-lime">글쓰기</a>
          <% } else { %>
            <a href="<%= ctx %>/member/login.jsp" class="btn-ghost">로그인 후 글쓰기</a>
          <% } %>
        </div>
      </div>

      <div class="board-card">
        <table class="board-table">
          <thead>
            <tr>
              <th style="width: 8%;">번호</th>
              <th style="width: 11%;">말머리</th>
              <th>제목</th>
              <th style="width: 11%;">작성자</th>
              <th style="width: 9%;">조회수</th>
              <th style="width: 9%;">좋아요</th>
              <th style="width: 15%;">작성일</th>
            </tr>
          </thead>
          <tbody>
            <% if (list == null || list.isEmpty()) { %>
              <tr><td colspan="7" class="empty-cell">등록된 게시글이 없습니다.</td></tr>
            <% } else {
                 for (BoardDTO dto : list) {
                   String cat = dto.getCategory();
                   String catClass = "cat-free";
                   if ("NOTICE".equals(cat)) catClass = "cat-notice";
                   else if ("MATCH".equals(cat)) catClass = "cat-match";
            %>
              <tr>
                <td><%= dto.getBoardIdx() %></td>
                <td><span class="cat-pill <%= catClass %>"><%= cat != null ? cat : "-" %></span></td>
                <td class="col-title">
                  <a class="post-link" href="boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>&page=<%= currentPage %>&category=<%= encodedCategory %>">
                    <%= dto.getTitle() %>
                  </a>
                  <% if (dto.getMatchIdx() != null) { %>
                    <span class="match-chip">경기 #<%= dto.getMatchIdx() %></span>
                  <% } %>
                </td>
                <td><%= dto.getMemberIdx() %></td>
                <td><%= dto.getHitCnt() %></td>
                <td><%= dto.getLikeCnt() %></td>
                <td><%= dto.getRegDate() %></td>
              </tr>
            <%   }
               } %>
          </tbody>
        </table>
      </div>

      <div class="pagination">
        <% if (startPage > 1) { %>
          <a href="boardList.jsp?page=<%= startPage - 1 %>&category=<%= encodedCategory %>">[이전]</a>
        <% } %>
        <% for (int p = startPage; p <= endPage; p++) { %>
          <% if (p == currentPage) { %>
            <strong>[<%= p %>]</strong>
          <% } else { %>
            <a href="boardList.jsp?page=<%= p %>&category=<%= encodedCategory %>">[<%= p %>]</a>
          <% } %>
        <% } %>
        <% if (endPage < totalPage) { %>
          <a href="boardList.jsp?page=<%= endPage + 1 %>&category=<%= encodedCategory %>">[다음]</a>
        <% } %>
      </div>
    </main>
  </div>
</body>
</html>