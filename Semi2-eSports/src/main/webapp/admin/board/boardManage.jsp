<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat, java.net.URLEncoder" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%@ page import="com.project2.match.MatchDAO, com.project2.match.MatchDTO" %>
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

    // 경기 번호 -> 경기 정보 맵 (match-chip 표시용)
    Map<Integer, MatchDTO> matchMap = new HashMap<Integer, MatchDTO>();
    try {
        MatchDAO matDao = new MatchDAO();
        ArrayList<MatchDTO> matchList = matDao.MatchAllList();
        if (matchList != null) {
            for (MatchDTO m : matchList) {
                matchMap.put(m.getMatchIdx(), m);
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    SimpleDateFormat matchFmt = new SimpleDateFormat("MM/dd HH:mm");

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
<style>
    .admin-header-box {
        background-color: #161a24;
        border: 1px solid #c8aa6e;
        padding: 15px 20px;
        margin-top: 16px;
        text-align: center;
    }
    .admin-header-box h1 {
        margin: 0 0 8px 0;
        font-size: 22px;
        color: #f0e6d2;
    }
    .admin-badge {
        background-color: #e2012d;
        color: #fff;
        font-size: 12px;
        padding: 2px 6px;
        margin-right: 8px;
        vertical-align: middle;
    }
    .admin-header-links {
        display: inline-flex;
        gap: 14px;
        flex-wrap: wrap;
        justify-content: center;
    }
    .admin-home-link {
        color: #fff;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-nav-box {
        background-color: #161a24;
        border: 1px solid #333;
        padding: 16px 20px;
        margin-top: 12px;
    }
    .admin-nav-title {
        margin: 0 0 12px 0;
        font-size: 16px;
        color: #c8aa6e;
    }
    .admin-menu-list {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
        align-items: center;
    }
    .admin-menu-btn {
        display: inline-block;
        padding: 10px 16px;
        background-color: #232a3a;
        border: 1px solid #555;
        color: #fff;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-menu-btn:hover {
        background-color: #2e374d;
        border-color: #c8aa6e;
    }
    .admin-menu-btn.is-active {
        border-color: #c8aa6e;
        background-color: #2e374d;
    }
    .admin-meta-right {
        margin-left: auto;
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 13px;
        color: #f0e6d2;
    }
</style>
</head>
<body>
  <div class="page-shell">
    <div class="admin-header-box">
      <h1><span class="admin-badge">ADMIN</span>Semi2 eSports 관리자 페이지</h1>
      <div class="admin-header-links">
        <a href="<%= ctx %>/index.jsp" class="admin-home-link">[ 메인 화면으로 돌아가기 ]</a>
        <a href="<%= ctx %>/admin/admin.jsp" class="admin-home-link">[ 관리자 페이지로 돌아가기 ]</a>
      </div>
    </div>

    <div class="admin-nav-box">
      <h2 class="admin-nav-title">관리 메뉴</h2>
      <div class="admin-menu-list">
        <a href="<%= ctx %>/admin/match/Match.jsp" class="admin-menu-btn">대회 / 경기 관리</a>
        <a href="<%= ctx %>/admin/player/PlayerAdd.jsp" class="admin-menu-btn">팀 관리</a>
        <a href="<%= ctx %>/admin/ranking/RankingAdd.jsp" class="admin-menu-btn">랭킹 관리</a>
        <a href="<%= ctx %>/seat/seatManage.jsp" class="admin-menu-btn">좌석 예매 현황 &amp; 수정</a>
        <a href="<%= ctx %>/admin/board/boardManage.jsp" class="admin-menu-btn is-active">커뮤니티 관리</a>
        <div class="admin-meta-right">
          <span><%= adminLabel %></span>
          <a href="<%= ctx %>/logout.jsp" class="btn-ghost btn-sm">로그아웃</a>
        </div>
      </div>
    </div>

    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Admin Console · Community Moderation</div>
        <h1 class="hero-title">커뮤니티 관리</h1>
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
            <button type="button" class="btn-lime" onclick="filterByCategory(document.querySelector('select[name=category]').value)">조회</button>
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
                <th style="width: 5%;"><input type="checkbox" class="table-checkbox" onclick="toggleAll(this)"></th>
                <th style="width: 7%;">번호</th>
                <th style="width: 10%;">말머리</th>
                <th>제목</th>
                <th style="width: 11%;">작성자</th>
                <th style="width: 8%;">조회수</th>
                <th style="width: 8%;">좋아요</th>
                <th style="width: 14%;">작성일</th>
              </tr>
            </thead>
            <tbody>
              <% if (list == null || list.isEmpty()) { %>
                <tr><td colspan="8" class="empty-cell">게시글이 없습니다.</td></tr>
              <% } else {
                   for (BoardDTO dto : list) {
                     String cat = dto.getCategory();
                     String catClass = "cat-free";
                     if ("NOTICE".equals(cat)) catClass = "cat-notice";
                     else if ("MATCH".equals(cat)) catClass = "cat-match";

                     String matchLabel = null;
                     if (dto.getMatchIdx() != null) {
                       MatchDTO matched = matchMap.get(dto.getMatchIdx());
                       if (matched != null) {
                         String dStr = (matched.getMatchDate() != null) ? matchFmt.format(matched.getMatchDate()) : "";
                         String t1 = (matched.getTeam1Name() != null) ? matched.getTeam1Name() : "";
                         String t2 = (matched.getTeam2Name() != null) ? matched.getTeam2Name() : "";
                         matchLabel = (dStr.isEmpty() ? "" : dStr + " ") + t1 + " vs " + t2;
                       } else {
                         matchLabel = "경기 #" + dto.getMatchIdx();
                       }
                     }
              %>
                <tr>
                  <td><input type="checkbox" class="table-checkbox" name="boardIdx" value="<%= dto.getBoardIdx() %>"></td>
                  <td><%= dto.getBoardIdx() %></td>
                  <td><span class="cat-pill <%= catClass %>"><%= cat != null ? cat : "-" %></span></td>
                  <td class="col-title">
                    <a class="post-link" href="<%= ctx %>/board/boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>">
                      <%= dto.getTitle() %>
                    </a>
                    <% if (matchLabel != null) { %>
                      <span class="match-chip"><%= matchLabel %></span>
                    <% } %>
                  </td>
                  <td><%= dto.getWriterName() != null ? dto.getWriterName() : dto.getMemberIdx() %></td>
                  <td><%= dto.getHitCnt() %></td>
                  <td><%= dto.getLikeCnt() %></td>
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