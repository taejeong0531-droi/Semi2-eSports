<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<div class="header">
    <h1><span class="badge">ADMIN</span>Semi2 eSports 관리자 페이지</h1>
    <a href="<%= request.getContextPath() %>/index.jsp">[ 메인 화면으로 돌아가기 ]</a>
</div>

<div class="box">
    <h2>관리 메뉴</h2>
    <a href="/Semi2-eSports/admin/member/memberManage.jsp" class="menu-btn">사용자 관리</a>
    <a href="/Semi2-eSports/admin/match/Match.jsp" class="menu-btn">경기 일정 관리</a>
    <a href="/Semi2-eSports/admin/player/PlayerAdd.jsp" class="menu-btn">팀관리</a>
    <a href="/Semi2-eSports/admin/seat/seatManage.jsp" class="menu-btn">좌석 예매 현황 &amp; 수정</a>
    <a href="/Semi2-eSports/admin/board/boardManage.jsp" class="menu-btn">커뮤니티 관리</a>
</div>
