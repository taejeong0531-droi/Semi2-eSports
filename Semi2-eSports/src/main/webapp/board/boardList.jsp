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
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>게시판 목록</title>
</head>
<body>
  <div style="display:flex; align-items:center; gap:12px;">
    <h2 style="margin:0;">게시판</h2>
    <a href="../index.jsp">홈으로</a>
  </div>

  <form action="boardList.jsp" method="get">
    <select name="category">
      <option value="" <%= category.isEmpty() ? "selected" : "" %>>전체</option>
      <option value="FREE" <%= "FREE".equals(category) ? "selected" : "" %>>자유</option>
      <option value="MATCH" <%= "MATCH".equals(category) ? "selected" : "" %>>경기</option>
      <option value="NOTICE" <%= "NOTICE".equals(category) ? "selected" : "" %>>공지</option>
    </select>
    <button type="submit">조회</button>

    <% if (isLoggedIn) { %>
      <a href="boardWrite.jsp">글쓰기</a>
    <% } else { %>
      <a href="../login.jsp">로그인 후 글쓰기</a>
    <% } %>
  </form>

  <table border="1" cellpadding="8" cellspacing="0" width="100%">
    <thead>
      <tr>
        <th>번호</th>
        <th>말머리</th>
        <th>제목</th>
        <th>작성자</th>
        <th>조회수</th>
        <th>좋아요</th>
        <th>작성일</th>
      </tr>
    </thead>
    <tbody>
      <% if (list == null || list.isEmpty()) { %>
        <tr><td colspan="7" align="center">등록된 게시글이 없습니다.</td></tr>
      <% } else {
           for (BoardDTO dto : list) { %>
        <tr>
          <td><%= dto.getBoardIdx() %></td>
          <td><%= dto.getCategory() != null ? dto.getCategory() : "-" %></td>
          <td>
            <a href="boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>&page=<%= currentPage %>&category=<%= encodedCategory %>">
              <%= dto.getTitle() %>
            </a>
            <% if (dto.getMatchIdx() != null) { %>
              <span>[경기 #<%= dto.getMatchIdx() %>]</span>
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

  <div style="margin-top:12px;">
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
</body>
</html>