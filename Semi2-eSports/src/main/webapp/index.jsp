<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그아웃 요청 처리 (?action=logout)
    String action = request.getParameter("action");
    if ("logout".equals(action)) {
        session.invalidate();
        response.sendRedirect("index.jsp");
        return;
    }

    // 2. 로그인 폼 제출 처리 (POST)
    String loginError = null;
    if ("POST".equalsIgnoreCase(request.getMethod()) && "login".equals(action)) {
        String inputId = request.getParameter("userid");
        String inputPw = request.getParameter("userpwd");

        // Oracle DB 접속 정보 (SQL Tools 하단 기준: 192.168.0.20:1521:xe)
        String url    = "jdbc:oracle:thin:@192.168.0.20:1521:xe";
        String dbUser = "project1"; // 만약 안 되면 "project01" 로 바꿔보세요
        String dbPass = "project1"; // 만약 안 되면 "project01" 로 바꿔보세요

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            conn = DriverManager.getConnection(url, dbUser, dbPass);

            // 실제 MEMBER 테이블 컬럼명 반영 (USER_ID, USER_PW, USER_NAME, ROLE)
            String sql = "SELECT USER_ID, USER_NAME, ROLE FROM MEMBER WHERE USER_ID = ? AND USER_PW = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, inputId);
            pstmt.setString(2, inputPw);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                session.setAttribute("memberId", rs.getString("USER_ID"));
                session.setAttribute("nickname", rs.getString("USER_NAME"));
                session.setAttribute("role", rs.getString("ROLE"));
                response.sendRedirect("index.jsp");
                return;
            } else {
                loginError = "아이디 또는 비밀번호가 일치하지 않습니다.";
            }
        } catch (Exception e) {
            loginError = "DB 오류: " + e.getMessage();
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception e) {}
            if (pstmt != null) try { pstmt.close(); } catch (Exception e) {}
            if (conn != null) try { conn.close(); } catch (Exception e) {}
        }
    }

    // 3. 현재 로그인 상태 및 권한 확인
    String memberId = (String) session.getAttribute("memberId");
    String nickname = (String) session.getAttribute("nickname");
    String role     = (String) session.getAttribute("role");

    boolean isLogin = (memberId != null);
    boolean isAdmin = "ADMIN".equals(role);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports</title>
