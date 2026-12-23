<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import = "java.util.*" %>
<%@ page import = "com.project2.team.TeamDTO" %>
<%@ page import = "com.project2.team.TeamDAO" %>
<%@ page import = "com.project2.ranking.RankingDTO" %>
<%@ page import = "com.project2.matchresult.MatchResultDTO" %>
<%@ page import = "com.project2.matchresult.MatchResultDAO" %>
<%@ page import = "com.project2.player.PlayerDTO" %>
<%@ page import = "com.project2.player.PlayerDAO" %>
<%@ page import = "com.project2.match.MatchDTO" %>
<%@ page import = "com.project2.match.MatchDAO" %>

<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>팀 상세</title>
  <style>
    * {
      box-sizing: border-box;
    }

    body {
      width: 1200px;
      margin: 10px auto;
      background: #0b101b;
      color: #eef2f7;
      font-family: "Pretendard", "Noto Sans KR", Arial, sans-serif;
    }

    a {
      color: inherit;
      text-decoration: none;
    }

    /* 상단 네비게이션 바 */
    .top-bar {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 14px 20px;
      margin-bottom: 18px;
      background: #121827;
      border: 1px dashed rgba(96, 165, 250, 0.55);
      border-radius: 10px;
    }

    .back-link {
      font-size: 14px;
      font-weight: 700;
      color: #eef2f7;
    }

    .top-title {
      font-size: 12px;
      letter-spacing: 0.22em;
      color: #8b9bb4;
    }

    .league-badge {
      padding: 6px 12px;
      border-radius: 6px;
      font-size: 12px;
      font-weight: 700;
      letter-spacing: 0.08em;
      color: #fda4af;
      background: rgba(244, 63, 94, 0.14);
      border: 1px solid rgba(244, 63, 94, 0.35);
    }

    /* 팀 히어로 카드 */
    .hero-card {
      position: relative;
      padding: 28px 32px;
      margin-top: 28px; /*상단헤더 간격*/
      border-radius: 16px;
      background:
        radial-gradient(circle at 85% 20%, rgba(244, 63, 94, 0.18), transparent 45%),
        linear-gradient(135deg, #1a1420 0%, #121827 65%);
      border: 1px solid rgba(244, 63, 94, 0.22);
      margin-bottom: 28px;
    }

    .hero-meta {
      display: flex;
      justify-content: space-between;
      font-size: 12px;
      letter-spacing: 0.18em;
      color: #f87171;
      margin-bottom: 18px;
    }

    .hero-main {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 24px;
    }

    .hero-left {
      display: flex;
      align-items: center;
      gap: 24px;
    }

    .team-logo-box {
      width: 96px;
      height: 96px;
      border-radius: 16px;
      background: #ffffff;
      display: flex;
      align-items: center;
      justify-content: center;
      overflow: hidden;
      flex-shrink: 0;
    }

    .team-logo-box img {
      width: 100%;
      height: 100%;
      object-fit: contain;
    }

    .team-name {
      margin: 0 0 15px;
      font-size: 42px;
      line-height: 1.05;
      font-weight: 800;
    }

    .tag-row {
      display: flex;
      gap: 8px;
    }

    .tag {
      padding: 5px 10px;
      border-radius: 6px;
      font-size: 12px;
      font-weight: 700;
      background: rgba(255, 255, 255, 0.07);
      border: 1px solid rgba(255, 255, 255, 0.12);
      color: #dbe4f0;
    }

    .tag.accent {
      color: #fda4af;
      background: rgba(244, 63, 94, 0.15);
      border-color: rgba(244, 63, 94, 0.35);
    }

    .score-box {
      text-align: right;
    }

    .score-label {
      font-size: 12px;
      letter-spacing: 0.16em;
      color: #94a3b8;
    }

    .score-value {
      font-size: 52px;
      font-weight: 800;
      line-height: 1.05;
      color: #fb7185;
    }

    /* 섹션 공통 */
    .section {
      margin-bottom: 28px;
    }

    .section-header {
      display: flex;
      justify-content: space-between;
      align-items: baseline;
      margin-bottom: 12px;
    }

    .section-title {
      margin: 0;
      font-size: 20px;
      font-weight: 700;
    }

    .section-sub {
      font-size: 12px;
      letter-spacing: 0.18em;
      color: #f87171;
    }

    .panel {
      background: #121827;
      border: 1px solid rgba(148, 163, 184, 0.16);
      border-radius: 14px;
      overflow: hidden;
    }

    /* 최근 전적 */
    .form-summary {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 16px 22px;
      border-bottom: 1px solid rgba(148, 163, 184, 0.12);
      background: rgba(255, 255, 255, 0.02);
    }

    .form-badges {
      display: flex;
      gap: 8px;
    }

    .form-badge {
      width: 28px;
      height: 28px;
      border-radius: 6px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      font-size: 12px;
      font-weight: 800;
    }

    .form-badge.w {
      background: rgba(34, 197, 94, 0.18);
      color: #4ade80;
      border: 1px solid rgba(34, 197, 94, 0.35);
    }

    .form-badge.l {
      background: rgba(244, 63, 94, 0.18);
      color: #fb7185;
      border: 1px solid rgba(244, 63, 94, 0.35);
    }

    .form-badge.d {
      background: rgba(148, 163, 184, 0.18);
      color: #cbd5e1;
      border: 1px solid rgba(148, 163, 184, 0.35);
    }

    .list-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 16px 22px;
      border-bottom: 1px solid rgba(148, 163, 184, 0.1);
    }

    .list-row:last-child {
      border-bottom: none;
    }

    .row-left {
      display: flex;
      align-items: center;
      gap: 18px;
    }

    .row-date,
    .row-num {
      font-size: 13px;
      color: #7c8ca5;
      min-width: 48px;
      font-variant-numeric: tabular-nums;
    }

    .row-main {
      font-size: 16px;
      font-weight: 600;
    }

    .row-right {
      display: flex;
      align-items: center;
      gap: 16px;
      font-variant-numeric: tabular-nums;
    }

    .score-text {
      font-size: 16px;
      font-weight: 700;
      letter-spacing: 0.18em;
      color: #cbd5e1;
    }

    .schedule-time {
      font-size: 13px;
      font-weight: 700;
      letter-spacing: 0.08em;
      color: #fb7185;
    }

    .role-pill {
      padding: 6px 12px;
      border-radius: 6px;
      font-size: 11px;
      font-weight: 700;
      letter-spacing: 0.12em;
      color: #fda4af;
      background: rgba(244, 63, 94, 0.14);
      border: 1px solid rgba(244, 63, 94, 0.28);
    }

    .roster-row:hover {
      background: rgba(255, 255, 255, 0.03);
    }

    .chevron {
      color: #94a3b8;
      font-size: 18px;
    }

    .footer-note {
      margin-top: 20px;
      padding-bottom: 24px;
      font-size: 12px;
      color: #6b7a93;
    }
    
    </style>
