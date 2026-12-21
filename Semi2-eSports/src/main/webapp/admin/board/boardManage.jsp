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
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>커뮤니티 관리</title>
</head>
<body>
  <div>
    <h2>커뮤니티 관리</h2>
    <div>
      <a href="adminAuth.jsp">관리자 홈</a>
      <a href="<%= request.getContextPath() %>/board/boardList.jsp">사용자 게시판 보기</a>
    </div>
  </div>

  <form action="boardManage.jsp" method="get">
    <select name="category">
      <option value="" <%= category.isEmpty() ? "selected" : "" %>>전체</option>
      <option value="NOTICE" <%= "NOTICE".equals(category) ? "selected" : "" %>>공지</option>
      <option value="MATCH" <%= "MATCH".equals(category) ? "selected" : "" %>>경기</option>
      <option value="FREE" <%= "FREE".equals(category) ? "selected" : "" %>>자유</option>
    </select>
    <button type="submit">조회</button>
  </form>

  <form action="boardDelete_ok.jsp" method="post" onsubmit="return confirm('선택한 게시글을 삭제할까요?');">
    <button type="submit">선택 삭제</button>
    <table border="1" cellpadding="8" cellspacing="0" width="100%">
      <thead>
        <tr>
          <th><input type="checkbox" onclick="toggleAll(this)"></th>
          <th>번호</th>
          <th>말머리</th>
          <th>제목</th>
          <th>작성자IDX</th>
          <th>조회수</th>
          <th>작성일</th>
        </tr>
      </thead>
      <tbody>
        <% if (list == null || list.isEmpty()) { %>
          <tr><td colspan="7" align="center">게시글이 없습니다.</td></tr>
        <% } else {
             for (BoardDTO dto : list) { %>
          <tr>
            <td align="center"><input type="checkbox" name="boardIdx" value="<%= dto.getBoardIdx() %>"></td>
            <td><%= dto.getBoardIdx() %></td>
            <td><%= dto.getCategory() %></td>
            <td>
              <a href="<%= request.getContextPath() %>/board/boardContent.jsp?boardIdx=<%= dto.getBoardIdx() %>">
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
  </form>

  <div>
    <% for (int p = 1; p <= totalPage; p++) { %>
      <a href="boardManage.jsp?page=<%= p %>&category=<%= encodedCategory %>">[<%= p %>]</a>
    <% } %>
  </div>

  <script>
    function toggleAll(master) {
      document.querySelectorAll('input[name="boardIdx"]').forEach(cb => cb.checked = master.checked);
    }
  </script>
</body>
</html>