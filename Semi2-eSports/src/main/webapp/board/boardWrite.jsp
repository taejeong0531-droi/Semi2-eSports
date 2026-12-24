<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.match.MatchDAO, com.project2.match.MatchDTO" %>
<%
    request.setCharacterEncoding("UTF-8");

    String loginMemberId = (String) session.getAttribute("memberId");
    String loginNickname = (String) session.getAttribute("nickname");
    String loginRole = (String) session.getAttribute("role");
    boolean isLoggedIn = (loginMemberId != null && !loginMemberId.isEmpty());

    if (!isLoggedIn) {
        out.println("<script>alert('로그인 후 이용할 수 있습니다.'); location.href='" + request.getContextPath() + "/member/login.jsp';</script>");
        return;
    }

    String defaultCategory = request.getParameter("category");
    if (defaultCategory == null || defaultCategory.isBlank()) {
        defaultCategory = "FREE";
    }

    String selectedMatchIdx = request.getParameter("matchIdx");
    if (selectedMatchIdx == null) selectedMatchIdx = "";

    ArrayList<MatchDTO> matchList = new ArrayList<MatchDTO>();
    try {
        MatchDAO matDao = new MatchDAO();
        ArrayList<MatchDTO> fetched = matDao.MatchAllList();
        if (fetched != null) matchList = fetched;
    } catch (Exception e) {
        e.printStackTrace();
    }
    SimpleDateFormat matchFmt = new SimpleDateFormat("MM/dd HH:mm");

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
  <jsp:include page="/duoheader.jsp" />

  <div class="page-shell" style="margin-top: 16px;">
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
              <select id="category" name="category" class="filter-select form-control" required onchange="toggleMatchSelect();">
                <option value="FREE" <%= "FREE".equals(defaultCategory) ? "selected" : "" %>>자유</option>
                <option value="MATCH" <%= "MATCH".equals(defaultCategory) ? "selected" : "" %>>경기</option>
                <% if (isAdmin) { %>
                  <option value="NOTICE" <%= "NOTICE".equals(defaultCategory) ? "selected" : "" %>>공지</option>
                <% } %>
              </select>
            </div>

            <div class="form-group">
              <label for="matchIdx" class="form-label">경기 선택 (선택)</label>
              <select id="matchIdx" name="matchIdx" class="filter-select form-control">
                <option value="">선택 안 함</option>
                <% for (MatchDTO m : matchList) {
                    String mIdxStr = String.valueOf(m.getMatchIdx());
                    String dateStr = (m.getMatchDate() != null) ? matchFmt.format(m.getMatchDate()) : "날짜미정";
                    String t1 = (m.getTeam1Name() != null) ? m.getTeam1Name() : "";
                    String t2 = (m.getTeam2Name() != null) ? m.getTeam2Name() : "";
                    String round = (m.getRoundName() != null && !m.getRoundName().isBlank()) ? " · " + m.getRoundName() : "";
                %>
                  <option value="<%= mIdxStr %>" <%= mIdxStr.equals(selectedMatchIdx) ? "selected" : "" %>>
                    [<%= dateStr %>] <%= t1 %> vs <%= t2 %><%= round %>
                  </option>
                <% } %>
              </select>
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

  <script>
    function toggleMatchSelect() {
      var category = document.getElementById('category').value;
      var matchSelect = document.getElementById('matchIdx');
      if (category === 'MATCH') {
        matchSelect.disabled = false;
      } else {
        matchSelect.value = '';
        matchSelect.disabled = true;
      }
    }
    toggleMatchSelect();
  </script>

<jsp:include page="/duofooter.jsp" />
</body>
</html>