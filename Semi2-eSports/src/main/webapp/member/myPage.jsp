<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder" %>
<%
    String ctx = request.getContextPath();

    // index.jsp와 동일한 세션 키 이름 사용
    String memberId = (String) session.getAttribute("memberId");
    String nickname = (String) session.getAttribute("nickname");
    String role     = (String) session.getAttribute("role");

    // 비로그인 상태면 현재 주소를 redirect로 넘겨 로그인 페이지로 이동
    if (memberId == null || memberId.trim().isEmpty()) {
        String currentUri = request.getRequestURI();
        String query = request.getQueryString();
        String returnUrl = (query != null && !query.isEmpty()) ? currentUri + "?" + query : currentUri;
        String loginRedirectUrl = ctx + "/member/login.jsp?redirect=" + URLEncoder.encode(returnUrl, "UTF-8");
%>
        <script>
            alert("로그인이 필요한 페이지입니다.");
            location.href = "<%= loginRedirectUrl %>";
        </script>
<%
        return;
    }

    if (nickname == null || nickname.trim().isEmpty()) nickname = memberId;
    if (role == null || role.trim().isEmpty()) role = "USER";
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 마이페이지</title>
<<<<<<< Updated upstream
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
=======
<link rel="stylesheet" href="<%= ctx %>/css/Allcss.jsp">

>>>>>>> Stashed changes
<style>
    .mypage-shell {
        width: calc(100% - 32px);
        max-width: 1200px;
        margin: 16px auto 0;
    }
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

<<<<<<< Updated upstream
    <header class="common-header">
        <a href="index.jsp" class="logo">Semi2 eSports</a>
        <nav class="nav">
            <a href="index.jsp">홈으로</a>
            <a href="matchList.jsp">경기일정</a>
            <a href="seatReserve.jsp">좌석예매</a>
            <a href="bbsList.jsp">공지사항</a>
            <a href="myPage.jsp" style="color: #c8aa6e;">마이페이지</a>
        </nav>
    </header>
=======
    <jsp:include page="/duoheader.jsp" />
>>>>>>> Stashed changes

    <main class="container mypage-shell">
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
<<<<<<< Updated upstream
                <a href="logout.jsp" class="btn btn-danger btn-sm">로그아웃</a>
=======
                <a href="<%= ctx %>/member/logout.jsp" class="btn btn-danger btn-sm">로그아웃</a>
>>>>>>> Stashed changes
            </div>
        </section>

        <!-- 2. 내 좌석 예매 내역 -->
        <section class="mb-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내 좌석 예매 내역</h2>
                <a href="<%= ctx %>/seat/seatManage.jsp" class="btn btn-blue btn-sm">새 예매하기</a>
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
                    <tr>
                        <td>1</td>
                        <td class="text-left">T1 vs GEN (결승전)</td>
                        <td>2026-12-28 17:00</td>
                        <td>A열 12번</td>
                        <td><span class="badge badge-blue">예매완료</span></td>
                        <td>
                            <button type="button" class="btn btn-danger btn-sm" onclick="if(confirm('예매를 취소하시겠습니까?')) location.href='reserveCancel.jsp?idx=1';">취소</button>
                        </td>
                    </tr>
                </tbody>
            </table>
        </section>

        <!-- 3. 내가 작성한 게시글 -->
        <section class="mt-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내가 작성한 게시글</h2>
<<<<<<< Updated upstream
                <a href="bbsWrite.jsp" class="btn btn-primary btn-sm">글쓰기</a>
=======
                <a href="<%= ctx %>/board/boardWrite.jsp" class="btn btn-primary btn-sm">글쓰기</a>
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
                        <td class="text-left"><a href="bbsView.jsp?idx=12">결승전 직관 후기 남깁니다!</a></td>
=======
                        <td class="text-left"><a href="<%= ctx %>/board/boardContent.jsp?boardIdx=12"></a></td>
>>>>>>> Stashed changes
                        <td>2026-12-19</td>
                        <td>42</td>
                    </tr>
                </tbody>
            </table>
        </section>
    </main>

    <jsp:include page="/duofooter.jsp" />

</body>
</html>