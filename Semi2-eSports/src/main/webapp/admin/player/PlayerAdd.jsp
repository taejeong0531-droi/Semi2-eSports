<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.io.File, com.project2.team.*, com.project2.player.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<%
  ArrayList<TeamDTO> teamList = new TeamDAO().TeamNameList();

  // 게임별 선수 사진 폴더 (1 = 롤, 2 = 발로란트)와 그 안의 파일 경로 목록
  String[] picFolders = { "/img/playerImg/", "/img/valroplayerImg/" };
  List<List<String>> picLists = new ArrayList<List<String>>();
  for (String folder : picFolders) {
    List<String> picList = new ArrayList<String>();
    String picDir = application.getRealPath(folder);
    File[] picFiles = (picDir != null) ? new File(picDir).listFiles() : null;
    if (picFiles != null) {
      for (File f : picFiles) {
        if (f.isFile()) picList.add(folder + f.getName());
      }
      Collections.sort(picList);
    }
    picLists.add(picList);
  }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 추가</title>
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

  <form name="playerAdd" action="PlayerAdd_ok.jsp" method="post">
    <fieldset>
      <legend>선수 추가</legend>

      <div class="form-row">
        <label for="teamSelect">소속팀</label>
        <select name="team_idx" id="teamSelect" required>
          <option value="">-- 팀 선택 --</option>
          <% if (teamList != null) {
               // 롤, 발로란트에 같은 이름의 팀이 있어서 게임별로 묶어서 표시
               int[] gameIdx = { 1, 2 };
               String[] gameName = { "리그 오브 레전드", "발로란트" };
               for (int i = 0; i < gameIdx.length; i++) { %>
          <optgroup label="<%= gameName[i] %>">
            <% for (TeamDTO t : teamList) {
                 if (t.getGame_idx() != gameIdx[i]) continue; %>
            <option value="<%= t.getTeam_idx() %>" data-game="<%= gameIdx[i] %>">[<%= gameName[i] %>] <%= t.getTeam_name() %></option>
            <% } %>
          </optgroup>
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
          <option value="top" data-game="1">탑</option>
          <option value="jgl" data-game="1">정글</option>
          <option value="mid" data-game="1">미드</option>
          <option value="adc" data-game="1">원딜</option>
          <option value="sup" data-game="1">서폿</option>
          <option value="duelist" data-game="2">타격대</option>
          <option value="initiator" data-game="2">척후대</option>
          <option value="controller" data-game="2">전략가</option>
          <option value="sentinel" data-game="2">감시자</option>
        </select>
      </div>

      <div class="form-row">
        <label for="playerPic">선수 사진</label>
        <select name="player_pic" id="playerPic">
          <option value="">-- 사진 없음 --</option>
          <% for (int i = 0; i < picLists.size(); i++) {
               for (String pic : picLists.get(i)) { %>
          <option value="<%= pic %>" data-game="<%= i + 1 %>"><%= pic.substring(pic.lastIndexOf('/') + 1) %></option>
          <%   }
             } %>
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

  <% ArrayList<PlayerDTO> playerList = new PlayerDAO().getAllPlayers(); %>
  <fieldset>
    <legend>선수 목록</legend>
    <div class="select-bar list-filter">
      <select id="listTeam">
        <option value="">전체 팀</option>
        <% if (teamList != null) {
             for (TeamDTO t : teamList) { %>
        <option value="<%= t.getTeam_idx() %>">[<%= t.getGame_idx() == 2 ? "발로란트" : "리그 오브 레전드" %>] <%= t.getTeam_name() %></option>
        <%   }
           } %>
        <option value="0">무소속</option>
      </select>
      <input type="text" id="listNick" placeholder="선수 이름 검색">
      <span id="listCount" class="form-hint"></span>
    </div>

    <table class="stat-table" id="playerList">
      <thead>
        <tr><th>번호</th><th>게임</th><th>소속팀</th><th>선수</th><th>포지션</th><th>경기 기록</th><th>관리</th></tr>
      </thead>
      <tbody>
      <% for (PlayerDTO p : playerList) {
           String nick = p.getPlayer_nick().replace("&", "&amp;").replace("<", "&lt;").replace("\"", "&quot;");
           String posName = PlayerDAO.getPositions(p.getGame_idx()).get(p.getPosition()); %>
        <tr data-team="<%= p.getTeam_idx() %>" data-nick="<%= nick %>">
          <td><%= p.getPlayer_idx() %></td>
          <td><%= p.getGame_idx() == 2 ? "발로란트" : "리그 오브 레전드" %></td>
          <td><%= p.getTeam_name() != null ? p.getTeam_name() : "무소속" %></td>
          <td><%= nick %></td>
          <td><%= posName != null ? posName : "-" %></td>
          <td><%= p.getStat_count() > 0 ? p.getStat_count() + "세트" : "없음" %></td>
          <td>
            <div class="row-btns">
              <a href="PlayerUpdate.jsp?player_idx=<%= p.getPlayer_idx() %>">수정</a>
              <% if (p.getStat_count() > 0) { %>
              <button type="button" disabled title="경기 기록이 있어 삭제할 수 없습니다. 이적이나 은퇴는 수정에서 소속팀을 바꿔주세요.">삭제</button>
              <% } else { %>
              <form action="PlayerDel_ok.jsp" method="post" class="del-form">
                <input type="hidden" name="player_idx" value="<%= p.getPlayer_idx() %>">
                <button type="submit">삭제</button>
              </form>
              <% } %>
            </div>
          </td>
        </tr>
      <% } %>
      </tbody>
    </table>
    <p class="form-hint">경기 기록이 있는 선수는 삭제할 수 없습니다. 이적이나 은퇴는 수정에서 소속팀을 바꿔주세요.</p>
  </fieldset>
</div>

<script>
const teamSelect = document.getElementById("teamSelect");
const position = document.getElementById("position");
const playerPic = document.getElementById("playerPic");
// 맨 위 안내 항목을 뺀 전체 포지션, 전체 사진
const positionOptions = Array.from(position.options).slice(1);
const picOptions = Array.from(playerPic.options).slice(1);

// 선택한 게임의 항목만 남김. 고른 값이 그 게임에 없으면 선택 해제
function filterOptions(select, options, game) {
  const before = select.value;
  select.length = 1;
  options.forEach(function (o) {
    if (o.dataset.game === game) select.add(o);
  });
  select.value = before;
  if (select.selectedIndex < 0) select.value = "";
}

// 선택한 팀의 게임(1 = 롤, 2 = 발로란트)에 맞는 포지션과 사진만 표시
function changeGame() {
  const game = teamSelect.selectedOptions[0].dataset.game || "1";
  filterOptions(position, positionOptions, game);
  filterOptions(playerPic, picOptions, game);
  showPic();
}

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
teamSelect.addEventListener("change", changeGame);
changeGame();

// 선수 목록 : 팀, 이름으로 골라 보기
const listTeam = document.getElementById("listTeam");
const listNick = document.getElementById("listNick");

function filterList() {
  const word = listNick.value.trim().toLowerCase();
  let count = 0;
  document.querySelectorAll("#playerList tbody tr").forEach(function (tr) {
    const show = (!listTeam.value || tr.dataset.team === listTeam.value)
        && tr.dataset.nick.toLowerCase().includes(word);
    tr.style.display = show ? "" : "none";
    if (show) count++;
  });
  document.getElementById("listCount").textContent = count + "명";
}

listTeam.addEventListener("change", filterList);
listNick.addEventListener("input", filterList);
filterList();

document.querySelectorAll(".del-form").forEach(function (f) {
  f.addEventListener("submit", function (e) {
    const nick = f.closest("tr").dataset.nick;
    if (!confirm(nick + " 선수를 삭제할까요? 되돌릴 수 없습니다.")) e.preventDefault();
  });
});
</script>
</body>
</html>