<style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }

    body {
        font-family: '맑은 고딕', sans-serif;
        background-color: #0b0e14;
        color: white;
    }

    a {
        text-decoration: none;
        color: white;
    }

    /* 전체 게임 화면 느낌의 메인 컨테이너 (배경에 v5.jpg) */
    .game-screen {
        position: relative;
        width: 1200px;
        height: 675px;
        margin: 20px auto;
        border: 2px solid #444;
        background-image: url('<%= request.getContextPath() %>/img/v5.jpg');
        background-size: cover;
        background-position: center;
        overflow: hidden;
    }

    .overlay {
        position: absolute;
        top: 0; left: 0; right: 0; bottom: 0;
        background-color: rgba(0, 0, 0, 0.25);
        z-index: 1;
    }

    .ui-box {
        position: absolute;
        z-index: 2;
    }

    /* 1. 왼쪽 상단: 로그인 폼 / 내 정보 */
    .login-area {
        top: 20px;
        left: 20px;
        background-color: rgba(0, 0, 0, 0.8);
        border: 1px solid #c8aa6e;
        padding: 10px 14px;
        border-radius: 6px;
        font-size: 13px;
    }

    .login-form {
        display: flex;
        align-items: center;
        gap: 6px;
    }

    .login-form input[type="text"],
    .login-form input[type="password"] {
        width: 110px;
        padding: 5px 8px;
        border: 1px solid #555;
        border-radius: 4px;
        background-color: #161a24;
        color: white;
        font-size: 12px;
    }

    .login-form button {
        padding: 5px 12px;
        background-color: #c8aa6e;
        color: #111;
        border: none;
        border-radius: 4px;
        font-weight: bold;
        cursor: pointer;
    }

    .login-form button:hover {
        background-color: #e0c385;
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

    .admin-badge {
        background-color: #e2012d;
        color: white;
        font-size: 11px;
        padding: 2px 6px;
        border-radius: 4px;
        font-weight: bold;
    }

    .error-msg {
        color: #ff6b6b;
        font-size: 12px;
        margin-top: 6px;
    }

    /* 2. 오른쪽 상단: 마이페이지 / 관리자 메뉴 */
    .mypage-area {
        top: 20px;
        right: 20px;
        background-color: rgba(0, 0, 0, 0.75);
        border: 1px solid #c8aa6e;
        padding: 10px 16px;
        border-radius: 6px;
        display: flex;
        gap: 16px;
        font-size: 14px;
    }

    .mypage-area a:hover {
        color: #c8aa6e;
    }

    .admin-link {
        color: #ff6b6b;
        font-weight: bold;
    }

    /* 3. 왼쪽 중단: 세로 메뉴 */
    .menu-area {
        top: 110px;
        left: 20px;
        width: 230px;
        background-color: rgba(0, 0, 0, 0.7);
        border: 1px solid #555;
        border-radius: 6px;
        padding: 10px 0;
    }

    .menu-area a {
        display: block;
        padding: 12px 20px;
        font-size: 15px;
        font-weight: bold;
        color: #e2e8f0;
    }

    .menu-area a:hover {
        background-color: rgba(200, 170, 110, 0.35);
        color: #fff;
        border-left: 4px solid #c8aa6e;
    }

    .admin-menu-title {
        margin-top: 8px;
        padding: 8px 20px 4px;
        border-top: 1px solid #555;
        font-size: 12px;
        color: #ff6b6b;
        font-weight: bold;
    }

    /* 4. 오른쪽 중단: 시간마다 변경되는 일정 배너 */
    .banner-area {
        top: 110px;
        right: 20px;
        width: 300px;
        height: 180px;
        border: 2px solid #c8aa6e;
        border-radius: 6px;
        overflow: hidden;
        background-color: rgba(0, 0, 0, 0.8);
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
        background-color: rgba(0, 0, 0, 0.75);
        padding: 6px 10px;
        font-size: 13px;
        text-align: center;
        color: #f0e6d2;
    }

    /* 5. 오른쪽 하단: 좌석 예매 버튼 */
    .play-area {
        bottom: 30px;
        right: 20px;
    }

    .btn-play {
        display: inline-block;
        padding: 14px 42px;
        background-color: #1e88e5;
        border: 2px solid #c8aa6e;
        border-radius: 6px;
        font-size: 18px;
        font-weight: bold;
        color: white;
    }

    .btn-play:hover {
        background-color: #1565c0;
    }
</style>
</head>
<body>

    <div class="game-screen">
        <div class="overlay"></div>

        <!-- 1. 왼쪽 상단: 인라인 로그인 / 로그인 정보 -->
        <div class="ui-box login-area">
            <% if (!isLogin) { %>
                <form class="login-form" action="index.jsp" method="post">
                    <input type="hidden" name="action" value="login">
                    <input type="text" name="userid" placeholder="아이디" required>
                    <input type="password" name="userpwd" placeholder="비밀번호" required>
                    <button type="submit">로그인</button>
                    <span>|</span>
                    <a href="memberJoin.jsp">회원가입</a>
                </form>
                <% if (loginError != null) { %>
                    <div class="error-msg"><%= loginError %></div>
                <% } %>
            <% } else { %>
                <div class="login-info">
                    <% if (isAdmin) { %>
                        <span class="admin-badge">ADMIN</span>
                    <% } %>
                    <span><strong><%= (nickname != null ? nickname : memberId) %></strong>님</span>
                    <span>|</span>
                    <a href="index.jsp?action=logout">로그아웃</a>
                </div>
            <% } %>
        </div>

        <!-- 2. 오른쪽 상단: 마이페이지 / 관리자 링크 -->
        <div class="ui-box mypage-area">
            <% if (isLogin) { %>
                <a href="myPage.jsp">마이페이지</a>
            <% } %>
            <% if (isAdmin) { %>
                <a href="admin.jsp" class="admin-link">관리자 페이지</a>
            <% } %>
            <a href="matchList.jsp">경기일정</a>
            <a href="bbsList.jsp">공지사항</a>
        </div>

        <!-- 3. 왼쪽 메뉴 -->
        <div class="ui-box menu-area">
            <a href="matchList.jsp">대회 / 경기 일정</a>
            <a href="teamList.jsp">팀 / 순위표</a>
            <a href="seatReserve.jsp">관람석 예매</a>
            <a href="bbsList.jsp">커뮤니티 게시판</a>

            <% if (isAdmin) { %>
                <div class="admin-menu-title">관리자 메뉴</div>
                <a href="admin.jsp">관리자 대시보드</a>
                <a href="matchManage.jsp">경기 관리 / 결과 입력</a>
                <a href="teamEquipManage.jsp">팀 / 장비 관리</a>
                <a href="reserveManage.jsp">좌석 예매 현황</a>
                <a href="memberManage.jsp">회원 관리</a>
            <% } %>
        </div>

        <!-- 4. 오른쪽 배너 (3초마다 자동 변경) -->
        <div class="ui-box banner-area">
            <img id="slideImg" src="<%= request.getContextPath() %>/img/banner1.jpg" alt="일정 배너">
            <div class="banner-label" id="slideText">2026 스프링 결승전 안내</div>
        </div>

        <!-- 5. 오른쪽 하단 버튼 -->
        <div class="ui-box play-area">
            <a href="seatReserve.jsp" class="btn-play">좌석 예매하기</a>
        </div>
    </div>

    <script>
        var ctx = '<%= request.getContextPath() %>';
        var banners = [
            { img: ctx + '/img/banner1.jpg', text: '2026 스프링 결승전 안내' },
            { img: ctx + '/img/banner2.jpg', text: '4강 1경기 (T1 vs GEN)' },
            { img: ctx + '/img/banner3.jpg', text: '4강 2경기 (HLE vs DK)' },
            { img: ctx + '/img/banner4.jpg', text: 'T1 월드 챔피언십 우승 기념' }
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