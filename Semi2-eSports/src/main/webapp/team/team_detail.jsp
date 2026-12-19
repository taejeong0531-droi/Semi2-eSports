<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="com.project2.team.*" %>
<%@ page import="com.project2.matchresult.*" %>
<!DOCTYPE html>
<%
    int teamIdx = 1;
    try {
        String p = request.getParameter("team_idx");
        if (p != null && !p.isEmpty()) teamIdx = Integer.parseInt(p);
    } catch (NumberFormatException ignored) {}

    String gameIdxParam = request.getParameter("gameIdx");
    int gameIdx = (gameIdxParam != null && !gameIdxParam.isEmpty())
            ? Integer.parseInt(gameIdxParam) : 1;

    // 랭킹에서 넘어온 순위/점수(없으면 기본값 또는 DB 조회로 대체)
    String rankParam = request.getParameter("rank");
    String scoreParam = request.getParameter("score");

    List<TeamDTO> teamList = new ArrayList<>();
    MatchResultDAO dao = new MatchResultDAO();
    Map<Integer, int[]> statsMap = dao.getStatsByGame(gameIdx, teamList);

    TeamDTO currentTeam = null;
    int computedRank = 0;
    for (int i = 0; i < teamList.size(); i++) {
        if (teamList.get(i).getTeam_idx() == teamIdx) {
            currentTeam = teamList.get(i);
            computedRank = i + 1;
            break;
        }
    }

    int[] st = statsMap.get(teamIdx);
    int wins = (st != null) ? st[0] : 0;
    int score = (scoreParam != null && !scoreParam.isEmpty())
            ? Integer.parseInt(scoreParam)
            : ((st != null) ? st[1] : 0);

    String displayRank = (rankParam != null && !rankParam.isEmpty())
            ? rankParam
            : (computedRank > 0 ? String.format("%02d", computedRank) : "--");

    String teamName = (currentTeam != null) ? currentTeam.getTeam_name() : "Team #" + teamIdx;
    String teamLogo = (currentTeam != null) ? currentTeam.getTeam_logo() : null;

    // TODO: DB 테이블/DAO 연결 시 아래 샘플 리스트를 실제 조회 결과로 교체
    List<String> formList = Arrays.asList("L", "W", "W", "L", "W");
