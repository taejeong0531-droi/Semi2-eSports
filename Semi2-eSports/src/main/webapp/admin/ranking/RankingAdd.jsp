<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.match.MatchDTO" %>
<%@ include file="../board/adminAuth.jsp" %>
<jsp:useBean id="mdao" class="com.project2.match.MatchDAO" />
<%
    ArrayList<MatchDTO> matchList = mdao.MatchAllList();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>경기 결과 등록</title>
  <link rel="stylesheet" type="text/css" href="../../css/admin.css">
  <link rel="stylesheet" type="text/css" href="../../css/adminForm.css?v=2">
</head>
<body>
<%@include file="../adminheader.jsp" %>

<div class="admin-form-wrap">
  <div class="sub-nav">
    <a href="../player/PlayerAdd.jsp">선수 추가</a>
    <a href="../ranking/RankingAdd.jsp" class="is-active">경기 결과 등록</a>
    <a href="../player/PlayerStatAdd.jsp">선수 기록 입력</a>
  </div>

  <form action="RankingAdd_ok.jsp" method="post">
    <fieldset>
      <legend>경기 결과 등록</legend>
    <div class="form-row">
      <label for="matchSelect">경기 선택</label>
      <select id="matchSelect" name="match_idx" required>
        <option value="">-- 경기 선택 --</option>
        <%
          if (matchList != null && !matchList.isEmpty()) {
            for (MatchDTO m : matchList) {
              String t1Name = (m.getTeam1Name() != null) ? m.getTeam1Name() : ("팀#" + m.getTeam1Idx());
              String t2Name = (m.getTeam2Name() != null) ? m.getTeam2Name() : ("팀#" + m.getTeam2Idx());
        %>
          <option value="<%= m.getMatchIdx() %>">
            <%= (m.getGameName() != null) ? "[" + m.getGameName() + "] " : "" %><%= m.getMatchIdx() %>경기: <%= t1Name %> vs <%= t2Name %>
            <%= (m.getRoundName() != null) ? " (" + m.getRoundName() + ")" : "" %>
          </option>
        <%
            }
          } else {
        %>
          <option value="" disabled>등록된 경기 일정이 없습니다</option>
        <%
          }
        %>
      </select>
    </div>

    <% for (int i = 1; i <= 5; i++) { %>
      <div class="form-row">
        <label for="set<%= i %>"><%= i %>세트 승자</label>
        <select name="set_winner" id="set<%= i %>">
          <option value="">-- 안 함 --</option>
          <option value="1">1팀(왼쪽)</option>
          <option value="2">2팀(오른쪽)</option>
        </select>
      </div>
    <% } %>
      <p class="form-hint">승리 팀은 세트 결과로 자동 계산됩니다.</p>
    </fieldset>

    <button type="submit">결과 등록 후 선수 기록 입력</button>
  </form>
</div>

</body>
</html>