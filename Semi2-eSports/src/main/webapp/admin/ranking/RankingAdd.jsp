<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>경기 결과 등록</title>
</head>
<body>
  <h2>경기 결과 등록</h2>

  <form action="RankingAdd_ok.jsp" method="post">
    <div>
      <label>경기 선택</label>
      <select name="match_idx" required>
        <option value="">-- 경기 선택 --</option>
        <!-- DAO로 MATCH_SCHEDULE 목록 불러와서 option 반복 -->
        <option value="1">1경기: T1 vs GEN</option>
      </select>
    </div>

    <div>
      <label>1팀 점수</label>
      <input type="number" name="team1_score" min="0" value="0" required>
    </div>

    <div>
      <label>2팀 점수</label>
      <input type="number" name="team2_score" min="0" value="0" required>
    </div>

    <div>
      <label>승리 팀</label>
      <select name="winner_team_idx" required>
        <option value="">-- 승리 팀 선택 --</option>
        <!-- 선택한 경기의 team1_idx, team2_idx 넣기 -->
        <option value="1">T1</option>
        <option value="2">GEN</option>
      </select>
    </div>

    <button type="submit">저장</button>
  </form>
</body>
</html>