<%
  String team_idx_str = request.getParameter("team_idx");
  String gameIdxStr = request.getParameter("game_idx");

  int team_idx = 0;
  Integer paramGameIdx = null;

  TeamDTO tdto = null;
  RankingDTO rdto = null;

  if (team_idx_str != null && !team_idx_str.trim().isEmpty()) {
    try {
      team_idx = Integer.parseInt(team_idx_str.trim());
    } catch (NumberFormatException ignored) {}
  }

  if (gameIdxStr != null && !gameIdxStr.trim().isEmpty()) {
    try {
      paramGameIdx = Integer.parseInt(gameIdxStr.trim());
    } catch (NumberFormatException ignored) {}
  }

  if (team_idx > 0) {
    TeamDAO tdao = new TeamDAO();
    tdto = tdao.selectTeamByIdx(team_idx);

    int gameIdx = 1;
    if (paramGameIdx != null) {
      gameIdx = paramGameIdx;
    } else if (tdto != null) {
      // TeamDTO에 game_idx getter가 있다면 여기서 반영 (예: tdto.getGame_idx())
    }

    MatchResultDAO rdao = new MatchResultDAO();
    ArrayList<RankingDTO> rankList = rdao.getRankingByGame(gameIdx);
    if (rankList != null) {
      for (RankingDTO r : rankList) {
        if (r.getTeamIdx() == team_idx) {
          rdto = r;
          break;
        }
      }
    }
  }

  String teamName = (tdto != null && tdto.getTeam_name() != null)
      ? tdto.getTeam_name()
      : "팀 정보 없음";
  String teamLogo = (tdto != null && tdto.getTeam_logo() != null && !tdto.getTeam_logo().trim().isEmpty())
      ? tdto.getTeam_logo()
      : request.getContextPath() + "/images/default-team.png";
  int teamPoints = (rdto != null) ? rdto.getPoints() : 0;
  int teamRank = (rdto != null) ? rdto.getRank() : 0;
