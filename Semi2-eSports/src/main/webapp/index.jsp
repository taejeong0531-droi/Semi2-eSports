<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 현재 로그인 상태 및 권한 확인
    String memberId   = (String) session.getAttribute("memberId");
    String nickname   = (String) session.getAttribute("nickname");
    String role       = (String) session.getAttribute("role");
    String loginError = (String) request.getAttribute("loginError");

    boolean isLogin = (memberId != null);
    boolean isAdmin = "ADMIN".equals(role);
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Semi2 eSports</title>
<!-- 외부 템플릿(Bootswatch Cyborg) & 아이콘 -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/cyborg/bootstrap.min.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

<!-- 기존 공통 CSS -->
<link rel="stylesheet" href="<%= ctx %>/css/Allcss.jsp">
<link rel="stylesheet" href="<%= ctx %>/css/css.jsp">

<style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }

    html, body {
        width: 100%;
        height: 100%;
        overflow: hidden;
        background-color: #090b10;
        font-family: '맑은 고딕', sans-serif;
        color: #ffffff;
    }

    a {
        text-decoration: none;
        color: #ffffff;
    }

    /* 모니터 크기에 자동 맞춤 (얼굴 안 잘리게 contain 유지) */
    .game-screen {
        position: relative;
        width: 100vw;
        height: 100vh;
        min-height: 620px;
        margin: 0;
        border: none;
        background-color: #090b10;
        background-image: url('<%= ctx %>/img/banner/v5.jpg') !important;
        background-size: contain !important;
        background-position: center center !important;
        background-repeat: no-repeat !important;
        overflow: hidden;
    }

    /* 중앙 선수 시인성 유지 + 양쪽 사이드 자연스러운 어둡기 처리 */
    .overlay {
        position: absolute;
        inset: 0;
        background:
            linear-gradient(
                90deg,
                rgba(7, 9, 14, 0.88) 0%,
                rgba(7, 9, 14, 0.35) 22%,
                rgba(7, 9, 14, 0.08) 50%,
                rgba(7, 9, 14, 0.35) 78%,
                rgba(7, 9, 14, 0.88) 100%
            ),
            linear-gradient(
                180deg,
                rgba(7, 9, 14, 0.55) 0%,
                rgba(7, 9, 14, 0.05) 35%,
                rgba(7, 9, 14, 0.65) 100%
            );
        z-index: 1;
        pointer-events: none;
    }

    /* 양쪽 사이드 장식 (와이드 모니터에서 휑함 해소) */
    .side-deco {
        position: fixed;
        top: 50%;
        transform: translateY(-50%);
        z-index: 2;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 16px;
        pointer-events: none;
    }

    .side-left {
        left: 16px;
    }

    .side-right {
        right: 16px;
    }

    .side-line {
        width: 1px;
        height: clamp(70px, 14vh, 160px);
        background: linear-gradient(to bottom, transparent, rgba(200, 170, 110, 0.85), transparent);
    }

    .side-text {
        writing-mode: vertical-rl;
        text-orientation: mixed;
        font-size: clamp(11px, 0.9vw, 14px);
        letter-spacing: 4px;
        font-weight: bold;
        color: rgba(240, 230, 210, 0.78);
        text-shadow: 0 0 10px rgba(0, 0, 0, 0.9);
    }

    /* 실제 UI 레이어 */
    .ui-layer {
        position: relative;
        z-index: 3;
        width: 100%;
        height: 100%;
        padding: clamp(16px, 2.4vh, 32px) clamp(44px, 4.5vw, 84px);
    }

    .ui-box {
        position: absolute;
        z-index: 3;
        backdrop-filter: blur(6px);
        -webkit-backdrop-filter: blur(6px);
    }

    /* 1. 왼쪽 상단: 로그인 폼 / 내 정보 */
    .login-area {
        top: clamp(16px, 2.5vh, 32px);
        left: clamp(44px, 4.5vw, 84px);
        background-color: rgba(10, 13, 20, 0.86);
        border: 1px solid #c8aa6e;
        padding: 10px 14px;
        border-radius: 8px;
        font-size: clamp(12px, 0.95vw, 14px);
    }

    .login-form {
        display: flex;
        align-items: center;
        gap: 6px;
        flex-wrap: wrap;
    }

    .login-form .form-control {
        width: clamp(95px, 8vw, 140px);
        background-color: #161a24;
        color: #ffffff;
        border-color: #555;
        font-size: 12px;
    }

    .login-form .form-control:focus {
        border-color: #c8aa6e;
        box-shadow: 0 0 0 0.15rem rgba(200, 170, 110, 0.25);
        background-color: #1b202d;
        color: #ffffff;
    }

    .login-form .btn-gold {
        background-color: #c8aa6e;
        color: #111111;
        border: none;
        font-weight: bold;
    }

    .login-form .btn-gold:hover {
        background-color: #e0c385;
        color: #111111;
    }

    .login-info {
        display: flex;
        align-items: center;
        gap: 10px;
    }

    .login-info a,
    .login-form a {
        font-weight: bold;
        color: #f0e6d2;
    }

    .login-info a:hover,
    .login-form a:hover {
        color: #c8aa6e;
    }

    .error-msg {
        color: #ff6b6b;
        font-size: 12px;
        margin-top: 6px;
    }

    /* 2. 오른쪽 상단: 마이페이지 / 관리자 메뉴 */
    .mypage-area {
        top: clamp(16px, 2.5vh, 32px);
        right: clamp(44px, 4.5vw, 84px);
        background-color: rgba(10, 13, 20, 0.84);
        border: 1px solid #c8aa6e;
        padding: 10px 16px;
        border-radius: 8px;
        display: flex;
        align-items: center;
        gap: clamp(10px, 1.2vw, 20px);
        font-size: clamp(12px, 1vw, 15px);
    }

    .mypage-area a:hover {
        color: #c8aa6e;
    }

    .admin-link {
        color: #ff6b6b !important;
        font-weight: bold;
    }

    /* 3. 왼쪽 중단: 세로 메뉴 (Bootstrap list-group 스타일 결합) */
    .menu-area {
        top: clamp(92px, 14vh, 150px);
        left: clamp(44px, 4.5vw, 84px);
        width: clamp(220px, 17vw, 285px);
        background-color: rgba(10, 13, 20, 0.82);
        border: 1px solid rgba(200, 170, 110, 0.55);
        border-radius: 8px;
        overflow: hidden;
    }

    .menu-area .list-group-item {
        background-color: transparent;
        color: #e2e8f0;
        border: none;
        border-bottom: 1px solid rgba(255, 255, 255, 0.06);
        padding: clamp(11px, 1.5vh, 16px) 20px;
        font-size: clamp(14px, 1.1vw, 16px);
        font-weight: bold;
        display: flex;
        align-items: center;
        gap: 10px;
        transition: background-color 0.2s ease, border-left 0.2s ease;
    }

    .menu-area .list-group-item:last-child {
        border-bottom: none;
    }

    .menu-area .list-group-item i {
        color: #c8aa6e;
    }

    .menu-area .list-group-item:hover {
        background-color: rgba(200, 170, 110, 0.28);
        color: #ffffff;
        border-left: 4px solid #c8aa6e;
    }

    /* 4. 오른쪽 중단: 시간마다 변경되는 일정 배너 */
    .banner-area {
        top: clamp(92px, 14vh, 150px);
        right: clamp(44px, 4.5vw, 84px);
        width: clamp(260px, 23vw, 390px);
        height: clamp(155px, 23vh, 240px);
        border: 2px solid #c8aa6e;
        border-radius: 8px;
        overflow: hidden;
        background-color: rgba(10, 13, 20, 0.85);
    }

    .banner-area img {
        width: 100%;
        height: 100%;
        object-fit: cover;
        display: block;
    }

    .banner-label {
        position: absolute;
        bottom: 0;
        left: 0;
        right: 0;
        background-color: rgba(0, 0, 0, 0.78);
        padding: 7px 10px;
        font-size: clamp(12px, 0.95vw, 14px);
        text-align: center;
        color: #f0e6d2;
    }

    /* 좁은 화면 대응 */
    @media (max-width: 900px) {
        .side-deco {
            display: none;
        }
        .login-area, .menu-area {
            left: 16px;
        }
        .mypage-area, .banner-area {
            right: 16px;
        }
    }
