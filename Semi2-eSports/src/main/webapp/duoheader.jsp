<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
    String headerMemberId = (String) session.getAttribute("memberId");
    String headerNickname = (String) session.getAttribute("nickname");
    String headerRole = (String) session.getAttribute("role");

    boolean headerIsLogin = (headerMemberId != null && !headerMemberId.trim().isEmpty());
    boolean headerIsAdmin = "ADMIN".equalsIgnoreCase(headerRole);
    String headerDisplayName = (headerNickname != null && !headerNickname.trim().isEmpty())
            ? headerNickname.trim()
            : headerMemberId;
%>
<style type="text/css">
/* 헤더 레이아웃 */
.site-header {
    width: calc(100% - 32px);
    max-width: 1200px;
    margin: 24px auto 0;
    background: #101726;
    border: 1px solid #2b3a55;
    border-radius: 12px;
}
.site-header .header-inner {
    width: 100%;
    min-height: 58px;
    padding: 8px 24px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
}
.site-header .header-left,
.site-header .header-right,
.site-header nav {
    display: flex;
    align-items: center;
}
.site-header .header-left { gap: 20px; flex-wrap: wrap; }
.site-header .header-right { gap: 14px; flex-wrap: wrap; }
.site-header nav { gap: 16px; flex-wrap: wrap; }

/* 드롭다운 및 헤더 링크 */
.site-header .nav-dropdown { position: relative; }
.site-header a,
.site-header a:link,
.site-header a:visited,
.site-header .nav-link,
.site-header .dropdown-menu a,
.site-header .header-right a {
    white-space: nowrap;
    text-decoration: none;
    color: #eef2f7;
}
.site-header .dropdown-menu {
    display: none;
    position: absolute;
    top: 100%;
    left: 0;
    min-width: 140px;
    margin: 4px 0 0;
    padding: 6px 0;
    list-style: none;
    background: #141e30;
    border: 1px solid #2b3a55;
    border-radius: 8px;
    z-index: 50;
}
.site-header .nav-dropdown:hover .dropdown-menu,
.site-header .nav-dropdown:focus-within .dropdown-menu { display: block; }
.site-header .dropdown-menu a {
    display: block;
    padding: 8px 14px;
}
.site-header .dropdown-menu a:hover,
.site-header nav a:hover,
.site-header .header-right a:hover { color: #c8aa6e; }

/* 회원 정보 / 버튼 */
.site-header .member-badge {
    padding: 4px 10px;
    border-radius: 999px;
    background: rgba(200, 170, 110, 0.14);
    border: 1px solid rgba(200, 170, 110, 0.45);
    font-size: 13px;
    font-weight: 600;
}
.site-header .admin-pill {
    padding: 2px 6px;
    margin-left: 6px;
    border-radius: 4px;
    background: #dc2626;
    color: #fff;
    font-size: 11px;
    font-weight: 700;
}
.site-header .header-meta {
    font-size: 12px;
    color: #94a3b8;
}
</style>

<header class="site-header">
    <div class="header-inner">
        <div class="header-left">
            <nav>
                <a href="<%= ctx %>/index.jsp">Semi2_eSports</a>
                <div class="nav-dropdown">
                    <a href="<%= ctx %>/game/MatchSchedule.jsp" class="nav-link">경기일정 &#9662;</a>
                    <ul class="dropdown-menu">
                        <li><a href="<%= ctx %>/game/MatchSchedule.jsp?game=lol">LoL</a></li>
                        <li><a href="<%= ctx %>/game/MatchSchedule.jsp?game=val">발로란트</a></li>
                        <li><a href="<%= ctx %>/game/MatchSchedule.jsp?game=ow">오버워치</a></li>
                    </ul>
                </div>
                <a href="<%= ctx %>/ranking/ranking.jsp">랭킹</a>
                <a href="#">리그</a>
                <a href="#">팀/선수</a>
                <a href="<%= ctx %>/seat/seatSelect.jsp">예매하기</a>
                <a href="<%= ctx %>/board/boardList.jsp">커뮤니티</a>
            </nav>
        </div>

        <div class="header-right">
            <% if (headerIsLogin) { %>
                <span class="member-badge">
                    <%= headerDisplayName %>님
                    <% if (headerIsAdmin) { %><span class="admin-pill">ADMIN</span><% } %>
                </span>
                <a href="<%= ctx %>/member/myPage.jsp">마이페이지</a>
                <% if (headerIsAdmin) { %>
                    <a href="<%= ctx %>/admin/matches/admin.jsp">관리자</a>
                <% } %>
                <a href="<%= ctx %>/member/logout.jsp">로그아웃</a>
            <% } else { %>
                <a href="<%= ctx %>/member/login.jsp">로그인</a>
                <a href="<%= ctx %>/member/memberJoin.jsp">회원가입</a>
            <% } %>
        </div>
    </div>
</header>