%>
</head>
<body>
<%@include file="../duoheader.jsp" %>

  <!-- 팀 히어로 카드 -->
  <section class="hero-card">
  <div class="hero-meta">
    <span>KR</span>
    <span>POWER RANK / <%= (teamRank > 0) ? teamRank : "-" %></span>
  </div>
  <div class="hero-main">
    <div class="hero-left">
      <div class="team-logo-box">
        <img src="<%= teamLogo %>" alt="<%= teamName %> 로고">
      </div>
      <div>
        <h1 class="team-name"><%= teamName %></h1>
        <div class="tag-row">
          <span class="tag">KR</span>
          <span class="tag accent">LeagueOfLegends</span>
        </div>
      </div>
    </div>
    <div class="score-box">
      <div class="score-label">SCORE</div>
      <div class="score-value"><%= teamPoints %></div>
    </div>
  </div>
</section>

<%
  ArrayList<MatchDTO> recentMatches = new ArrayList<>();
  int wCount = 0, lCount = 0, dCount = 0;

  if (team_idx > 0) {
    MatchDAO mdao = new MatchDAO(); // getRecentMatchesByTeam이 있는 DAO로 변경 가능
    ArrayList<MatchDTO> fetched = mdao.getRecentMatchesByTeam(team_idx, 5);
    if (fetched != null) {
      recentMatches = fetched;
    }
    for (MatchDTO m : recentMatches) {
      if (m.getWinnerTeamIdx() == null) {
        dCount++;
      } else if (m.getWinnerTeamIdx().intValue() == team_idx) {
        wCount++;
      } else {
        lCount++;
      }
    }
  }
  java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MM.dd");
%>

  <!-- 최근 전적 -->
  <section class="section">
    <div class="section-header">
      <h2 class="section-title">최근 전적</h2>
      <span class="section-sub">RESULTS</span>
    </div>
    <div class="panel">
      <% if (recentMatches.isEmpty()) { %>
        <div class="list-row">
          <span class="row-main">최근 경기 기록이 없습니다.</span>
        </div>
      <% } else { %>
        <div class="form-summary">
          <span>
            최근 <%= recentMatches.size() %>경기 &middot; <%= wCount %>승 <%= lCount %>패
            <% if (dCount > 0) { %> <%= dCount %>무<% } %>
          </span>
          <div class="form-badges">
            <%
              for (MatchDTO m : recentMatches) {
                String code = "D";
                String cssClass = "d";
                if (m.getWinnerTeamIdx() != null) {
                  if (m.getWinnerTeamIdx().intValue() == team_idx) {
                    code = "W";
                    cssClass = "w";
                  } else {
                    code = "L";
                    cssClass = "l";
                  }
                }
            %>
              <span class="form-badge <%= cssClass %>"><%= code %></span>
            <% } %>
          </div>
        </div>

        <%
          for (MatchDTO m : recentMatches) {
            boolean isTeam1 = (m.getTeam1Idx() == team_idx);
            String oppName = isTeam1 ? m.getTeam2Name() : m.getTeam1Name();
            if (oppName == null || oppName.trim().isEmpty()) {
              oppName = "상대 팀 미정";
            }
            int myScore = isTeam1 ? m.getTeam1Score() : m.getTeam2Score();
            int oppScore = isTeam1 ? m.getTeam2Score() : m.getTeam1Score();

            String code = "D";
            String cssClass = "d";
            if (m.getWinnerTeamIdx() != null) {
              if (m.getWinnerTeamIdx().intValue() == team_idx) {
                code = "W";
                cssClass = "w";
              } else {
                code = "L";
                cssClass = "l";
              }
            }
            String dateStr = (m.getMatchDate() != null) ? sdf.format(m.getMatchDate()) : "-";
        %>
          <div class="list-row">
            <div class="row-left">
              <span class="row-date"><%= dateStr %></span>
              <span class="row-main"><%= oppName %></span>
            </div>
            <div class="row-right">
              <span class="score-text"><%= myScore %> : <%= oppScore %></span>
              <span class="form-badge <%= cssClass %>"><%= code %></span>
            </div>
          </div>
        <% } %>
      <% } %>
    </div>
  </section>