</style>
</head>
<body>

    <div class="game-screen">
        <div class="overlay"></div>

        <!-- 왼쪽 사이드 장식 -->
        <div class="side-deco side-left">
            <div class="side-line"></div>
            <span class="side-text">SEMI2 ESPORTS</span>
            <div class="side-line"></div>
        </div>

        <!-- 오른쪽 사이드 장식 -->
        <div class="side-deco side-right">
            <div class="side-line"></div>
            <span class="side-text">TICKET &amp; MATCH</span>
            <div class="side-line"></div>
        </div>

        <div class="ui-layer">
            <!-- 1. 왼쪽 상단: 인라인 로그인 / 로그인 정보 -->
            <div class="ui-box login-area">
                <% if (!isLogin) { %>
                    <form class="login-form" action="login.jsp" method="post">
                        <input type="text" name="userid" class="form-control form-control-sm" placeholder="아이디" required>
                        <input type="password" name="userpwd" class="form-control form-control-sm" placeholder="비밀번호" required>
                        <button type="submit" class="btn btn-sm btn-gold">로그인</button>
                        <span class="text-secondary">|</span>
                        <a href="memberJoin.jsp">회원가입</a>
                    </form>
                    <% if (loginError != null) { %>
                        <div class="error-msg"><%= loginError %></div>
                    <% } %>
                <% } else { %>
                    <div class="login-info">
                        <% if (isAdmin) { %>
                            <span class="badge bg-danger">ADMIN</span>
                        <% } %>
                        <span><strong><%= (nickname != null ? nickname : memberId) %></strong>님</span>
                        <span class="text-secondary">|</span>
                        <a href="logout.jsp">로그아웃</a>
                    </div>
                <% } %>
            </div>
            <!-- 2. 오른쪽 상단: 마이페이지 / 관리자 링크 -->
            <div class="ui-box mypage-area">
                <% if (isLogin) { %>
                    <a href="myPage.jsp"><i class="bi bi-person-circle me-1"></i>마이페이지</a>
                <% } %>
                <% if (isAdmin) { %>
                    <a href="<%= ctx %>/admin/matches/admin.jsp" class="admin-link"><i class="bi bi-shield-lock me-1"></i>관리자 페이지</a>
                <% } %>
                <a href="matchList.jsp"><i class="bi bi-receipt me-1"></i>예매확인</a>
                <a href="bbsList.jsp"><i class="bi bi-megaphone me-1"></i>공지사항</a>
            </div>
            
            <!-- 3. 왼쪽 메뉴 -->
            <div class="ui-box menu-area list-group list-group-flush">
                <a href="<%= ctx %>/game/MatchSchedule.jsp" class="list-group-item list-group-item-action">
                    <i class="bi bi-calendar-event"></i> 대회 / 경기 일정
                </a>
                <a href="<%= ctx %>/ranking/ranking.jsp" class="list-group-item list-group-item-action">
                    <i class="bi bi-trophy"></i> 팀 / 순위표
                </a>
                <a href="seatSelect.jsp" class="list-group-item list-group-item-action">
                    <i class="bi bi-ticket-perforated"></i> 관람석 예매
                </a>
                <a href="board/boardList.jsp" class="list-group-item list-group-item-action">
                    <i class="bi bi-chat-dots"></i> 커뮤니티 게시판
                </a>
            </div>

        <!-- 2. 오른쪽 상단: 마이페이지 / 관리자 링크 -->
        <div class="ui-box mypage-area">
            <% if (isLogin) { %>
                <a href="myPage.jsp">마이페이지</a>
            <% } %>
            <% if (isAdmin) { %>
                <a href="<%= request.getContextPath() %>/admin/matches/admin.jsp" class="admin-link">관리자 페이지</a>
            <% } %>
            <a href="matchList.jsp">예매확인</a>
            <a href="bbsList.jsp">공지사항</a>
        </div>

        <!-- 3. 왼쪽 메뉴 -->
        <div class="ui-box menu-area">
            <a href="/Semi2-eSports/game/MatchSchedule.jsp">대회 / 경기 일정</a>
            <a href="/Semi2-eSports/ranking/ranking.jsp">팀 / 순위표</a>
            <a href="/Semi2-eSports/seat/matchSelect.jsp">관람석 예매</a>
            <a href="board/boardList.jsp">커뮤니티 게시판</a>

        </div>

        <!-- 4. 오른쪽 배너 (3초마다 자동 변경) -->
        <div class="ui-box banner-area">
            <img id="slideImg" src="<%= request.getContextPath() %>/img/banner/banner1.jpg" alt="일정 배너">
            <div class="banner-label" id="slideText">2026 스프링 결승전 안내</div>
        </div>
    </div>

    <script>
        var ctx = '<%= ctx %>';
        var banners = [
            { img: ctx + '/img/banner/banner1.jpg', text: '2026 스프링 결승전 안내' },
            { img: ctx + '/img/banner/banner2.jpg', text: '4강 1경기 (T1 vs GEN)' },
            { img: ctx + '/img/banner/banner3.jpg', text: '4강 2경기 (HLE vs DK)' },
            { img: ctx + '/img/banner/banner4.jpg', text: 'T1 월드 챔피언십 우승 기념' }
        ];
        var idx = 0;

        setInterval(function() {
            idx = (idx + 1) % banners.length;
            document.getElementById('slideImg').src = banners[idx].img;
            document.getElementById('slideText').innerText = banners[idx].text;
        }, 3000);
    </script>
</body>
</html>