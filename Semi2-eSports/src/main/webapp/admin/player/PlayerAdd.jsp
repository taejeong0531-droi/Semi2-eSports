<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.io.File, com.project2.team.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<%
  ArrayList<TeamDTO> teamList = new TeamDAO().TeamNameList();

  // img/playerImg 폴더에 있는 사진 파일 이름 목록
  List<String> picList = new ArrayList<String>();
  String picDir = application.getRealPath("/img/playerImg");
  File[] picFiles = (picDir != null) ? new File(picDir).listFiles() : null;
  if (picFiles != null) {
    for (File f : picFiles) {
      if (f.isFile()) picList.add(f.getName());
    }
    Collections.sort(picList);
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 추가</title>
  <link rel="stylesheet" type="text/css" href="../../css/admin.css">
  <link rel="stylesheet" type="text/css" href="../../css/adminForm.css">
</head>
<body>
<%@include file="../adminheader.jsp" %>

<div class="admin-form-wrap">
  <div class="sub-nav">
    <a href="../player/PlayerAdd.jsp" class="is-active">선수 추가</a>
    <a href="../ranking/RankingAdd.jsp">경기 결과 등록</a>
    <a href="../player/PlayerStatAdd.jsp">선수 기록 입력</a>
  </div>

  <form name="playerAdd" action="PlayerAdd_ok.jsp" method="post">
    <fieldset>
      <legend>선수 추가</legend>

      <div class="form-row">
        <label for="teamSelect">소속팀</label>
        <select name="team_idx" id="teamSelect" required>
          <option value="">-- 팀 선택 --</option>
          <% if (teamList != null) {
               for (TeamDTO t : teamList) { %>
          <option value="<%= t.getTeam_idx() %>"><%= t.getTeam_name() %></option>
          <%   }
             } %>
        </select>
      </div>

      <div class="form-row">
        <label for="playerNick">선수 이름</label>
        <input type="text" name="player_nick" id="playerNick" maxlength="50" required>
      </div>

      <div class="form-row">
        <label for="position">포지션</label>
        <select name="position" id="position" required>
          <option value="">-- 포지션 선택 --</option>
          <option value="top">탑</option>
          <option value="jgl">정글</option>
          <option value="mid">미드</option>
          <option value="adc">원딜</option>
          <option value="sup">서폿</option>
        </select>
      </div>

      <div class="form-row">
        <label for="playerPic">선수 사진</label>
        <select name="player_pic" id="playerPic">
          <option value="">-- 사진 없음 --</option>
          <% for (String pic : picList) { %>
          <option value="/img/playerImg/<%= pic %>"><%= pic %></option>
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

      <input type="submit" value="선수 추가">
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
