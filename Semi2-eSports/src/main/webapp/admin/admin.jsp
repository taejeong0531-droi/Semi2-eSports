<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 관리자 페이지</title>
<style>
    /* 1. 전체 화면 기본 */
    body {
        width: 960px;
        margin: 0 auto;
        font-family: '맑은 고딕';
        background-color: #0b0e14;
        color: white;
    }

    a {
        color: white;
        text-decoration: none;
    }

    /* 2. 상단 헤더 */
    .header {
        background-color: #161a24;
        border: 1px solid #c8aa6e;
        padding: 15px 20px;
        margin-top: 20px;
        text-align: center;
    }

    .header h1 {
        margin: 0 0 10px 0;
        font-size: 22px;
        color: #f0e6d2;
    }

    .badge {
        background-color: #e2012d;
        color: white;
        font-size: 12px;
        padding: 2px 6px;
        margin-right: 8px;
    }

    /* 3. 박스 공통 */
    .box {
        background-color: #161a24;
        border: 1px solid #333;
        padding: 20px;
        margin-top: 15px;
    }

    .box h2 {
        margin: 0 0 15px 0;
        font-size: 17px;
        color: #c8aa6e;
    }

    /* 4. 관리 메뉴 버튼 */
    .menu-btn {
        display: inline-block;
        padding: 10px 16px;
        margin-right: 8px;
        background-color: #232a3a;
        border: 1px solid #555;
        font-size: 14px;
    }

    .menu-btn:hover {
        background-color: #2e374d;
        border-color: #c8aa6e;
    }

    /* 5. 회원 목록 표 */
    table {
        width: 100%;
        border-collapse: collapse;
        font-size: 14px;
    }

    th, td {
        border: 1px solid #444;
        padding: 10px;
        text-align: center;
    }

    th {
        background-color: #232a3a;
        color: #f0e6d2;
    }
</style>
</head>
<body>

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