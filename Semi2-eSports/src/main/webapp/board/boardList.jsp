<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.text.SimpleDateFormat, java.net.URLEncoder" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%@ page import="com.project2.match.MatchDAO, com.project2.match.MatchDTO" %>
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

    int startPage = ((currentPage - 1) / pageBlock) * pageBlock + 1;
    int endPage = Math.min(startPage + pageBlock - 1, totalPage);
    String encodedCategory = URLEncoder.encode(category, "UTF-8");

    String loginMemberId = (String) session.getAttribute("memberId");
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
  <jsp:include page="/duoheader.jsp" />

  <div class="page-shell" style="margin-top: 16px;">
    <section class="hero-banner">
      <div>
        <div class="hero-kicker">Community Hub · Match &amp; Fan Talk</div>
        <h1 class="hero-title">게시판</h1>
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
                <td><%= dto.getBoardIdx() %></td>
                <td><span class="cat-pill <%= catClass %>"><%= cat != null ? cat : "-" %></span></td>
                <td class="col-title">
                  <a class="post-link" href="boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>&page=<%= currentPage %>&category=<%= encodedCategory %>">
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
<jsp:include page="/duofooter.jsp" />
</body>
</html>