<%
  ArrayList<MatchDTO> upcomingMatches = new ArrayList<>();
  if (team_idx > 0) {
    MatchDAO scheduleDao = new MatchDAO();
    ArrayList<MatchDTO> fetchedSchedule = scheduleDao.getUpcomingMatchesByTeam(team_idx, 2);
    if (fetchedSchedule != null) {
      upcomingMatches = fetchedSchedule;
    }
  }
  java.text.SimpleDateFormat schedDateFmt = new java.text.SimpleDateFormat("MM.dd");
  java.text.SimpleDateFormat schedTimeFmt = new java.text.SimpleDateFormat("HH:mm");
%>

  <!-- 경기 일정 -->
  <section class="section">
    <div class="section-header">
      <h2 class="section-title">경기 일정</h2>
      <span class="section-sub">SCHEDULE</span>
    </div>
    <div class="panel">
      <% if (upcomingMatches.isEmpty()) { %>
        <div class="list-row">
          <span class="row-main">예정된 경기가 없습니다.</span>
        </div>
      <% } else { %>
        <%
          for (MatchDTO m : upcomingMatches) {
            boolean isTeam1 = (m.getTeam1Idx() == team_idx);
            String oppName = isTeam1 ? m.getTeam2Name() : m.getTeam1Name();
            if (oppName == null || oppName.trim().isEmpty()) {
              oppName = "상대 팀 미정";
            }
            String dateStr = (m.getMatchDate() != null) ? schedDateFmt.format(m.getMatchDate()) : "-";
            String timeStr = (m.getMatchDate() != null) ? schedTimeFmt.format(m.getMatchDate()) + " KST" : "시간 미정";
        %>
          <div class="list-row">
            <div class="row-left">
              <span class="row-date"><%= dateStr %></span>
              <span class="row-main"><%= teamName%> vs <%= oppName %></span>
            </div>
            <span class="schedule-time"><%= timeStr %></span>
          </div>
        <% } %>
      <% } %>
    </div>
  </section>

  <!-- 선수 명단 -->
  <section class="section">
    <div class="section-header">
      <h2 class="section-title">선수 명단(player테이블에서 불러오기)</h2>
      <span class="section-sub">ROSTER / 05</span>
    </div>
    <div class="panel">
      <a href="#" class="list-row roster-row">
        <div class="row-left">
          <span class="row-num">01</span>
          <span class="row-main">BuZz</span>
        </div>
        <div class="row-right">
          <span class="role-pill">DUELIST</span>
          <span class="chevron">&rsaquo;</span>
        </div>
      </a>
      <a href="#" class="list-row roster-row">
        <div class="row-left">
          <span class="row-num">02</span>
          <span class="row-main">iZu</span>
        </div>
        <div class="row-right">
          <span class="role-pill">INITIATOR</span>
          <span class="chevron">&rsaquo;</span>
        </div>
      </a>
      <a href="#" class="list-row roster-row">
        <div class="row-left">
          <span class="row-num">03</span>
          <span class="row-main">stax</span>
        </div>
        <div class="row-right">
          <span class="role-pill">INITIATOR</span>
          <span class="chevron">&rsaquo;</span>
        </div>
      </a>
      <a href="#" class="list-row roster-row">
        <div class="row-left">
          <span class="row-num">04</span>
          <span class="row-main">Meteor</span>
        </div>
        <div class="row-right">
          <span class="role-pill">SENTINEL</span>
          <span class="chevron">&rsaquo;</span>
        </div>
      </a>
      <a href="#" class="list-row roster-row">
        <div class="row-left">
          <span class="row-num">05</span>
          <span class="row-main">Sylvan</span>
        </div>
        <div class="row-right">
          <span class="role-pill">CONTROLLER</span>
          <span class="chevron">&rsaquo;</span>
        </div>
      </a>
    </div>
  </section>

  <footer class="footer-note">
    2025 시즌 참고 &middot; 전적과 일정은 화면 설명을 위한 예시입니다.
  </footer>
</body>
</html>