<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.match.*, com.project2.player.*" %>
<%
  int matchIdx = 0, setNo = 1;
  try {
    matchIdx = Integer.parseInt(request.getParameter("match_idx"));
    setNo = Integer.parseInt(request.getParameter("set_no"));
  } catch (NumberFormatException ignored) {}

  MatchDAO mdao = new MatchDAO();
  ArrayList<MatchDTO> matches = mdao.MatchAllList();
  MatchDTO selected = null;
  for (MatchDTO m : matches) {
    if (m.getMatchIdx() == matchIdx) selected = m;
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 기록 입력</title>
  <style>
    table { border-collapse: collapse; margin-bottom: 20px; }
    th, td { border: 1px solid #ccc; padding: 6px 12px; text-align: center; }
    input[type=number] { width: 70px; }
  </style>
</head>
<body>
  <h2>선수 기록 입력</h2>

  <form method="get" action="PlayerStatAdd.jsp">
    <select name="match_idx" required>
      <option value="">-- 경기 선택 --</option>
      <% for (MatchDTO m : matches) {
           if ("취소".equals(m.getStatus())) continue; %>
        <option value="<%= m.getMatchIdx() %>" <%= m.getMatchIdx() == matchIdx ? "selected" : "" %>>
          <%= m.getMatchIdx() %>경기: <%= m.getTeam1Name() %> vs <%= m.getTeam2Name() %> (<%= m.getStatus() %>)
        </option>
      <% } %>
    </select>
    <select name="set_no">
      <% for (int i = 1; i <= 5; i++) { %>
        <option value="<%= i %>" <%= i == setNo ? "selected" : "" %>><%= i %>세트</option>
      <% } %>
    </select>
    <button type="submit">선수 불러오기</button>
  </form>

  <% if (selected != null) { %>
  <h3><%= selected.getMatchIdx() %>경기 <%= setNo %>세트</h3>
  <form method="post" action="PlayerStatAdd_ok.jsp">
    <input type="hidden" name="match_idx" value="<%= matchIdx %>">
    <input type="hidden" name="set_no" value="<%= setNo %>">
    <%
      int[] teams = { selected.getTeam1Idx(), selected.getTeam2Idx() };
      String[] names = { selected.getTeam1Name(), selected.getTeam2Name() };
      for (int i = 0; i < 2; i++) {
        ArrayList<PlayerDTO> players = new PlayerDAO().getPlayersByTeam(teams[i]);
    %>
      <h4><%= names[i] %></h4>
      <% if (players.isEmpty()) { %>
        <p>등록된 선수가 없습니다.</p>
      <% } else { %>
        <table>
          <tr><th>선수</th><th>포지션</th><th>킬</th><th>데스</th><th>어시</th><th>CS</th></tr>
          <% for (PlayerDTO p : players) { %>
            <tr>
              <td><%= p.getPlayer_nick() %></td>
              <td><%= p.getPosition() %></td>
              <td><input type="number" min="0" name="k_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" name="d_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" name="a_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" name="cs_<%= p.getPlayer_idx() %>"></td>
            </tr>
          <% } %>
        </table>
      <% } %>
    <% } %>
    <button type="submit">저장</button>
  </form>
  <% } %>
</body>
</html>
