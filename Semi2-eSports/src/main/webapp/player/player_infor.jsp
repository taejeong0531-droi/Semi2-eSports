<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.project2.player.*, com.project2.team.*" %>
<%
  int playerIdx = 0;
  try {
    playerIdx = Integer.parseInt(request.getParameter("player_idx"));
  } catch (NumberFormatException ignored) {}

  PlayerDAO pdao = new PlayerDAO();
  PlayerDTO p = pdao.getPlayerByIdx(playerIdx);
  TeamDTO t = (p != null) ? new TeamDAO().selectTeamByIdx(p.getTeam_idx()) : null;

  boolean isVal = p != null && p.getGame_idx() == 2;

  // 롤 {세트 수, KDA, 분당 CS, 킬 관여율} / 발로란트 {세트 수, KDA, ACS, ADR}
  double[] stat = null;
  if (p != null) stat = isVal ? pdao.getValPlayerStat(playerIdx) : pdao.getPlayerStat(playerIdx);
  boolean hasStat = stat != null && stat[0] > 0;

  String pos = (p != null && p.getPosition() != null) ? p.getPosition().toUpperCase() : "-";
  String posName = pos, posDesc = "";
  if (pos.equals("TOP")) { posName = "탑"; posDesc = "위쪽 라인을 담당하며, 사이드 운영과 한타에서의 진입 및 적 핵심 딜러 견제를 맡아요."; }
  else if (pos.equals("JGL")) { posName = "정글"; posDesc = "정글을 돌며 성장하고, 갱킹과 오브젝트 확보를 통해 팀의 흐름을 이끌어요."; }
  else if (pos.equals("MID")) { posName = "미드"; posDesc = "중앙 라인을 담당하며, 강력한 화력과 로밍으로 다른 라인까지 영향력을 넓혀요."; }
  else if (pos.equals("ADC") || pos.equals("BOT")) { posName = "원딜"; posDesc = "바텀 라인을 담당하며, 꾸준한 원거리 공격으로 한타에서 핵심 화력을 담당해요."; }
  else if (pos.equals("SUP")) { posName = "서포터"; posDesc = "원딜을 지원하고 시야를 확보하며, 아군 보호와 한타 상황 조율을 담당해요."; }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>선수 상세</title>
  <style>
    * { box-sizing: border-box; }
    body { width: 1200px; margin: 10px auto; background: #0b101b; color: #eef2f7; font-family: "Pretendard", "Noto Sans KR", Arial, sans-serif; }
    a { color: inherit; text-decoration: none; }
    .top { display: flex; justify-content: space-between; align-items: center; margin: 20px 0; font-weight: 700; }
    .top .mid { font-size: 12px; letter-spacing: .2em; color: #8b9bb4; }
    .pill { padding: 5px 10px; border-radius: 5px; font-size: 12px; font-weight: 700; color: #c4b5fd; background: rgba(167,139,250,.18); }
    .hero { padding: 28px; border-radius: 14px; border: 1px solid rgba(167,139,250,.25); background: repeating-linear-gradient(120deg, transparent 0 28px, rgba(167,139,250,.07) 28px 29px), #221d33; display: flex; justify-content: space-between; align-items: center; }
    .hero small { color: #a78bfa; letter-spacing: .2em; }
    .hero h1 { margin: 10px 0 16px; font-size: 52px; }
    .hero img { width: 160px; height: 160px; object-fit: cover; border-radius: 12px; }
    h2 { display: flex; justify-content: space-between; align-items: baseline; margin: 28px 0 12px; font-size: 20px; }
    h2 span { font-size: 12px; letter-spacing: .18em; color: #a78bfa; }
    .stats { display: flex; gap: 10px; }
    .box { flex: 1; padding: 16px; border-radius: 10px; background: #121827; border: 1px solid rgba(148,163,184,.18); }
    .box small { color: #8b9bb4; }
    .box b { display: block; margin-top: 8px; font-size: 30px; }
    .info { background: #121827; border: 1px solid rgba(148,163,184,.18); border-radius: 10px; }
    .row { display: flex; justify-content: space-between; align-items: center; padding: 14px 18px; border-bottom: 1px solid rgba(148,163,184,.12); }
    .row:last-child { border-bottom: 0; }
    .row span { color: #8b9bb4; }
    .row img { width: 28px; height: 28px; object-fit: contain; background: #fff; border-radius: 6px; vertical-align: middle; margin-right: 6px; }
    .tip { margin: 10px 0 24px; padding: 14px 18px; border-radius: 10px; background: #221d33; font-size: 14px; }
  </style>
</head>
<body>
<%@include file="../duoheader.jsp" %>

<% if (p == null) { %>
  <p>선수 정보가 없습니다.</p>
<% } else { %>
  <div class="top">
    <% if (t != null) { %>
    <a href="../team/team_detail.jsp?team_idx=<%= p.getTeam_idx() %>">&larr; 팀 상세</a>
    <% } else { %>
    <a href="../ranking/ranking.jsp">&larr; 랭킹</a>
    <% } %>
    <span class="mid">PLAYER PROFILE</span>
    <span class="pill"><%= isVal ? "VALORANT" : "LCK" %></span>
  </div>

  <div class="hero">
    <div>
      <small>NEXUS / PLAYER <%= String.format("%02d", p.getPlayer_idx()) %></small>
      <h1><%= p.getPlayer_nick() %></h1>
      <span class="pill"><%= pos %></span> <span class="pill">KOR</span>
    </div>
    <% if (p.getPlayer_pic() != null) { %>
      <img src="<%= request.getContextPath() + p.getPlayer_pic() %>" alt="<%= p.getPlayer_nick() %>">
    <% } %>
  </div>

  <h2>선수 지표 <span>PLAYER STATS</span></h2>
  <div class="stats">
    <div class="box"><small>KDA</small><b><%= hasStat ? String.format("%.1f", stat[1]) : "-" %></b></div>
    <% if (isVal) { %>
    <div class="box"><small>ACS (평균 전투 점수)</small><b><%= hasStat && stat[2] >= 0 ? String.format("%.1f", stat[2]) : "-" %></b></div>
    <div class="box"><small>ADR (라운드당 피해량)</small><b><%= hasStat && stat[3] >= 0 ? String.format("%.1f", stat[3]) : "-" %></b></div>
    <% } else { %>
    <div class="box"><small>분당 CS</small><b><%= hasStat && stat[2] >= 0 ? String.format("%.1f", stat[2]) : "-" %></b></div>
    <div class="box"><small>킬 관여율</small><b><%= hasStat ? Math.round(stat[3]) + "%" : "-" %></b></div>
    <% } %>
  </div>

  <h2>선수 정보 <span>PLAYER INFO</span></h2>
  <div class="info">
    <% if (t == null) { %>
    <div class="row"><span>소속 팀</span><b>무소속</b></div>
    <% } else { %>
    <a class="row" href="../team/team_detail.jsp?team_idx=<%= p.getTeam_idx() %>">
      <span>소속 팀</span>
      <b>
        <% if (t.getTeam_logo() != null) { %><img src="<%= t.getTeam_logo() %>" alt=""><% } %>
        <%= t.getTeam_name() %> &rsaquo;
      </b>
    </a>
    <% } %>
    <div class="row"><span>포지션</span><b><%= posName %></b></div>
    <div class="row"><span>지역</span><b>대한민국</b></div>
  </div>

  <% if (!posDesc.isEmpty()) { %>
    <div class="tip"><b>포지션 한눈에 보기</b><br><%= posDesc %></div>
  <% } %>
<% } %>

<jsp:include page="/duofooter.jsp" />
</body>
</html>
