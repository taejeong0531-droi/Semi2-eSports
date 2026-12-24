<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>선수추가</title>
</head>
<body>
<h2>선수추가</h2>
<form name="playerAdd" action="PlayerAdd_ok.jsp" method="post">
  <label>소속팀</label>
  <select name="team_idx" id="teamSelect" onchange="syncTeamLogo()" required>
    <option value="" data-logo="">--팀선택!--</option>
    <option value="1" data-logo="../img/images/teams/T1.png">T1</option>
    <option value="2" data-logo="../img/images/teams/Geng.png">GenG</option>
    <option value="3" data-logo="../img/images/teams/Hanwa.png">HLE</option>
    <option value="4" data-logo="../img/images/teams/Bnk.png">BNK</option>
    <option value="5" data-logo="../img/images/teams/DnSoop.png">DNSoopers</option>
    <option value="6" data-logo="../img/images/teams/DplusKia.png">DplusKia</option>
    <option value="7" data-logo="../img/images/teams/Brion.png">HanjinBrion</option>
    <option value="8" data-logo="../img/images/teams/Kiwoom.png">KiwoomDRX</option>
    <option value="9" data-logo="../img/images/teams/Kt.png">KtRolster</option>
    <option value="12" data-logo="../img/images/teams/NongShim.png">NongShimRedForce</option>
  </select>
  <br>

  <label>선수이름</label>
  <input type="text" name="player_nick" required>
  <br>

  <label>포지션</label>
  <select name="position" required>
    <option value="">--포지션선택!--</option>
    <option value="mid">미드</option>
    <option value="jungle">정글</option>
    <option value="top">탑</option>
    <option value="adc">원딜</option>
    <option value="sup">서폿</option>
  </select>
  <br>

  <label>선수설명</label>
  <input type="text" name="title" placeholder="한줄 소개 또는 타이틀">
  <br>

  <label>팀로고</label>
  <input type="hidden" name="player_logo" id="playerLogo">
  <img id="teamLogoPreview" src="" alt="팀로고 미리보기" style="height:40px; object-fit:contain; display:none; vertical-align:middle;">
  <span id="teamLogoText">팀을 선택하면 자동 적용됩니다.</span>
  <br>

  <label>선수사진</label>
  <input type="text" name="player_pic" placeholder="..img/playerImg/faker.png">
  <br>

  <input type="submit" value="확인">
</form>

<script>
function syncTeamLogo() {
  const select = document.getElementById("teamSelect");
  const selected = select.options[select.selectedIndex];
  const logoUrl = selected ? (selected.dataset.logo || "") : "";

  document.getElementById("playerLogo").value = logoUrl;

  const img = document.getElementById("teamLogoPreview");
  const txt = document.getElementById("teamLogoText");

  if (logoUrl) {
    img.src = logoUrl;
    img.style.display = "inline-block";
    txt.textContent = logoUrl;
  } else {
    img.removeAttribute("src");
    img.style.display = "none";
    txt.textContent = "팀을 선택하면 자동 적용됩니다.";
  }
}
</script>
</body>
</html>