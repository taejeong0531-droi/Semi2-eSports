<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>MATCHDAY.GG - 프로 e스포츠 경기 일정</title>
<style>
    :root {
        --bg-main: #0e1217;
        --bg-panel: #161c24;
        --bg-card: #1c2430;
        --bg-hover: #252f3f;
        --border-color: #2a3444;
        --accent-lime: #e2f16b;
        --accent-lime-dim: #b8c64e;
        --live-red: #ff3b47;
        --text-primary: #f1f5f9;
        --text-secondary: #94a3b8;
        --text-muted: #64748b;
    }

    * {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
    }

    body {
        background-color: var(--bg-main);
        color: var(--text-primary);
        font-family: 'Malgun Gothic', 'Apple SD Gothic Neo', sans-serif;
        line-height: 1.5;
    }

    a {
        color: inherit;
        text-decoration: none;
    }

    /* 상단 네비게이션 */
    .navbar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 0 32px;
        height: 64px;
        background-color: #11161d;
        border-bottom: 1px solid var(--border-color);
    }

    .nav-left {
        display: flex;
        align-items: center;
        gap: 36px;
    }

    .logo {
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 20px;
        font-weight: 900;
        letter-spacing: 0.5px;
    }

    .logo-icon {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        width: 28px;
        height: 28px;
        background-color: var(--accent-lime);
        color: #0e1217;
        border-radius: 6px;
        font-size: 16px;
    }

    .nav-menu {
        display: flex;
        gap: 24px;
        font-size: 14px;
        font-weight: 600;
        color: var(--text-secondary);
    }

    .nav-menu a {
        padding: 20px 4px;
        border-bottom: 2px solid transparent;
        transition: 0.2s;
    }

    .nav-menu a:hover,
    .nav-menu a.active {
        color: var(--accent-lime);
        border-bottom-color: var(--accent-lime);
    }

    .nav-right {
        display: flex;
        align-items: center;
        gap: 20px;
        font-size: 13px;
        color: var(--text-secondary);
    }

    /* 메인 컨테이너 */
    .container {
        max-width: 1280px;
        margin: 0 auto;
        padding: 36px 24px 60px;
    }

    /* 상단 히어로 헤더 */
    .hero-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-end;
        padding-bottom: 28px;
        border-bottom: 1px solid var(--border-color);
        margin-bottom: 24px;
    }

    .hero-badge {
        color: var(--accent-lime);
        font-size: 13px;
        font-weight: 700;
        letter-spacing: 0.5px;
        margin-bottom: 8px;
    }

    .hero-title {
        font-size: 38px;
        font-weight: 900;
        letter-spacing: -0.5px;
        margin-bottom: 8px;
    }

    .hero-sub {
        font-size: 14px;
        color: var(--text-secondary);
    }

    .hero-date-box {
        text-align: right;
    }

    .hero-date-label {
        font-size: 12px;
        font-weight: 700;
        color: var(--accent-lime);
        margin-bottom: 4px;
    }

    .hero-date-value {
        font-size: 46px;
        font-weight: 900;
        color: var(--accent-lime);
        line-height: 1;
        letter-spacing: -1px;
    }

    /* 주간 캘린더 바 */
    .week-strip {
        display: grid;
        grid-template-columns: 190px repeat(7, 1fr) 150px;
        gap: 10px;
        align-items: stretch;
        margin-bottom: 28px;
    }

    .week-title-box {
        display: flex;
        flex-direction: column;
        justify-content: center;
        padding: 12px 16px;
    }

    .week-title-box strong {
        font-size: 16px;
    }

    .week-title-box span {
        font-size: 11px;
        color: var(--text-muted);
        margin-top: 2px;
    }

    .day-card {
        background-color: var(--bg-panel);
        border: 1px solid var(--border-color);
        border-radius: 10px;
        padding: 12px 8px;
        text-align: center;
        cursor: pointer;
        transition: 0.2s;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        gap: 4px;
    }

    .day-card:hover {
        background-color: var(--bg-hover);
    }

    .day-card .dow {
        font-size: 12px;
        color: var(--text-secondary);
    }

    .day-card .date-num {
        font-size: 20px;
        font-weight: 800;
    }

    .day-card .status-txt {
        font-size: 11px;
        color: var(--text-muted);
    }

    .day-card.has-match {
        border-color: var(--accent-lime-dim);
        background-color: #202820;
    }

    .day-card.has-match .status-txt {
        color: var(--accent-lime);
        border: 1px solid var(--accent-lime-dim);
        border-radius: 12px;
        padding: 1px 8px;
        margin-top: 2px;
    }

    .day-card.active {
        background-color: var(--accent-lime);
        color: #0e1217;
        border-color: var(--accent-lime);
    }

    .day-card.active .dow,
    .day-card.active .status-txt {
        color: #1f2912;
        font-weight: 700;
    }

    .day-card.active .status-txt {
        border: 1px solid #1f2912;
        border-radius: 12px;
        padding: 1px 8px;
        margin-top: 2px;
    }

    .calendar-btn {
        background-color: var(--bg-panel);
        border: 1px solid var(--border-color);
        border-radius: 10px;
        color: var(--text-primary);
        font-size: 13px;
        font-weight: 600;
        cursor: pointer;
        transition: 0.2s;
    }

    .calendar-btn:hover {
        background-color: var(--bg-hover);
    }

    /* 메인 2단 그리드 */
    .main-grid {
        display: grid;
        grid-template-columns: 340px 1fr;
        gap: 24px;
    }

    /* 좌측 토너먼트 정보 패널 */
    .side-panel {
        background-color: var(--bg-panel);
        border: 1px solid var(--border-color);
        border-radius: 14px;
        overflow: hidden;
        height: fit-content;
    }

    .tournament-banner {
        padding: 28px 24px;
        background: linear-gradient(135deg, #1d2633 0%, #11161d 100%);
        border-bottom: 1px solid var(--border-color);
    }

    .tournament-banner h2 {
        font-size: 22px;
        font-weight: 900;
        margin-bottom: 8px;
    }

    .tournament-banner p {
        font-size: 13px;
        color: var(--text-secondary);
    }

    .venue-box {
        padding: 20px 24px;
        border-bottom: 1px solid var(--border-color);
    }

    .venue-box h3 {
        font-size: 15px;
        font-weight: 700;
        margin-bottom: 4px;
    }

    .venue-box p {
        font-size: 12px;
        color: var(--text-muted);
    }

    .info-box {
        padding: 20px 24px;
    }

    .info-box h4 {
        font-size: 14px;
        margin-bottom: 8px;
    }

    .info-meta {
        font-size: 12px;
        color: var(--text-secondary);
        margin-bottom: 16px;
    }

    .bracket-btn {
        display: flex;
        justify-content: space-between;
        align-items: center;
        width: 100%;
        padding: 12px 16px;
        background-color: var(--bg-card);
        border: 1px solid var(--border-color);
        border-radius: 8px;
        font-size: 13px;
        font-weight: 600;
        transition: 0.2s;
    }

    .bracket-btn:hover {
        background-color: var(--bg-hover);
        border-color: var(--accent-lime);
    }

    /* 우측 컨텐츠 영역 */
    .section-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 14px;
    }

    .section-title {
        font-size: 18px;
        font-weight: 800;
    }

    .section-en {
        font-size: 12px;
        font-weight: 700;
        color: var(--text-muted);
        letter-spacing: 0.5px;
    }

    /* 진행 중인 경기 카드 */
    .live-card {
        background: linear-gradient(90deg, #2a2417 0%, #1c2430 50%, #2b211a 100%);
        border: 1px solid var(--accent-lime-dim);
        border-radius: 14px;
        padding: 20px 24px;
        margin-bottom: 32px;
    }

    .live-top-bar {
        display: flex;
        align-items: center;
        gap: 12px;
        margin-bottom: 24px;
        font-size: 13px;
        font-weight: 600;
    }

    .live-badge {
        background-color: var(--live-red);
        color: #fff;
        font-size: 11px;
        font-weight: 800;
        padding: 3px 10px;
        border-radius: 12px;
    }

    .live-scoreboard {
        display: flex;
        justify-content: center;
        align-items: center;
        gap: 36px;
        margin-bottom: 28px;
    }

    .team-block {
        display: flex;
        align-items: center;
        gap: 14px;
        font-size: 24px;
        font-weight: 900;
    }

    .team-tag-box {
        width: 48px;
        height: 48px;
        border-radius: 10px;
        background-color: rgba(255, 255, 255, 0.08);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 15px;
        font-weight: 900;
    }

    .team-tag-gen {
        color: #f3c65f;
        border: 1px solid #f3c65f;
    }

    .team-tag-hle {
        color: #ff7a2f;
        border: 1px solid #ff7a2f;
    }

    .score-center {
        display: flex;
        align-items: center;
        gap: 16px;
        text-align: center;
    }

    .score-num {
        font-size: 42px;
        font-weight: 900;
        line-height: 1;
    }

    .score-vs {
        font-size: 14px;
        font-weight: 700;
        color: var(--text-secondary);
    }

    .live-bottom-bar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding-top: 16px;
        border-top: 1px solid rgba(255, 255, 255, 0.1);
    }

    .map-status-group {
        display: flex;
        gap: 28px;
        font-size: 13px;
    }

    .map-item span {
        display: block;
        font-size: 11px;
        color: var(--text-muted);
    }

    .watch-btn {
        background-color: var(--accent-lime);
        color: #0e1217;
        font-size: 13px;
        font-weight: 800;
        padding: 10px 20px;
        border-radius: 8px;
        border: none;
        cursor: pointer;
        transition: 0.2s;
    }

    .watch-btn:hover {
        background-color: #d4e650;
    }

    /* 필터 탭 */
    .filter-tabs {
        display: flex;
        gap: 8px;
        margin-left: 16px;
    }

    .tab-btn {
        background-color: var(--bg-panel);
        color: var(--text-secondary);
        border: 1px solid var(--border-color);
        padding: 5px 14px;
        border-radius: 16px;
        font-size: 12px;
        font-weight: 700;
        cursor: pointer;
        transition: 0.2s;
    }

    .tab-btn.active {
        background-color: var(--accent-lime);
        color: #0e1217;
        border-color: var(--accent-lime);
    }

    /* 경기 리스트 행 */
    .match-list {
        display: flex;
        flex-direction: column;
        gap: 12px;
        margin-bottom: 32px;
    }

    .match-row {
        display: flex;
        align-items: center;
        justify-content: space-between;
        background-color: var(--bg-panel);
        border: 1px solid var(--border-color);
        border-radius: 12px;
        padding: 18px 24px;
        transition: 0.2s;
    }

    .match-row:hover {
        background-color: var(--bg-card);
    }

    .match-row-left {
        display: flex;
        align-items: center;
        gap: 28px;
    }

    .match-time {
        min-width: 85px;
    }

    .match-time .date-small {
        display: block;
        font-size: 12px;
        color: var(--text-muted);
    }

    .match-time .time-big {
        font-size: 20px;
        font-weight: 900;
    }

    .match-teams {
        display: flex;
        flex-direction: column;
        gap: 4px;
    }

    .match-teams .teams-line {
        font-size: 16px;
        font-weight: 800;
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .match-teams .stage-line {
        font-size: 12px;
        color: var(--text-secondary);
    }

    .final-score {
        font-size: 22px;
        font-weight: 900;
        margin: 0 8px;
    }

    .match-actions {
        display: flex;
        gap: 8px;
    }

    .btn-ghost {
        background-color: var(--bg-card);
        color: var(--text-primary);
        border: 1px solid var(--border-color);
        padding: 8px 14px;
        border-radius: 8px;
        font-size: 12px;
        font-weight: 600;
        cursor: pointer;
    }

    .btn-ghost:hover {
        border-color: var(--accent-lime);
    }

    .status-pill {
        background-color: #252f3f;
        color: var(--text-secondary);
        font-size: 12px;
        font-weight: 700;
        padding: 6px 14px;
        border-radius: 6px;
        display: inline-block;
        margin-bottom: 6px;
    }

    .hidden {
        display: none !important;
    }

    /* 반응형 */
    @media (max-width: 1024px) {
        .week-strip {
            grid-template-columns: repeat(4, 1fr);
        }
        .main-grid {
            grid-template-columns: 1fr;
        }
    }
</style>
</head>
<body>

    <!-- 상단 네비게이션 (기존 header.jsp와 합칠 경우 이 부분 분리) -->
    <header class="navbar">
        <div class="nav-left">
            <a href="index.jsp" class="logo">
                <span class="logo-icon">M</span>
                <span>MATCHDAY.GG</span>
            </a>
            <nav class="nav-menu">
                <a href="schedule.jsp" class="active">경기 일정</a>
                <a href="#">리그</a>
                <a href="#">팀/선수</a>
                <a href="#">뉴스</a>
            </nav>
        </div>
        <div class="nav-right">
            <span>LEAGUE OF LEGENDS / LCK</span>
            <span>KST / 한국 시간</span>
        </div>
    </header>

    <main class="container">
        <!-- 상단 헤더 -->
        <section class="hero-header">
            <div>
                <div class="hero-badge">SEASON 2026 / LCK FINALS</div>
                <h1 class="hero-title">프로 e스포츠 경기 일정</h1>
                <p class="hero-sub">리그 오브 레전드 · 2026 우리은행 LCK 파이널 · SEOUL / KSPO DOME</p>
            </div>
            <div class="hero-date-box">
                <div class="hero-date-label">결승 주말 · FINALS WEEKEND</div>
                <div class="hero-date-value">09.12-13</div>
            </div>
        </section>

        <!-- 주간 캘린더 바 -->
        <section class="week-strip">
            <div class="week-title-box">
                <strong>9월 둘째 주</strong>
                <span>(SEPTEMBER WEEK 2)</span>
            </div>
            <div class="day-card" onclick="selectDate('all', this)">
                <span class="dow">월</span><span class="date-num">07</span><span class="status-txt">경기 없음</span>
            </div>
            <div class="day-card" onclick="selectDate('all', this)">
                <span class="dow">화</span><span class="date-num">08</span><span class="status-txt">경기 없음</span>
            </div>
            <div class="day-card" onclick="selectDate('all', this)">
                <span class="dow">수</span><span class="date-num">09</span><span class="status-txt">경기 없음</span>
            </div>
            <div class="day-card" onclick="selectDate('all', this)">
                <span class="dow">목</span><span class="date-num">10</span><span class="status-txt">경기 없음</span>
            </div>
            <div class="day-card" onclick="selectDate('all', this)">
                <span class="dow">금</span><span class="date-num">11</span><span class="status-txt">경기 없음</span>
            </div>
            <div class="day-card has-match" onclick="selectDate('09-12', this)">
                <span class="dow">토</span><span class="date-num">12</span><span class="status-txt">1 MATCH · 완료</span>
            </div>
            <div class="day-card active" onclick="selectDate('09-13', this)">
                <span class="dow">일</span><span class="date-num">13</span><span class="status-txt">1 MATCH · 진행 중</span>
            </div>
            <button type="button" class="calendar-btn" onclick="selectDate('all', null)">캘린더 보기</button>
        </section>

        <!-- 메인 2단 그리드 -->
        <div class="main-grid">
            <!-- 좌측 토너먼트 정보 -->
            <aside class="side-panel">
                <div class="tournament-banner">
                    <h2>LCK FINALS 2026</h2>
                    <p>리그 오브 레전드 · 2026 우리은행 LCK 파이널</p>
                </div>
                <div class="venue-box">
                    <h3>KSPO DOME (올림픽체조경기장)</h3>
                    <p>서울 송파구 올림픽로 424</p>
                </div>
                <div class="info-box">
                    <h4>토너먼트 정보</h4>
                    <p class="info-meta">결승전 · Bo5 &nbsp;|&nbsp; 현장 관객 15,000석 &nbsp;|&nbsp; 총 상금 4억원</p>
                    <a href="#" class="bracket-btn">
                        <span>대진표 보기 (Bracket)</span>
                        <span>&gt;</span>
                    </a>
                </div>
            </aside>

            <!-- 우측 경기 일정 영역 -->
            <section>
                <!-- 진행 중인 경기 -->
                <div class="section-header">
                    <h2 class="section-title">진행 중인 경기</h2>
                    <span class="section-en">LIVE MATCH</span>
                </div>

                <div class="live-card">
                    <div class="live-top-bar">
                        <span class="live-badge">● LIVE</span>
                        <span>실시간 · 9월 13일 일 14:00 · 결승전 (Bo5)</span>
                    </div>

                    <div class="live-scoreboard">
                        <div class="team-block">
                            <div class="team-tag-box team-tag-gen">GEN</div>
                            <span>GEN</span>
                        </div>
                        <div class="score-center">
                            <span class="score-num">1</span>
                            <span class="score-vs">VS</span>
                            <span class="score-num">1</span>
                        </div>
                        <div class="team-block">
                            <span>HLE</span>
                            <div class="team-tag-box team-tag-hle">HLE</div>
                        </div>
                    </div>

                    <div class="live-bottom-bar">
                        <div class="map-status-group">
                            <div class="map-item"><span>Map 1</span><strong>GEN 승</strong></div>
                            <div class="map-item"><span>Map 2</span><strong>HLE 승</strong></div>
                            <div class="map-item"><span>Map 3</span><strong style="color: var(--accent-lime);">IN PROGRESS</strong></div>
                        </div>
                        <button type="button" class="watch-btn" onclick="alert('실시간 중계 페이지로 이동합니다.')">▶ 실시간 중계 시청</button>
                    </div>
                </div>

                <!-- 오늘 경기 일정 & 필터 탭 -->
                <div class="section-header">
                    <div style="display: flex; align-items: center;">
                        <h2 class="section-title">오늘 경기 일정</h2>
                        <div class="filter-tabs">
                            <button type="button" class="tab-btn active" onclick="filterMatches('09-13', this)">9월 13일 (오늘)</button>
                            <button type="button" class="tab-btn" onclick="filterMatches('09-12', this)">9월 12일 (종료)</button>
                            <button type="button" class="tab-btn" onclick="filterMatches('all', this)">전체 일정</button>
                        </div>
                    </div>
                    <span class="section-en">SCHEDULE</span>
                </div>

                <div class="match-list" id="matchList">
                    <!-- 9월 13일 경기 -->
                    <div class="match-row" data-date="09-13">
                        <div class="match-row-left">
                            <div class="match-time">
                                <span class="date-small">9월 13일 일</span>
                                <span class="time-big">14:00</span>
                            </div>
                            <div class="match-teams">
                                <div class="teams-line">Gen.G <span style="color:var(--text-muted); font-size:13px;">vs</span> 한화생명e스포츠</div>
                                <div class="stage-line">결승전 · Bo5 · 생중계 진행 중</div>
                            </div>
                        </div>
                        <div class="match-actions">
                            <a href="seat.jsp" class="btn-ghost">좌석 예매</a>
                            <button type="button" class="btn-ghost">상세 보기</button>
                        </div>
                    </div>

                    <!-- 9월 12일 종료 경기 -->
                    <div class="match-row" data-date="09-12">
                        <div class="match-row-left">
                            <div class="match-time">
                                <span class="date-small">9월 12일 토</span>
                                <span class="time-big">14:00</span>
                            </div>
                            <div class="match-teams">
                                <div class="teams-line">
                                    한화생명e스포츠
                                    <span class="final-score">3 : 1</span>
                                    T1
                                </div>
                                <div class="stage-line">결승 진출전 · Bo5 · 종료 (FINAL)</div>
                            </div>
                        </div>
                        <div style="text-align: right;">
                            <div class="status-pill">종료 (FINAL)</div>
                            <div class="match-actions">
                                <button type="button" class="btn-ghost">▶ 하이라이트</button>
                                <button type="button" class="btn-ghost">VOD 보기</button>
                            </div>
                        </div>
                    </div>
                </div>
            </section>
        </div>
    </main>

    <script>
        function filterMatches(dateKey, btn) {
            // 탭 활성화 표시
            document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
            if (btn) btn.classList.add('active');

            // 리스트 필터링
            const rows = document.querySelectorAll('.match-row');
            rows.forEach(row => {
                if (dateKey === 'all' || row.dataset.date === dateKey) {
                    row.classList.remove('hidden');
                } else {
                    row.classList.add('hidden');
                }
            });
        }

        function selectDate(dateKey, card) {
            document.querySelectorAll('.day-card').forEach(c => c.classList.remove('active'));
            if (card) card.classList.add('active');

            const tabMap = { '09-13': 0, '09-12': 1, 'all': 2 };
            const tabs = document.querySelectorAll('.tab-btn');
            const targetBtn = tabs[tabMap[dateKey]];
            filterMatches(dateKey, targetBtn);
        }
    </script>
</body>
</html>