<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();

    // login_ok.jsp에서 저장하는 세션 키 이름과 동일하게 맞추세요
    String memberId = (String) session.getAttribute("memberId");
    String nickname = (String) session.getAttribute("nickname");
    String role     = (String) session.getAttribute("role");

    boolean isLogin = (memberId != null);
    boolean isAdmin = "ADMIN".equals(role);

    String errorType = request.getParameter("error");
    String loginError = null;
    if ("invalid".equals(errorType)) {
        loginError = "아이디 또는 비밀번호가 일치하지 않습니다.";
    } else if ("db".equals(errorType)) {
        loginError = (String) session.getAttribute("loginErrorMsg");
        session.removeAttribute("loginErrorMsg");
    }
%>

<header class="site-header">
    <!-- 1. 왼쪽 상단: 인라인 로그인 / 로그인 정보 -->
    <div class="ui-box login-area">
        <% if (!isLogin) { %>
            <form class="login-form" action="<%= ctx %>/login_ok.jsp" method="post">
                <input type="text" name="userid" placeholder="아이디" required>
                <input type="password" name="userpwd" placeholder="비밀번호" required>
                <button type="submit">로그인</button>
                <span>|</span>
                <a href="<%= ctx %>/memberJoin.jsp">회원가입</a>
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
                <a href="<%= ctx %>/logout.jsp">로그아웃</a>
            </div>
        <% } %>
    </div>

    <!-- 2. 오른쪽 상단: 마이페이지 / 관리자 링크 -->
    <div class="ui-box mypage-area">
        <% if (isLogin) { %>
            <a href="<%= ctx %>/myPage.jsp">마이페이지</a>
        <% } %>
        <% if (isAdmin) { %>
            <a href="<%= ctx %>/admin/admin.jsp" class="admin-link">관리자 페이지</a>
        <% } %>
        <a href="<%= ctx %>/schedule.jsp">경기일정</a>
        <a href="<%= ctx %>/bbsList.jsp">공지사항</a>
    </div>

    <!-- 3. 메뉴 -->
    <nav class="ui-box menu-area">
        <a href="<%= ctx %>/schedule.jsp">대회 / 경기 일정</a>
        <a href="<%= ctx %>/teamList.jsp">팀 / 순위표</a>
        <a href="<%= ctx %>/seatReserve.jsp">관람석 예매</a>
        <a href="<%= ctx %>/bbsList.jsp">커뮤니티 게시판</a>
    </nav>
</header>