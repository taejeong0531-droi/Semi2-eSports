<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();

    String gameName = request.getParameter("gameName");
    String matchTitle = request.getParameter("matchTitle");
    String seatList = request.getParameter("seats");
    String memberName = (String) session.getAttribute("nickname");

    String sessionGame = (String) session.getAttribute("lastGameName");
    if (gameName == null || gameName.trim().isEmpty()
            || "eSports".equalsIgnoreCase(gameName.trim())
            || "롤".equals(gameName.trim())) {
        gameName = (sessionGame != null && !sessionGame.trim().isEmpty()) ? sessionGame : "리그 오브 레전드";
    }

    String sessionMatch = (String) session.getAttribute("lastMatchTitle");
    if (matchTitle == null || matchTitle.trim().isEmpty() || matchTitle.indexOf('\uFFFD') >= 0) {
        matchTitle = (sessionMatch != null && !sessionMatch.trim().isEmpty()) ? sessionMatch : "-";
    }

    if (seatList == null || seatList.trim().isEmpty()) seatList = "-";
    if (memberName == null || memberName.trim().isEmpty()) memberName = (String) session.getAttribute("memberId");
    if (memberName == null || memberName.trim().isEmpty()) memberName = "회원";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>예매 완료 - Semi2_eSports</title>
<style>
    * {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
    }

    body {
        min-height: 100vh;
        display: flex;
        flex-direction: column;
        justify-content: center;
        align-items: center;
        background-color: #0b0e14;
        background-image: radial-gradient(circle at 50% 0%, #1a2130 0%, #0b0e14 65%);
        color: #f1f5f9;
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Malgun Gothic", sans-serif;
        padding: 24px;
    }

    .success-wrapper {
        width: 100%;
        max-width: 460px;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 24px;
    }

    .success-card {
        width: 100%;
        background-color: #121722;
        border: 1px solid #2b3446;
        border-radius: 16px;
        padding: 40px 36px;
        box-shadow: 0 20px 45px rgba(0, 0, 0, 0.55);
    }

    .success-title {
        font-size: 26px;
        font-weight: 800;
        color: #e6c88a;
        margin-bottom: 24px;
        letter-spacing: -0.5px;
    }

    .info-list {
        display: flex;
        flex-direction: column;
        gap: 14px;
        padding: 18px 0;
        border-top: 1px solid #252e40;
        border-bottom: 1px solid #252e40;
        margin-bottom: 22px;
        font-size: 15px;
        line-height: 1.6;
    }

    .info-row {
        display: flex;
        flex-direction: column;
        gap: 2px;
    }

    .info-label {
        font-size: 13px;
        color: #94a3b8;
    }

    .info-value {
        font-size: 16px;
        font-weight: 600;
        color: #f8fafc;
        word-break: keep-all;
    }

    .info-value.highlight {
        color: #38bdf8;
    }

    .success-desc {
        font-size: 15px;
        color: #cbd5e1;
        line-height: 1.5;
    }

    .confirm-btn {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        min-width: 120px;
        padding: 12px 32px;
        background-color: #1a2130;
        color: #e6c88a;
        border: 1px solid #c8a86b;
        border-radius: 10px;
        font-size: 15px;
        font-weight: 700;
        text-decoration: none;
        cursor: pointer;
        transition: background-color 0.2s ease, color 0.2s ease, transform 0.1s ease;
    }

    .confirm-btn:hover {
        background-color: #c8a86b;
        color: #0b0e14;
    }

    .confirm-btn:active {
        transform: scale(0.98);
    }
</style>
</head>
<body>
    <div class="success-wrapper">
        <div class="success-card">
            <h1 class="success-title">예매 완료!!</h1>

            <div class="info-list">
                <div class="info-row">
                    <span class="info-label">게임 종목</span>
                    <span class="info-value"><%= gameName %></span>
                </div>
                <div class="info-row">
                    <span class="info-label">경기 일정</span>
                    <span class="info-value"><%= matchTitle %></span>
                </div>
                <div class="info-row">
                    <span class="info-label">선택 좌석</span>
                    <span class="info-value highlight"><%= seatList %></span>
                </div>
                <div class="info-row">
                    <span class="info-label">예매자명</span>
                    <span class="info-value"><%= memberName %></span>
                </div>
            </div>

            <p class="success-desc">성공적으로 예매가 완료되었습니다.</p>
        </div>

        <a href="<%= ctx %>/index.jsp" class="confirm-btn">확인</a>
    </div>
</body>
</html>