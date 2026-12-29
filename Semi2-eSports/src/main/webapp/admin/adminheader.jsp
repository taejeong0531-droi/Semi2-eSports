<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%
    String adminCtx = request.getContextPath();
    String currentUri = request.getRequestURI();
%>
<link rel="stylesheet" type="text/css" href="<%= adminCtx %>/css/admin.css">
<style>
    .admin-header-wrap .header {
        background-color: #161a24;
        border: 1px solid #c8aa6e;
        padding: 16px 20px;
        margin-top: 16px;
        text-align: center;
        box-sizing: border-box;
    }
    .admin-header-wrap .header h1 {
        margin: 0 0 8px 0;
        font-size: 22px;
        font-weight: 700;
        color: #f0e6d2;
    }
    .admin-header-wrap .badge {
        display: inline-block;
        background-color: #e2012d;
        color: #ffffff;
        font-size: 12px;
        font-weight: 700;
        padding: 2px 6px;
        margin-right: 8px;
        vertical-align: middle;
    }
    .admin-header-wrap .header a {
        color: #9ec5ff;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-header-wrap .header a:hover {
        text-decoration: underline;
    }
    .admin-header-wrap .box {
        background-color: #161a24;
        border: 1px solid #2b303c;
        padding: 18px 20px;
        margin-top: 12px;
        margin-bottom: 16px;
        box-sizing: border-box;
    }
    .admin-header-wrap .box h2 {
        margin: 0 0 14px 0;
        font-size: 16px;
        font-weight: 700;
        color: #c8aa6e;
    }
    .admin-header-wrap .menu-btn {
        display: inline-block;
        padding: 10px 18px;
        margin-right: 8px;
        margin-bottom: 6px;
        background-color: #232836;
        border: 1px solid #3c4354;
        color: #d8dee9;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-header-wrap .menu-btn:hover,
    .admin-header-wrap .menu-btn.is-active {
        background-color: #2e3548;
        border-color: #c8aa6e;
        color: #ffffff;
    }
    .admin-header-wrap input,
    .admin-header-wrap select,
    .admin-header-wrap button {
        background: #121c24;
        color: #eef3f0;
        border: 1px solid #354854;
        border-radius: 6px;
        padding: 5px 8px;
        max-width: 100%;
    }
    .admin-header-wrap input[type="submit"],
    .admin-header-wrap input[type="button"] {
        background: #1b2b1e;
        border-color: #b6ff2c;
        color: #d9ff7a;
        font-weight: 700;
        cursor: pointer;
    }
    .admin-header-wrap a {
        color: #9ec5ff;
    }
</style>

<div class="admin-header-wrap">
    <div class="header">
        <h1><span class="badge">ADMIN</span>Semi2 eSports 관리자 페이지</h1>
        <a href="<%= adminCtx %>/index.jsp">[ 메인 화면 ]</a>
        <a href="<%= adminCtx %>/game/MatchSchedule.jsp" ">[ 경기 일정 ]</a>
        <a href="<%= adminCtx %>/ranking/ranking.jsp" ">[ 랭킹 ]</a>
        <a href="<%= adminCtx %>/seat/matchSelect.jsp" ">[ 좌석 예매 ]</a>
        <a href="<%= adminCtx %>/board/boardList.jsp" ">[ 커뮤니티 ]</a>
    </div>

    <div class="box">
        <h2>관리 메뉴</h2>
        <a href="<%= adminCtx %>/admin/member/memberManage.jsp"
           class="menu-btn <%= currentUri.contains("/member/") ? "is-active" : "" %>">사용자 관리</a>
        <a href="<%= adminCtx %>/admin/match/Match.jsp"
           class="menu-btn <%= currentUri.contains("/match/") ? "is-active" : "" %>">경기 일정 관리</a>
        <a href="<%= adminCtx %>/admin/player/PlayerAdd.jsp"
           class="menu-btn <%= currentUri.contains("/player/") ? "is-active" : "" %>">팀 관리</a>
        <a href="<%= adminCtx %>/admin/ranking/RankingAdd.jsp"
           class="menu-btn <%= currentUri.contains("/ranking/") ? "is-active" : "" %>">랭킹 관리</a>
        <a href="<%= adminCtx %>/admin/seat/seatManage.jsp"
           class="menu-btn <%= currentUri.contains("/seat/") ? "is-active" : "" %>">좌석 예매 현황 &amp; 수정</a>
        <a href="<%= adminCtx %>/admin/board/boardManage.jsp"
           class="menu-btn <%= currentUri.contains("/board/") ? "is-active" : "" %>">커뮤니티 관리</a>
    </div>
</div>