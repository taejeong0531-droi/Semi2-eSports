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
  nick = (nick == null) ? "" : nick.trim();
  pic = (pic == null) ? "" : pic.trim();

  int playerIdx = 0, teamIdx = -1;   // teamIdx 0 = 무소속
  try {
    playerIdx = Integer.parseInt(request.getParameter("player_idx"));
    teamIdx = Integer.parseInt(request.getParameter("team_idx"));
  } catch (NumberFormatException ignored) {}

  PlayerDAO pdao = new PlayerDAO();
  PlayerDTO p = pdao.getPlayerByIdx(playerIdx);

  if (p != null && teamIdx >= 0) {
    // 같은 게임의 팀, 포지션, 사진만 허용
    TeamDTO team = (teamIdx > 0) ? new TeamDAO().selectTeamByIdx(teamIdx) : null;
    boolean teamOk = teamIdx == 0 || (team != null && team.getGame_idx() == p.getGame_idx());
    boolean posOk = position != null && PlayerDAO.getPositions(p.getGame_idx()).containsKey(position);
    String picFolder = p.getGame_idx() == 2 ? "/img/valroplayerImg/" : "/img/playerImg/";
    boolean picOk = pic.isEmpty() || pic.equals(p.getPlayer_pic())
        || pic.matches(picFolder + "[^/\\\\<>\"']+");

    if (teamOk && posOk && picOk && !nick.isEmpty()) {
      p.setTeam_idx(teamIdx);
      p.setPlayer_nick(nick);
      p.setPosition(position);
      p.setPlayer_pic(pic.isEmpty() ? null : pic);

      int result = pdao.updatePlayer(p);
      if (result > 0) {
        ok = true;
        msg = "선수 정보를 수정했습니다.";
      } else if (result == -2) {
        msg = "이 팀에 이미 같은 이름의 선수가 있습니다.";
      } else {
        msg = "수정에 실패했습니다. 콘솔을 확인해주세요.";
      }
    }
  }
%>
<script>
  alert("<%= msg %>");
  <% if (ok) { %>location.href = "PlayerAdd.jsp";<% } else { %>history.back();<% } %>
</script>
