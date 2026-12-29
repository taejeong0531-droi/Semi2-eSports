<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.io.File, com.project2.team.*, com.project2.player.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<%
  int playerIdx = 0;
  try {
    playerIdx = Integer.parseInt(request.getParameter("player_idx"));
  } catch (NumberFormatException ignored) {}

  PlayerDTO p = new PlayerDAO().getPlayerByIdx(playerIdx);
  if (p == null) {
%>
<script>
  alert("선수 정보가 없습니다.");
  location.href = "PlayerAdd.jsp";
</script>
<%
    return;
  }

  boolean isVal = p.getGame_idx() == 2;
  String gameName = isVal ? "발로란트" : "리그 오브 레전드";
  ArrayList<TeamDTO> teamList = new TeamDAO().TeamNameList();

  // 선수의 게임에 맞는 사진 폴더의 파일 목록
  String picFolder = isVal ? "/img/valroplayerImg/" : "/img/playerImg/";
  TreeSet<String> picList = new TreeSet<String>();
  String picDir = application.getRealPath(picFolder);
  File[] picFiles = (picDir != null) ? new File(picDir).listFiles() : null;
  if (picFiles != null) {
    for (File f : picFiles) {
      if (f.isFile()) picList.add(picFolder + f.getName());
    }
  }
  if (p.getPlayer_pic() != null) picList.add(p.getPlayer_pic());   // 지금 쓰는 사진은 항상 표시

  String nick = p.getPlayer_nick().replace("&", "&amp;").replace("<", "&lt;").replace("\"", "&quot;");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 수정</title>
  <link rel="stylesheet" type="text/css" href="../../css/admin.css">
  <link rel="stylesheet" type="text/css" href="../../css/adminForm.css?v=2">
</head>
<body>
<%@include file="../adminheader.jsp" %>

<div class="admin-form-wrap">
  <div class="sub-nav">
    <a href="../player/PlayerAdd.jsp" class="is-active">선수 추가</a>
    <a href="../ranking/RankingAdd.jsp">경기 결과 등록</a>
    <a href="../player/PlayerStatAdd.jsp">선수 기록 입력</a>
  </div>

  <form action="PlayerUpdate_ok.jsp" method="post">
    <input type="hidden" name="player_idx" value="<%= p.getPlayer_idx() %>">
    <fieldset>
      <legend>선수 수정 - [<%= gameName %>] <%= nick %></legend>

      <div class="form-row">
        <label for="teamSelect">소속팀</label>
        <select name="team_idx" id="teamSelect" required>
          <% if (teamList != null) {
               for (TeamDTO t : teamList) {
                 if (t.getGame_idx() != p.getGame_idx()) continue; %>
          <option value="<%= t.getTeam_idx() %>" <%= t.getTeam_idx() == p.getTeam_idx() ? "selected" : "" %>>[<%= gameName %>] <%= t.getTeam_name() %></option>
          <%   }
             } %>
          <option value="0" <%= p.getTeam_idx() == 0 ? "selected" : "" %>>무소속 (은퇴, 방출)</option>
        </select>
      </div>

      <div class="form-row">
        <label for="playerNick">선수 이름</label>
        <input type="text" name="player_nick" id="playerNick" maxlength="50" value="<%= nick %>" required>
      </div>

      <div class="form-row">
        <label for="position">포지션</label>
        <select name="position" id="position" required>
          <option value="">-- 포지션 선택 --</option>
          <% for (Map.Entry<String, String> e : PlayerDAO.getPositions(p.getGame_idx()).entrySet()) { %>
          <option value="<%= e.getKey() %>" <%= e.getKey().equals(p.getPosition()) ? "selected" : "" %>><%= e.getValue() %></option>
          <% } %>
        </select>
      </div>

      <div class="form-row">
        <label for="playerPic">선수 사진</label>
        <select name="player_pic" id="playerPic">
          <option value="">-- 사진 없음 --</option>
          <% for (String pic : picList) { %>
          <option value="<%= pic %>" <%= pic.equals(p.getPlayer_pic()) ? "selected" : "" %>><%= pic.substring(pic.lastIndexOf('/') + 1) %></option>
          <% } %>
        </select>
      </div>

      <div class="form-row">
        <span>미리보기</span>
        <div class="pic-preview">
          <img id="picPreview" alt="선수 사진 미리보기" style="display:none;">
          <span id="picText" class="form-hint">사진을 선택하면 여기에 표시됩니다.</span>
        </div>
      </div>

      <p class="form-hint">소속팀을 바꿔도 지난 경기 기록은 그 경기 당시의 팀으로 남습니다.</p>

      <div class="row-btns" style="justify-content: flex-start;">
        <button type="submit">수정 저장</button>
        <a href="PlayerAdd.jsp">취소</a>
      </div>
    </fieldset>
  </form>
</div>

<script>
const playerPic = document.getElementById("playerPic");

function showPic() {
  const img = document.getElementById("picPreview");
  const txt = document.getElementById("picText");

  if (playerPic.value) {
    img.src = "<%= request.getContextPath() %>" + playerPic.value;
    img.style.display = "block";
    txt.style.display = "none";
  } else {
    img.removeAttribute("src");
    img.style.display = "none";
    txt.style.display = "inline";
  }
}

playerPic.addEventListener("change", showPic);
showPic();
</script>
</body>
</html>
