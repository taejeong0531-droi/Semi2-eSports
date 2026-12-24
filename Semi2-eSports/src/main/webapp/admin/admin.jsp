<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map" %>
<%@ page import="com.project2.member.memberDAO" %>
<%
    String ctx = request.getContextPath();
    String memberId = (String) session.getAttribute("memberId");
    if (memberId == null) {
        memberId = (String) session.getAttribute("userId");
    }
    String role = (String) session.getAttribute("role");

    if (memberId == null || !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(ctx + "/index.jsp");
        return;
    }

    memberDAO memberDao = new memberDAO();
    List memberList = memberDao.getAllMembers();
%>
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
        <a href="<%= ctx %>/index.jsp">[ 메인 화면으로 돌아가기 ]</a>
    </div>

    <div class="box">
        <h2>관리 메뉴</h2>
        <a href="<%= ctx %>/member/memberManage.jsp" class="menu-btn">회원 관리 (추가/수정/삭제)</a>
        <a href="<%= ctx %>/admin/match/Match.jsp" class="menu-btn">대회 / 경기 관리</a>
        <a href="teamEquipManage.jsp" class="menu-btn">팀관리</a>
        <a href="<%= ctx %>/seat/seatManage.jsp" class="menu-btn">좌석 예매 현황 & 수정</a>
        <a href="<%= ctx %>/admin/board/boardManage.jsp" class="menu-btn">커뮤니티 관리</a>
    </div>

    <div class="box">
        <h2>회원 목록 (총 <%= memberList != null ? memberList.size() : 0 %>명)</h2>
        <table>
            <tr>
                <th>번호</th>
                <th>아이디</th>
                <th>이름</th>
                <th>닉네임</th>
                <th>권한</th>
            </tr>
            <%
                if (memberList == null || memberList.isEmpty()) {
            %>
            <tr>
                <td colspan="5">가입된 회원이 없습니다.</td>
            </tr>
            <%
                } else {
                    for (int i = 0; i < memberList.size(); i++) {
                        Object rowObj = memberList.get(i);
                        if (!(rowObj instanceof Map)) continue;
                        @SuppressWarnings("unchecked")
                        Map<String, Object> m = (Map<String, Object>) rowObj;

                        Object userId = m.get("USER_ID");
                        Object userName = m.get("USER_NAME");
                        Object nickname = m.get("NICKNAME");
                        if (nickname == null) nickname = userName;
                        Object userRole = m.get("ROLE");
            %>
            <tr>
                <td><%= m.get("MEMBER_IDX") %></td>
                <td><%= userId != null ? userId : "-" %></td>
                <td><%= userName != null ? userName : "-" %></td>
                <td><%= nickname != null ? nickname : "-" %></td>
                <td><%= userRole != null ? userRole : "USER" %></td>
            </tr>
            <%
                    }
                }
            %>
        </table>
    </div>

</body>
</html>