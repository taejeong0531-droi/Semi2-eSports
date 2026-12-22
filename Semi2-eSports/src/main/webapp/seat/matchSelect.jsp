<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.project2.seat.seatDAO, com.project2.match.MatchDTO" %>
<%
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
<style>
    [hidden] {
        display: none;
    }
    .match-box {
        margin-top: 16px;
    }
</style>
</head>
<body>

    <!-- 1. 게임 선택 폼 (seat/matchSelect.jsp 경로 유지) -->
    <form method="get" action="<%= request.getContextPath() %>/seat/matchSelect.jsp">
        <label for="game">게임 선택</label>
        <select id="game" name="game" onchange="this.form.submit()">
            <option value="" <%= !isGameSelected ? "selected" : "" %>>-- 게임을 선택하세요 --</option>
            <option value="1" <%= "1".equals(game_idx) ? "selected" : "" %>>롤</option>
            <option value="2" <%= "2".equals(game_idx) ? "selected" : "" %>>발로란트</option>
        </select>
    </form>

<!-- 2. 경기 일정 선택 폼 (DB 조회 결과 동적 출력) -->
    <div class="match-box" <%= !isGameSelected ? "hidden" : "" %>>
        <form method="get" action="<%= request.getContextPath() %>/seat/seatSelect">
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

</body>
</html>