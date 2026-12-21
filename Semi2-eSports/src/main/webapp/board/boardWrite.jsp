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
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>게시글 작성</title>
</head>
<body>
  <h2>게시글 작성</h2>
  <p>
    작성자: <strong><%= (loginNickname != null && !loginNickname.isBlank()) ? loginNickname : loginMemberId %></strong>
    <% if ("ADMIN".equalsIgnoreCase(loginRole)) { %>[관리자]<% } %>
  </p>

  <form action="boardWrite_ok.jsp" method="post">
    <p>
      <label for="category">말머리</label>
      <select id="category" name="category" required>
        <option value="FREE" <%= "FREE".equals(defaultCategory) ? "selected" : "" %>>자유</option>
        <option value="MATCH" <%= "MATCH".equals(defaultCategory) ? "selected" : "" %>>경기</option>
        <% if ("ADMIN".equalsIgnoreCase(loginRole)) { %>
          <option value="NOTICE" <%= "NOTICE".equals(defaultCategory) ? "selected" : "" %>>공지</option>
        <% } %>
      </select>
    </p>

    <p>
      <label for="matchIdx">경기 번호 (선택)</label>
      <input type="number" id="matchIdx" name="matchIdx" min="1" placeholder="예: 101">
    </p>

    <p>
      <label for="title">제목</label><br>
      <input type="text" id="title" name="title" required maxlength="200" style="width: 480px;">
    </p>

    <p>
      <label for="content">내용</label><br>
      <textarea id="content" name="content" rows="12" cols="70" required></textarea>
    </p>

    <button type="submit">등록</button>
    <a href="boardList.jsp">목록으로</a>
  </form>
</body>
</html>