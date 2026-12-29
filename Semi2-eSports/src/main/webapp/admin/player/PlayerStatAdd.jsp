<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.match.*, com.project2.player.*" %>
<%@ include file="../board/adminAuth.jsp" %>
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
  // 선택한 경기의 게임에 따라 입력칸이 바뀜 (2 = 발로란트)
  boolean isVal = selected != null && selected.getGameIdx() == 2;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 기록 입력</title>
  <link rel="stylesheet" type="text/css" href="../../css/admin.css">
  <link rel="stylesheet" type="text/css" href="../../css/adminForm.css?v=2">
</head>
<body>
<%@include file="../adminheader.jsp" %>

<div class="admin-form-wrap">
  <div class="sub-nav">
    <a href="../player/PlayerAdd.jsp">선수 추가</a>
    <a href="../ranking/RankingAdd.jsp">경기 결과 등록</a>
    <a href="../player/PlayerStatAdd.jsp" class="is-active">선수 기록 입력</a>
  </div>

  <form method="get" action="PlayerStatAdd.jsp">
    <fieldset>
    <legend>경기 / 세트 선택</legend>
    <div class="select-bar">
    <select name="match_idx" required>
      <option value="">-- 경기 선택 --</option>
      <% for (MatchDTO m : matches) {
           if ("취소".equals(m.getStatus())) continue; %>
        <option value="<%= m.getMatchIdx() %>" <%= m.getMatchIdx() == matchIdx ? "selected" : "" %>>
          [<%= m.getGameName() %>] <%= m.getMatchIdx() %>경기: <%= m.getTeam1Name() %> vs <%= m.getTeam2Name() %> (<%= m.getStatus() %>)
        </option>
      <% } %>
    </select>
    <select name="set_no">
      <% for (int i = 1; i <= 5; i++) { %>
        <option value="<%= i %>" <%= i == setNo ? "selected" : "" %>><%= i %>세트</option>
      <% } %>
    </select>
    <button type="submit">선수 불러오기</button>
    </div>
    </fieldset>
  </form>

  <% if (selected != null) { %>
  <form method="post" action="PlayerStatAdd_ok.jsp">
    <input type="hidden" name="match_idx" value="<%= matchIdx %>">
    <input type="hidden" name="set_no" value="<%= setNo %>">
    <% if (!isVal) {
         double playMin = new PlayerDAO().getPlayMin(matchIdx, setNo); %>
    <fieldset>
      <legend>경기 시간</legend>
      <% if (playMin < 0) { %>
        <span class="form-hint">경기 결과가 등록된 세트만 경기 시간을 입력할 수 있습니다.</span>
      <% } else { %>
        <div class="select-bar">
          <input type="number" name="play_min" min="1" max="120" step="0.1"
                 value="<%= playMin > 0 ? String.valueOf(playMin) : "" %>" placeholder="예: 32.5">
          <span class="form-hint">분 단위 (32분 30초 = 32.5). 분당 CS 계산에 사용됩니다.</span>
        </div>
      <% } %>
    </fieldset>
    <% } %>
    <div class="form-grid">
    <%
      int[] teams = { selected.getTeam1Idx(), selected.getTeam2Idx() };
      String[] names = { selected.getTeam1Name(), selected.getTeam2Name() };
      for (int i = 0; i < 2; i++) {
        ArrayList<PlayerDTO> players = new PlayerDAO().getPlayersByTeam(teams[i]);
    %>
      <fieldset>
      <legend><%= names[i] %> - <%= selected.getMatchIdx() %>경기 <%= setNo %>세트</legend>
      <% if (players.isEmpty()) { %>
        <p class="form-hint">등록된 선수가 없습니다.</p>
      <% } else { %>
        <table class="stat-table">
          <tr><th>선수</th><th>포지션</th><th>킬</th><th>데스</th><th>어시</th><%= isVal ? "<th>ACS</th><th>ADR</th>" : "<th>CS</th>" %></tr>
          <% for (PlayerDTO p : players) { %>
            <tr>
              <td><%= p.getPlayer_nick() %></td>
              <td><%= p.getPosition() %></td>
              <td><input type="number" min="0" name="k_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" name="d_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" name="a_<%= p.getPlayer_idx() %>"></td>
              <% if (isVal) { %>
              <td><input type="number" min="0" step="0.1" name="acs_<%= p.getPlayer_idx() %>"></td>
              <td><input type="number" min="0" step="0.1" name="adr_<%= p.getPlayer_idx() %>"></td>
              <% } else { %>
              <td><input type="number" min="0" name="cs_<%= p.getPlayer_idx() %>"></td>
              <% } %>
            </tr>
          <% } %>
        </table>
      <% } %>
      </fieldset>
    <% } %>
    </div>
    <button type="submit"><%= setNo %>세트 기록 저장</button>
  </form>
  <% } %>
</div>
</body>
</html>
