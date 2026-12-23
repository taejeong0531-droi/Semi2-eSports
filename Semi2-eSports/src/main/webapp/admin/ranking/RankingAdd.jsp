<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.match.MatchDTO" %>
<jsp:useBean id="mdao" class="com.project2.match.MatchDAO" />
<%
	ArrayList<MatchDTO> matchList = mdao.MatchAllList();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>경기 결과 등록</title>
  <style>
    .form-row { margin-bottom: 12px; }
    .form-row label { display: block; margin-bottom: 4px; font-weight: bold; }
  </style>
</head>
<body>
  <h2>경기 결과 등록</h2>

  <form action="RankingAdd_ok.jsp" method="post">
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
          <option value="<%= m.getMatchIdx() %>"
                  data-t1="<%= m.getTeam1Idx() %>"
                  data-t2="<%= m.getTeam2Idx() %>"
                  data-t1-name="<%= t1Name %>"
                  data-t2-name="<%= t2Name %>">
            <%= m.getMatchIdx() %>경기: <%= t1Name %> vs <%= t2Name %>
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

    <div class="form-row">
      <label for="team1Score">1팀 점수</label>
      <input id="team1Score" type="number" name="team1_score" min="0" value="0" required>
    </div>

    <div class="form-row">
      <label for="team2Score">2팀 점수</label>
      <input id="team2Score" type="number" name="team2_score" min="0" value="0" required>
    </div>

    <div class="form-row">
      <label for="winnerSelect">승리 팀</label>
      <select id="winnerSelect" name="winner_team_idx" required>
        <option value="">-- 경기를 먼저 선택하세요 --</option>
      </select>
    </div>

    <div class="form-row">
      <label for="setWinners">세트별 승자 (선택)</label>
      <input id="setWinners" type="text" name="set_winners" placeholder="예: 1,2,1,2,1 (팀 idx 콤마 구분)">
    </div>

    <button type="submit">결과 등록</button>
  </form>

  <script>
    const matchSelect = document.getElementById("matchSelect");
    const winnerSelect = document.getElementById("winnerSelect");

    matchSelect.addEventListener("change", function () {
      const opt = this.options[this.selectedIndex];
      winnerSelect.innerHTML = '<option value="">-- 승리 팀 선택 --</option>';

      if (!opt || !opt.value) return;

      const t1 = opt.dataset.t1;
      const t2 = opt.dataset.t2;
      const t1Name = opt.dataset.t1Name;
      const t2Name = opt.dataset.t2Name;

      winnerSelect.insertAdjacentHTML("beforeend", `<option value="\${t1}">\${t1Name}</option>`);
      winnerSelect.insertAdjacentHTML("beforeend", `<option value="\${t2}">\${t2Name}</option>`);
      winnerSelect.insertAdjacentHTML("beforeend", `<option value="DRAW">무승부</option>`);
    });
  </script>
</body>
</html>