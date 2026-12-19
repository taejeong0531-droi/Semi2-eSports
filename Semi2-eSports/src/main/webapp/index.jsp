<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 현재 로그인 상태 및 권한 확인
    String memberId   = (String) session.getAttribute("memberId");
    String nickname   = (String) session.getAttribute("nickname");
    String role       = (String) session.getAttribute("role");
    String loginError = (String) request.getAttribute("loginError");

    boolean isLogin = (memberId != null);
    boolean isAdmin = "ADMIN".equals(role);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/css.jsp">
</head>
<body>

    <div class="game-screen">
        <div class="overlay"></div>

        <!-- 1. 왼쪽 상단: 인라인 로그인 / 로그인 정보 -->
        <div class="ui-box login-area">
            <% if (!isLogin) { %>
                <form class="login-form" action="login.jsp" method="post">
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
                    <a href="logout.jsp">로그아웃</a>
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
            <a href="matchList.jsp">예매확인</a>
            <a href="bbsList.jsp">공지사항</a>
        </div>

        <!-- 3. 왼쪽 메뉴 -->
        <div class="ui-box menu-area">
            <a href="matchList.jsp">대회 / 경기 일정</a>
            <a href="teamList.jsp">팀 / 순위표</a>
            <a href="seatReserve.jsp">관람석 예매</a>
            <a href="bbsList.jsp">커뮤니티 게시판</a>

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