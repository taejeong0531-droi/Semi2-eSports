<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import = "java.util.*" %>
<%@ page import = "com.project2.team.*" %>
<%@ page import = "com.project2.matchresult.*" %>
<%@ page import = "com.project2.ranking.*" %>
<%
	MatchResultDAO dao = new MatchResultDAO();
	int lolGameIdx = 1;
	int valGameIdx = 2;
	
	ArrayList<RankingDTO> lollist = dao.getRankingByGame(lolGameIdx);
	ArrayList<RankingDTO> vallist = dao.getRankingByGame(valGameIdx);
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>

<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
</head>
<style>
    body {
	max-width: 1200px;   /* 창이 좁으면 같이 줄어듦 */
	margin: 10px auto;
	background: #0b101b;
	color: #eef2f7;
	}
    /* 상단 메뉴가 항상 헤더 박스 안에 들어가게 함 (여백을 너비에 포함, 좁으면 줄바꿈) */
    .site-header, .site-header .header-inner { box-sizing: border-box; }
    .site-header .header-left, .site-header .header-right { min-width: 0; }
    .site-header .header-right { justify-content: flex-end; }
    .site-header .member-badge { overflow-wrap: anywhere; }
    .banner {
        background-color: #1c221d;
        padding: 20px;
        border-radius: 10px;
        margin-bottom: 25px;
    }
    .lime { color: #d4f82e; }
    
    table {
        width: 100%;
        border-collapse: collapse; /* 테두리 한 줄로 합치기 */
        background-color: #1a1d24;
        margin-bottom: 30px;
    }
    th, td {
        padding: 12px;
        border-bottom: 1px solid #2c313c;
        text-align: center;
    }
    .team-name {
        text-align: left;
    }
    a {
        color: white;
        text-decoration: none; /* 링크 밑줄 제거 */
        font-weight: bold;
    }
    a:hover {
        color: #d4f82e;
    }

    /* 게임별 구분 */
    .game-title {
        margin: 40px 0 14px;
        padding-left: 12px;
        border-left: 4px solid;
    }
    .game-title.lol { border-color: #d4f82e; }
    .game-title.val { border-color: #ff4655; }
    /* 두 표의 칸 너비를 같게 */
    th:first-child { width: 15%; }
    th:last-child { width: 20%; }
</style>
<body>
<%@include file="../duoheader.jsp" %>
    <h2>1팀 / KR</h2>
    <div class="banner">
        <p class="lime">KOREA ESPORTS Ranking</p>
        <h1>POWER RANKINGS</h1>
        <hr>
    </div>

    <!-- 01 / 리그오브레전드 -->
    <h3 class="game-title lol">01 / LCK - 리그 오브 레전드</h3>
    <table>
        <tr>
            <th>순위</th>
            <th class="team-name">팀</th>
            <th>점수</th>
            
        </tr>
        <%
            if (lollist == null || lollist.isEmpty()) {
        %>
        <tr>
            <td colspan="3">랭킹 데이터가 없습니다.</td>
        </tr>
        <%
            } else {
                for (RankingDTO dto : lollist) {
                    String rankStr = String.format("%d", dto.getRank());
                    String logo = dto.getTeamLogo();
        %>
        <tr>
            <td><%= rankStr %></td>
            <td class="team-name">
                <% if (logo != null && !logo.trim().isEmpty()) { %>
                <img src="<%= logo %>" width="28" height="26" style="vertical-align: middle;">&nbsp;
                <% } %>
                <a href="../team/team_detail.jsp?team_idx=<%= dto.getTeamIdx() %>"><%= dto.getTeamName() %></a>
            </td>
            <td><%= dto.getPoints() %></td>
           
        </tr>
        <%
                }
            }
        %>
    </table>

    <!-- 02 / 발로란트 -->
    <h3 class="game-title val">02 / VALORANT Challengers Korea - 발로란트</h3>
    <table>
        <tr>
            <th>순위</th>
            <th class="team-name">팀</th>
            <th>점수</th>
            
        </tr>
        <%
            if (vallist == null || vallist.isEmpty()) {
        %>
        <tr>
            <td colspan="3">랭킹 데이터가 없습니다.</td>
        </tr>
        <%
            } else {
                for (RankingDTO dto : vallist) {
                    String rankStr = String.format("%d", dto.getRank());
                    String logo = dto.getTeamLogo();
        %>
        <tr>
            <td><%= rankStr %></td>
            <td class="team-name">
                <% if (logo != null && !logo.trim().isEmpty()) { %>
                <img src="<%= logo %>" width="28" height="26" style="vertical-align: middle;">&nbsp;
                <% } %>
                <a href="../team/team_detail.jsp?team_idx=<%= dto.getTeamIdx() %>"><%= dto.getTeamName() %></a>
            </td>
            <td><%= dto.getPoints() %></td>
           
        </tr>
        <%
                }
            }
        %>
    </table>
<jsp:include page="/duofooter.jsp" />
</body>
</html>