<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");

    String loginMemberId = (String) session.getAttribute("memberId");
    String loginNickname = (String) session.getAttribute("nickname");
    String loginRole = (String) session.getAttribute("role");
    boolean isLoggedIn = (loginMemberId != null && !loginMemberId.isEmpty());

    if (!isLoggedIn) {
        out.println("<script>alert('로그인 후 이용할 수 있습니다.'); location.href='../index.jsp';</script>");
        return;
    }

    String defaultCategory = request.getParameter("category");
    if (defaultCategory == null || defaultCategory.isBlank()) {
        defaultCategory = "FREE";
    }

    String ctx = request.getContextPath();
    String displayAuthor = (loginNickname != null && !loginNickname.isBlank()) ? loginNickname : loginMemberId;
    boolean isAdmin = "ADMIN".equalsIgnoreCase(loginRole);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>게시글 작성</title>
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
          <span><%= displayAuthor %></span>
          <% if (isAdmin) { %>
            <span class="admin-tag">ADMIN</span>
          <% } %>
        </div>
        <a href="<%= ctx %>/logout.jsp" class="btn-ghost btn-sm">로그아웃</a>
      </div>
    </header>

    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Community Hub · New Post</div>
        <h1 class="hero-title">게시글 작성</h1>
        <p class="hero-sub">작성자: <strong><%= displayAuthor %></strong> · 경기 후기, 자유 토론, 공지를 남겨보세요.</p>
      </div>
      <div class="hero-stat">
        <div class="hero-stat-label">AUTHOR</div>
        <div class="hero-stat-val"><%= displayAuthor %></div>
      </div>
    </section>

    <main class="content-area">
      <article class="post-card">
        <form action="boardWrite_ok.jsp" method="post" class="form-card">
          <div class="form-grid-2">
            <div class="form-group">
              <label for="category" class="form-label">말머리</label>
              <select id="category" name="category" class="filter-select form-control" required>
                <option value="FREE" <%= "FREE".equals(defaultCategory) ? "selected" : "" %>>자유</option>
                <option value="MATCH" <%= "MATCH".equals(defaultCategory) ? "selected" : "" %>>경기</option>
                <% if (isAdmin) { %>
                  <option value="NOTICE" <%= "NOTICE".equals(defaultCategory) ? "selected" : "" %>>공지</option>
                <% } %>
              </select>
            </div>

            <div class="form-group">
              <label for="matchIdx" class="form-label">경기 번호 (선택)</label>
              <input type="number" id="matchIdx" name="matchIdx" min="1" placeholder="예: 1" class="form-input">
            </div>
          </div>

          <div class="form-group">
            <label for="title" class="form-label">제목</label>
            <input type="text" id="title" name="title" required maxlength="150" placeholder="제목을 입력하세요" class="form-input">
          </div>

          <div class="form-group">
            <label for="content" class="form-label">내용</label>
            <textarea id="content" name="content" rows="12" required placeholder="내용을 입력하세요" class="form-textarea"></textarea>
          </div>

          <div class="form-actions">
            <a href="boardList.jsp" class="btn-ghost">목록으로</a>
            <button type="submit" class="btn-lime">등록</button>
          </div>
        </form>
      </article>
    </main>
  </div>
</body>
</html>