<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.project2.seat.seatDAO, com.project2.match.MatchDTO" %>
<%
    String ctx = request.getContextPath();

    // 게임 선택 파라미터 수신 (최초 진입 시 null -> 경기 일정 영역 숨김)
    String game_idx = request.getParameter("game");
    boolean isGameSelected = ("1".equals(game_idx) || "2".equals(game_idx));
    
    List<MatchDTO> matchList = new ArrayList<>();
    if (isGameSelected) {
        seatDAO dao = new seatDAO();
        matchList = dao.getMatchesByGame(Integer.parseInt(game_idx));
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>경기 선택</title>
<link rel="stylesheet" href="<%= ctx %>/css/seat.css">
<style>
    [hidden] {
        display: none;
    }
    *, *::before, *::after {
        box-sizing: border-box;
    }
    html, body {
        height: 100%;
    }
    body {
        margin: 0;
        font-family: 'Malgun Gothic', sans-serif;
        background: #070a0f;
        color: #e6edf7;
        display: flex;
        flex-direction: column;
        min-height: 100vh;
    }
    /* 남는 세로 공간을 이 영역이 모두 차지해서 duofooter를 바닥으로 밀어냄 */
    .page-main {
        flex: 1 0 auto;
        width: 100%;
    }
    .match-select-wrap {
        width: calc(100% - 32px);
        max-width: 720px;
        margin: 36px auto 64px;
        padding: 24px 28px;
        background: #101726;
        border: 1px solid #2b3a55;
        border-radius: 12px;
        box-shadow: 0 8px 24px rgba(0, 0, 0, 0.35);
    }
    .match-select-wrap label {
        display: inline-block;
        margin-right: 8px;
        font-weight: 700;
        color: #cbd5e1;
    }
    .match-select-wrap select {
        height: 36px;
        padding: 0 10px;
        border-radius: 8px;
        border: 1px solid #2b3a55;
        background: #0f1622;
        color: #eef2f7;
    }
    .match-select-wrap button {
        height: 36px;
        padding: 0 14px;
        margin-left: 6px;
        border-radius: 8px;
        border: 1px solid #c8aa6e;
        background: #141e30;
        color: #c8aa6e;
        font-weight: 700;
        cursor: pointer;
    }
    .match-box {
        margin-top: 16px;
    }
</style>
</head>
<body>
<jsp:include page="/duoheader.jsp" />

<main class="page-main">
    <div class="match-select-wrap">
        <!-- 1. 게임 선택 폼 (seat/matchSelect.jsp 경로 유지) -->
        <form method="get" action="<%= ctx %>/seat/matchSelect.jsp">
            <label for="game">게임 선택</label>
            <select id="game" name="game" onchange="this.form.submit()">
                <option value="" <%= !isGameSelected ? "selected" : "" %>>-- 게임을 선택하세요 --</option>
                <option value="1" <%= "1".equals(game_idx) ? "selected" : "" %>>리그 오브 레전드</option>
                <option value="2" <%= "2".equals(game_idx) ? "selected" : "" %>>발로란트</option>
            </select>
        </form>

        <!-- 2. 경기 일정 선택 폼 (DB 조회 결과 동적 출력) -->
        <div class="match-box" <%= !isGameSelected ? "hidden" : "" %>>
            <form method="get" action="<%= ctx %>/seat/seatSelect">
                <label for="matchId">경기 일정 선택</label>
                <select id="matchId" name="matchId" required>
                    <%
                        if (matchList != null && !matchList.isEmpty()) {
                            for (MatchDTO m : matchList) {
                                String dateText = (m.getMatchDate() != null) ? m.getMatchDate().toString() : "";
                                String label = m.getRoundName() + " (" + m.getTeam1Idx() + " vs " + m.getTeam2Idx() + " / " + dateText + ")";
                    %>
                                <option value="<%= m.getMatchIdx() %>"><%= label %></option>
                    <%
                            }
                        } else if (isGameSelected) {
                    %>
                                <option value="" disabled selected>등록된 경기 일정이 없습니다</option>
                    <%
                        }
                    %>
                </select>
                <button type="submit">좌석 선택</button>
            </form>
        </div>
    </div>
</main>
<jsp:include page="/duofooter.jsp" />
</body>
</html>