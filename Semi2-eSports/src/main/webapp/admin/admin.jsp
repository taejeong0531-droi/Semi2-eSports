<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 관리자 페이지</title>
<link rel="stylesheet" type="text/css" href="../css/admin.css">

</head>
<body>
<%@include file="adminheader.jsp" %>
    <div class="header">
        <h1><span class="badge">ADMIN</span>Semi2 eSports 관리자 페이지</h1>
       <a href="<%= request.getContextPath() %>/index.jsp">[ 메인 화면으로 돌아가기 ]</a>
    </div>

    <div class="box">
        <h2>관리 메뉴</h2>
        <a href="/Semi2-eSports/admin/match/Match.jsp" class="menu-btn">대회 / 경기 관리</a>
        <a href="/Semi2-eSports/admin/player/PlayerAdd.jsp" class="menu-btn">팀 관리</a>
        <a href="/Semi2-eSports/admin/ranking/RankingAdd.jsp" class="menu-btn">랭킹 관리</a>
        <a href="/Semi2-eSports/seat/seatManage.jsp" class="menu-btn">좌석 예매 현황 & 수정</a>
        <a href="/Semi2-eSports/admin/board/boardManage.jsp" class="menu-btn">커뮤니티 관리</a>
    </div>
    <div class="box">
        <h2>회원 목록 (임시 데이터)</h2>
        <table>
            <tr>
                <th>아이디</th>
                <th>이름</th>
                <th>닉네임</th>
                <th>권한</th>
            </tr>
            <tr>
                <td>admin</td>
                <td>관리자</td>
                <td>운영자</td>
                <td>ADMIN</td>
            </tr>
            <tr>
                <td>user1</td>
                <td>홍길동</td>
                <td>유저1</td>
                <td>USER</td>
            </tr>
        </table>
    </div>

</body>
</html>