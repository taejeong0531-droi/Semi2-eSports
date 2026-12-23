<<<<<<< Updated upstream
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
=======
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import = "com.project2.team.TeamDTO" %>
<%@ page import = "java.util.*" %>
<%@ page import = "com.project2.team.TeamDAO" %>
<%@ page import = "com.project2.ranking.RankingDTO" %>
<%@ page import = "com.project2.matchresult.MatchResultDTO" %>
<%@ page import = "com.project2.matchresult.MatchResultDAO" %>
<%@ page import = "com.project2.player.PlayerDTO" %>
<%@ page import = "com.project2.player.PlayerDAO" %>
<%@ page import="com.project2.match.MatchDTO" %>

>>>>>>> Stashed changes
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Player Profile</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        body {
            background-color: #0b0b12;
            color: #f3f4f6;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Malgun Gothic", sans-serif;
            display: flex;
            justify-content: center;
            min-height: 100vh;
            padding: 0 16px 40px;
        }
        .container {
            width: 100%;
            max-width: 480px;
        }

        /* 상단 헤더 */
        .top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 18px 0;
            border-bottom: 1px solid #1e1e2e;
            margin-bottom: 20px;
        }
        .back-link {
            color: #f3f4f6;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .header-title {
            font-size: 12px;
            letter-spacing: 2px;
            color: #9ca3af;
            font-weight: 600;
        }
        .league-badge {
            background-color: #1f1933;
            color: #a78bfa;
            border: 1px solid #3b2d63;
            font-size: 11px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 6px;
        }

        /* 메인 히어로 카드 */
        .hero-card {
            background: linear-gradient(135deg, #1b142c 0%, #11101b 100%);
            border: 1px solid #2a243d;
            border-radius: 16px;
            padding: 28px 24px;
            position: relative;
            overflow: hidden;
            margin-bottom: 28px;
        }
        .hero-sub {
            font-size: 11px;
            letter-spacing: 1.5px;
            color: #a78bfa;
            font-weight: 600;
            margin-bottom: 10px;
        }
        .player-nick {
            font-size: 46px;
            font-weight: 900;
            letter-spacing: -1px;
            line-height: 1.05;
            margin-bottom: 14px;
        }
        .player-realname {
            font-size: 18px;
            color: #d1d5db;
            font-weight: 600;
            margin-bottom: 14px;
        }
        .badge-group {
            display: flex;
            gap: 8px;
        }
        .badge {
            font-size: 11px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 6px;
            background-color: #262636;
            color: #d1d5db;
        }
        .badge.pos {
            background-color: #2d1f4e;
            color: #c4b5fd;
        }
        .hero-deco {
            position: absolute;
            right: -20px;
            top: 50%;
            transform: translateY(-50%);
            width: 150px;
            height: 150px;
            border: 1px solid rgba(167, 139, 250, 0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            pointer-events: none;
        }
        .hero-deco-inner {
            width: 46px;
            height: 46px;
            border: 2px solid rgba(167, 139, 250, 0.6);
            box-shadow: 0 0 12px rgba(167, 139, 250, 0.35);
        }

        /* 섹션 공통 헤더 */
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: baseline;
            margin-bottom: 12px;
        }
        .section-title {
            font-size: 19px;
            font-weight: 800;
        }
        .section-en {
            font-size: 11px;
            letter-spacing: 1.5px;
            color: #8b5cf6;
            font-weight: 600;
        }

        /* 지표 카드 3개 */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 10px;
            margin-bottom: 28px;
        }
        .stat-card {
            background-color: #11111a;
            border: 1px solid #222233;
            border-radius: 12px;
            padding: 16px 14px;
        }
        .stat-label {
            font-size: 11px;
            color: #9ca3af;
            margin-bottom: 8px;
        }
        .stat-value {
            font-size: 24px;
            font-weight: 800;
        }
        .stat-value.accent {
            color: #a78bfa;
        }

        /* 선수 정보 리스트 박스 */
        .info-box {
            background-color: #11111a;
            border: 1px solid #222233;
            border-radius: 14px;
            overflow: hidden;
            margin-bottom: 14px;
        }
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 15px 18px;
            border-bottom: 1px solid #1e1e2e;
            font-size: 14px;
        }
        .info-row:last-child {
            border-bottom: none;
        }
        .info-label {
            color: #9ca3af;
        }
        .info-value {
            font-weight: 700;
            color: #f3f4f6;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
        }
        .team-logo-box {
            background-color: #ffffff;
            color: #e11d48;
            font-size: 10px;
            font-weight: 900;
            padding: 2px 6px;
            border-radius: 4px;
        }

        /* 하단 요약 박스 */
        .role-box {
            background-color: #181426;
            border: 1px solid #2d2547;
            border-radius: 12px;
            padding: 14px 16px;
            margin-bottom: 24px;
        }
        .role-title {
            font-size: 13px;
            font-weight: 700;
            color: #a78bfa;
            margin-bottom: 4px;
        }
        .role-desc {
            font-size: 13px;
            color: #9ca3af;
            line-height: 1.4;
        }

        /* 푸터 */
        .footer-note {
            border-top: 1px solid #1e1e2e;
            padding-top: 14px;
            font-size: 12px;
            color: #6b7280;
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- 상단 헤더 -->
        <header class="top-bar">
            <a href="../ranking/ranking.jsp" class="back-link">&larr; 팀 상세</a>
            <span class="header-title">PLAYER PROFILE</span>
            <span class="league-badge">LCK</span>
        </header>

        <!-- 히어로 카드 -->
        <section class="hero-card">
            <div class="hero-sub">NEXUS / PLAYER &nbsp; 01</div>
            <h1 class="player-nick">Doran</h1>
            <div class="player-realname">최현준</div>
            <div class="badge-group">
                <span class="badge pos">TOP</span>
                <span class="badge">KOR</span>
            </div>
            <div class="hero-deco">
                <div class="hero-deco-inner"></div>
            </div>
        </section>

        <!-- 선수 지표 -->
        <section>
            <div class="section-header">
                <h2 class="section-title">선수 지표</h2>
                <span class="section-en">SAMPLE STATS</span>
            </div>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-label">KDA</div>
                    <div class="stat-value accent">4.2</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">CS / MIN</div>
                    <div class="stat-value">8.1</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">킬 관여율</div>
                    <div class="stat-value">63%</div>
                </div>
            </div>
        </section>

        <!-- 선수 정보 -->
        <section>
            <div class="section-header">
                <h2 class="section-title">선수 정보</h2>
                <span class="section-en">PLAYER INFO</span>
            </div>
            <div class="info-box">
                <div class="info-row">
                    <span class="info-label">소속 팀</span>
                    <a href="#" class="info-value">
                        <span class="team-logo-box">T1</span>
                        <span>T1 &rsaquo;</span>
                    </a>
                </div>
                <div class="info-row">
                    <span class="info-label">포지션</span>
                    <span class="info-value">탑</span>
                </div>
                <div class="info-row">
                    <span class="info-label">지역</span>
                    <span class="info-value">대한민국</span>
                </div>
                <div class="info-row">
                    <span class="info-label">기준 시즌</span>
                    <span class="info-value">2025 시즌 참고</span>
                </div>
            </div>

            <div class="role-box">
                <div class="role-title">포지션 한눈에 보기</div>
                <div class="role-desc">사이드 라인을 맡고 한타에서 팀의 전방을 지원하는 포지션이에요.</div>
            </div>
        </section>

        <!-- 하단 안내 -->
        <footer class="footer-note">
            선수 지표는 예시이며 공식 기록이 아닙니다.
        </footer>
    </div>
</body>
</html>