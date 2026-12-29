<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.player.*, com.project2.team.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<%
  request.setCharacterEncoding("UTF-8");

  String msg = "입력값을 확인해주세요.";
  boolean ok = false;

  String nick = request.getParameter("player_nick");
  String position = request.getParameter("position");
  String pic = request.getParameter("player_pic");

  int teamIdx = 0;
  try {
    teamIdx = Integer.parseInt(request.getParameter("team_idx"));
  } catch (NumberFormatException ignored) {}

  nick = (nick == null) ? "" : nick.trim();
  pic = (pic == null) ? "" : pic.trim();

  // 팀의 게임(2 = 발로란트)에 맞는 포지션, 사진 폴더인지 확인
  TeamDTO team = (teamIdx > 0) ? new TeamDAO().selectTeamByIdx(teamIdx) : null;
  boolean isVal = team != null && team.getGame_idx() == 2;
  List<String> posList = isVal
      ? Arrays.asList("duelist", "initiator", "controller", "sentinel")
      : Arrays.asList("top", "jgl", "mid", "adc", "sup");
  boolean posOk = position != null && posList.contains(position);
  String picFolder = isVal ? "/img/valroplayerImg/" : "/img/playerImg/";
  boolean picOk = pic.isEmpty() || pic.matches(picFolder + "[^/\\\\<>\"']+");

  if (team != null && !nick.isEmpty() && posOk && picOk) {
    PlayerDTO dto = new PlayerDTO();
    dto.setTeam_idx(teamIdx);
    dto.setPlayer_nick(nick);
    dto.setPosition(position);
    dto.setPlayer_pic(pic.isEmpty() ? null : pic);

    int result = new PlayerDAO().insertPlayer(dto);
    if (result > 0) {
      ok = true;
      msg = "선수를 추가했습니다.";
    } else if (result == -2) {
      msg = "이 팀에 이미 같은 이름의 선수가 있습니다.";
    } else {
      msg = "선수 추가에 실패했습니다. 콘솔을 확인해주세요.";
    }
  }
%>
<script>
  alert("<%= msg %>");
  <% if (ok) { %>location.href = "PlayerAdd.jsp";<% } else { %>history.back();<% } %>
</script>
