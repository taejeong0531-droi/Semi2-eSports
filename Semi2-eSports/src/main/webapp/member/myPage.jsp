<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.member.memberDAO" %>
<%
    // index.jsp와 동일한 세션 키 이름 사용
    String memberId = (String) session.getAttribute("memberId");
    String nickname = (String) session.getAttribute("nickname");
    String role     = (String) session.getAttribute("role");

    // 비로그인 상태면 로그인 페이지로 이동
    if (memberId == null) {
%>
        <script>
            alert("로그인이 필요한 페이지입니다.");
            location.href = "login.jsp";
        </script>
<%
        return;
    }

    if (nickname == null) nickname = memberId;
    if (role == null) role = "USER";

    // 변수명 충돌 방지용 member_id
    String member_id = memberId;
    List myReservations = Collections.emptyList();
    try {
        memberDAO mDao = new memberDAO();
        List fetched = mDao.getMyReservations(member_id);
        if (fetched != null) {
            myReservations = fetched;
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 마이페이지</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/All.css">

<style>
    .profile-box {
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 20px;
    }
    .profile-info {
        display: flex;
        align-items: center;
        gap: 18px;
    }
    .profile-avatar {
        width: 64px;
        height: 64px;
        border-radius: 50%;
        background-color: #1a2233;
        border: 2px solid #c8aa6e;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        font-weight: bold;
        color: #c8aa6e;
    }
    .profile-name {
        font-size: 20px;
        font-weight: bold;
        color: #f0e6d2;
        display: flex;
        align-items: center;
        gap: 8px;
    }
    .profile-id {
        font-size: 13px;
        color: #8892a4;
        margin-top: 4px;
    }
    .profile-actions {
        display: flex;
        gap: 8px;
    }
</style>
</head>
<body>

    <header class="common-header">
        <a href="../index.jsp" class="logo">Semi2 eSports</a>
        <nav class="nav">
            <a href="/Semi2-eSports/index.jsp">홈으로</a>
            <a href="/Semi2-eSports/game/MatchSchedule.jsp">경기일정</a>
            <a href="/Semi2-eSports/seat/seatReserve.jsp">좌석예매</a>
            <a href="../board/boardList.jsp">공지사항</a>
            <a href="/Semi2-eSports/member/myPage.jsp" style="color: #c8aa6e;">마이페이지</a>
        </nav>
    </header>

    <main class="container">
        <h1 class="page-title">마이페이지</h1>

        <!-- 1. 내 정보 카드 -->
        <section class="card profile-box mb-20">
            <div class="profile-info">
                <div class="profile-avatar">
                    <%= nickname.substring(0, 1) %>
                </div>
                <div>
                    <div class="profile-name">
                        <%= nickname %>님
                        <% if ("ADMIN".equalsIgnoreCase(role)) { %>
                            <span class="badge badge-admin">ADMIN</span>
                        <% } else { %>
                            <span class="badge badge-gold">USER</span>
                        <% } %>
                    </div>
                    <div class="profile-id">아이디: <%= memberId %></div>
                </div>
            </div>
            <div class="profile-actions">
                <a href="memberEdit.jsp" class="btn btn-secondary btn-sm">정보 수정</a>
                <a href="/Semi2-eSports/member/logout.jsp" class="btn btn-danger btn-sm">로그아웃</a>
            </div>
        </section>

        <!-- 2. 내 좌석 예매 내역 -->
        <section class="mb-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내 좌석 예매 내역</h2>
                <a href="/Semi2-eSports/seat/matchSelect.jsp" class="btn btn-blue btn-sm">새 예매하기</a>
            </div>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 10%;">번호</th>
                        <th style="width: 30%;">경기명</th>
                        <th style="width: 18%;">경기 일시</th>
                        <th style="width: 14%;">좌석</th>
                        <th style="width: 14%;">상태</th>
                        <th style="width: 14%;">관리</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (myReservations == null || myReservations.isEmpty()) { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 20px; color: #8892a4;">
                                예매한 좌석 내역이 없습니다.
                            </td>
                        </tr>
                    <% } else {
                        for (int i = 0; i < myReservations.size(); i++) {
                            Map res = (Map) myReservations.get(i);
                            Object resIdx = res.get("RES_IDX");
                            Object roundName = res.get("ROUND_NAME");
                            Object matchDateObj = res.get("MATCH_DATE");
                            String matchDateStr = (matchDateObj instanceof java.util.Date)
                                ? sdf.format((java.util.Date) matchDateObj)
                                : "-";
                            Object seatCode = res.get("SEAT_CODE");
                            Object status = res.get("STATUS");
                    %>
                        <tr>
                            <td><%= resIdx %></td>
                            <td><%= roundName != null ? roundName : ("경기 #" + res.get("MATCH_IDX")) %></td>
                            <td><%= matchDateStr %></td>
                            <td><%= seatCode != null ? seatCode : res.get("SEAT_IDX") %></td>
                            <td><span class="badge badge-blue"><%= status != null ? status : "예매완료" %></span></td>
                            <td>
                                <button type="button" class="btn btn-danger btn-sm"
                                        onclick="if(confirm('예매를 취소하시겠습니까?')) location.href='reserveCancel.jsp?idx=<%= resIdx %>';">
                                    취소
                                </button>
                            </td>
                        </tr>
                    <%  }
                       } %>
                </tbody>
            </table>
        </section>

        <!-- 3. 내가 작성한 게시글 -->
        <section class="mt-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내가 작성한 게시글</h2>
                <a href="/Semi2-eSports/board/boardWrite.jsp" class="btn btn-primary btn-sm">글쓰기</a>
            </div>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 10%;">번호</th>
                        <th style="width: 55%;">제목</th>
                        <th style="width: 20%;">작성일</th>
                        <th style="width: 15%;">조회수</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>12</td>
                        <td class="text-left"><a href="bbsView.jsp?idx=12"></a></td>
                        <td>2026-12-19</td>
                        <td>42</td>
                    </tr>
                </tbody>
            </table>
        </section>
    </main>

    <%@include file="../footer.jsp" %>

</body>
</html>