%>
<html>
<head>
<meta charset="UTF-8">
<title><%= teamName %> - TEAM PROFILE</title>
<style>
    * { box-sizing: border-box; }
    body {
        margin: 0;
        background: #0a090f;
        color: #f4f3f8;
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    }
    .wrap {
        max-width: 480px;
        margin: 0 auto;
        padding: 18px 16px 36px;
    }
    .topbar {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: 18px;
        font-size: 12px;
        letter-spacing: 0.08em;
        color: #9a96ab;
    }
    .topbar a {
        color: #e6e4ee;
        text-decoration: none;
        font-weight: 600;
    }
    .league-badge {
        background: #221b36;
        color: #b794f4;
        padding: 5px 10px;
        border-radius: 6px;
        font-weight: 700;
    }
    .hero {
        background: linear-gradient(145deg, #211734 0%, #141120 100%);
        border: 1px solid #352754;
        border-radius: 16px;
        padding: 18px;
        margin-bottom: 24px;
    }
    .hero-meta {
        display: flex;
        justify-content: space-between;
        font-size: 11px;
        letter-spacing: 0.08em;
        color: #b39ddb;
        margin-bottom: 14px;
    }
    .hero-main {
        display: flex;
        align-items: center;
        gap: 14px;
        margin-bottom: 16px;
    }
    .logo-box {
        width: 72px;
        height: 72px;
        border-radius: 14px;
        background: #ffffff;
        display: flex;
        align-items: center;
        justify-content: center;
        overflow: hidden;
        flex-shrink: 0;
    }
    .logo-box img {
        width: 58px;
        height: 58px;
        object-fit: contain;
    }
    .team-title {
        margin: 0;
        font-size: 22px;
        font-weight: 800;
        line-height: 1.2;
    }
    .team-sub {
        margin-top: 4px;
        font-size: 13px;
        color: #b8b3c8;
    }
    .hero-foot {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 8px;
    }
    .tags { display: flex; gap: 6px; flex-wrap: wrap; }
    .tag {
        font-size: 11px;
        padding: 5px 9px;
        border-radius: 6px;
        background: rgba(255,255,255,0.06);
        color: #d6d1e6;
    }
    .score-box { text-align: right; }
    .score-label { font-size: 10px; color: #9a96ab; display: block; }
    .score-val { font-size: 24px; font-weight: 800; color: #c4b5fd; }

    .sec-head {
        display: flex;
        justify-content: space-between;
        align-items: baseline;
        margin: 22px 0 10px;
    }
    .sec-head h3 { margin: 0; font-size: 16px; }
    .sec-head span { font-size: 11px; color: #8c879e; letter-spacing: 0.08em; }

    .card {
        background: #14131c;
        border: 1px solid #242230;
        border-radius: 14px;
        overflow: hidden;
    }
    .row {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 13px 15px;
        border-bottom: 1px solid #201e2b;
        font-size: 14px;
    }
    .row:last-child { border-bottom: none; }
    .muted { color: #8c879e; font-size: 12px; margin-right: 10px; }
    .form-badges { display: flex; gap: 5px; }
    .badge {
        width: 22px;
        height: 22px;
        border-radius: 5px;
        font-size: 11px;
        font-weight: 700;
        display: inline-flex;
        align-items: center;
        justify-content: center;
    }
    .badge-w { background: rgba(34, 197, 94, 0.18); color: #4ade80; border: 1px solid rgba(74, 222, 128, 0.35); }
    .badge-l { background: rgba(244, 63, 94, 0.18); color: #fb7185; border: 1px solid rgba(251, 113, 133, 0.35); }

    .role-pill {
        font-size: 11px;
        font-weight: 700;
        padding: 4px 8px;
        border-radius: 6px;
        background: #231d35;
        color: #c4b5fd;
        margin-right: 8px;
    }
    .footer-note {
        margin-top: 26px;
        font-size: 11px;
        color: #6d697d;
        text-align: center;
    }
</style>
</head>
<body>
<div class="wrap">
    <div class="topbar">
        <a href="../ranking/ranking.jsp?gameIdx=<%= gameIdx %>">⇐ 랭킹</a>
        <span>팀 프로파일</span>
        <span class="league-badge">LCK</span>
    </div>

    <section class="hero">
        <div class="hero-meta">
            <span>Team01 / KR</span>
            <span>POWER RANK / <%= displayRank %></span>
        </div>
        <div class="hero-main">
            <div class="logo-box">
                <% if (teamLogo != null && !teamLogo.isEmpty()) { %>
                    <img src="<%= teamLogo %>" alt="<%= teamName %>">
                <% } else { %>
                    <span style="color:#111;font-weight:800;"><%= teamIdx %></span>
                <% } %>
            </div>
            <div>
                <h1 class="team-title"><%= teamName %></h1>
                <div class="team-sub">누적 승수: <%= wins %>승</div>
            </div>
        </div>
        <div class="hero-foot">
            <div class="tags">
                <span class="tag">KOR</span>
                <span class="tag">LEAGUE OF LEGENDS</span>
            </div>
            <div class="score-box">
                <span class="score-label">SCORE</span>
                <span class="score-val"><%= score %></span>
            </div>
        </div>
    </section>

    <!-- 최근 전적 -->
    <div class="sec-head">
        <h3>최근 전적</h3>
        <span>RESULTS</span>
    </div>
    <div class="card">
        <div class="row">
            <div><strong>최근 5경기</strong> <span class="muted">· 집계 연동 전 예시</span></div>
            <div class="form-badges">
                <% for (String r : formList) { %>
                    <span class="badge <%= "W".equals(r) ? "badge-w" : "badge-l" %>"><%= r %></span>
                <% } %>
            </div>
        </div>
        <div class="row">
            <div><span class="muted">07.22</span> BNK FEARX</div>
            <div><strong>2 : 0</strong> <span class="badge badge-w">W</span></div>
        </div>
        <div class="row">
            <div><span class="muted">07.20</span> DN Freecs</div>
            <div><strong>1 : 2</strong> <span class="badge badge-l">L</span></div>
        </div>
    </div>

    <!-- 경기 일정 -->
    <div class="sec-head">
        <h3>경기 일정</h3>
        <span>SCHEDULE</span>
    </div>
    <div class="card">
        <div class="row">
            <div><span class="muted">07.26</span> DRX</div>
            <div style="color:#c4b5fd;font-weight:700;">17:00 KST</div>
        </div>
        <div class="row">
            <div><span class="muted">07.29</span> KT Rolster</div>
            <div style="color:#c4b5fd;font-weight:700;">19:00 KST</div>
        </div>
    </div>

    <!-- 선수 명단 -->
    <div class="sec-head">
        <h3>선수 명단</h3>
        <span>ROSTER / 05</span>
    </div>
    <div class="card">
        <div class="row">
            <div><span class="muted">01</span> <strong>TOP</strong></div>
            <div><span class="role-pill">TOP</span> &rsaquo;</div>
        </div>
        <div class="row">
            <div><span class="muted">02</span> <strong>JGL</strong></div>
            <div><span class="role-pill">JGL</span> &rsaquo;</div>
        </div>
        <div class="row">
            <div><span class="muted">03</span> <strong>MID</strong></div>
            <div><span class="role-pill">MID</span> &rsaquo;</div>
        </div>
        <div class="row">
            <div><span class="muted">04</span> <strong>ADC</strong></div>
            <div><span class="role-pill">ADC</span> &rsaquo;</div>
        </div>
        <div class="row">
            <div><span class="muted">05</span> <strong>SUP</strong></div>
            <div><span class="role-pill">SUP</span> &rsaquo;</div>
        </div>
    </div>

    <p class="footer-note">//////////</p>
    
 
</div>
</body>
</html>