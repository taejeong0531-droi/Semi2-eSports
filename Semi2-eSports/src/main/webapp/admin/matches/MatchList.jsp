<%@ page import="java.util.ArrayList" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO" scope="page" />
<%@ page import="com.project2.match.*" %>
<%
	request.setCharacterEncoding("UTF-8");

	String mode = request.getParameter("mode");
	if (mode == null || mode.trim().isEmpty()) {//mode 기본값설정
		mode = "all";
	}

	String searchType = request.getParameter("searchType");
	if (searchType == null || searchType.trim().isEmpty()) {//searchType 기본값설정
		searchType = "MATCH_IDX";
	}

	String searchText = request.getParameter("searchText");
	if (searchText == null) {//searchText 기본값설정
		searchText = "";
	}
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>MatchList.jsp</title>
</head>
<body>
<section>
	<article>
		<fieldset>
			<legend>
				<select onchange="location.href = this.value;">
					<option value="MatchList.jsp?mode=all" <%= "all".equals(mode) ? "selected" : "" %>>전체 목록 보기</option>
					<option value="MatchList.jsp?mode=search" <%= "search".equals(mode) ? "selected" : "" %>>검색 하기</option>
				</select>
			</legend>

			<form name="fm" action="MatchList.jsp" method="get">
				<input type="hidden" name="mode" value="search">
				<table border="1">
					<% if ("search".equals(mode)) { %>
					<tr>
						<td colspan="11">
							<select name="searchType">
								<option value="MATCH_IDX" <%= "MATCH_IDX".equals(searchType) ? "selected" : "" %>>MATCH_IDX</option>
								<option value="GAME_NAME" <%= "GAME_NAME".equals(searchType) ? "selected" : "" %>>GAME_NAME</option>
								<option value="VENUE_NAME" <%= "VENUE_NAME".equals(searchType) ? "selected" : "" %>>VENUE_NAME</option>
								<option value="TEAM1_NAME" <%= "TEAM1_NAME".equals(searchType) ? "selected" : "" %>>TEAM1_NAME</option>
								<option value="TEAM2_NAME" <%= "TEAM2_NAME".equals(searchType) ? "selected" : "" %>>TEAM2_NAME</option>
								<option value="MATCH_DATE" <%= "MATCH_DATE".equals(searchType) ? "selected" : "" %>>MATCH_DATE</option>
								<option value="ROUND_NAME" <%= "ROUND_NAME".equals(searchType) ? "selected" : "" %>>ROUND_NAME</option>
								<option value="BEST_OF" <%= "BEST_OF".equals(searchType) ? "selected" : "" %>>BEST_OF</option>
								<option value="TEAM1_SCORE" <%= "TEAM1_SCORE".equals(searchType) ? "selected" : "" %>>TEAM1_SCORE</option>
								<option value="TEAM2_SCORE" <%= "TEAM2_SCORE".equals(searchType) ? "selected" : "" %>>TEAM2_SCORE</option>
								<option value="STATUS" <%= "STATUS".equals(searchType) ? "selected" : "" %>>STATUS</option>
							</select>
							<input type="text" name="searchText" size="25" value="<%= searchText %>">
							<input type="submit" value="검색하기">
							<a href="MatchList.jsp?mode=all">초기화</a>
						</td>
					</tr>
					<% } %>
					<tr>
						<th>MATCH_IDX</th>
						<th>GAME_NAME</th>
						<th>VENUE_NAME</th>
						<th>TEAM1_NAME</th>
						<th>TEAM2_NAME</th>
						<th>MATCH_DATE</th>
						<th>ROUND_NAME</th>
						<th>BEST_OF</th>
						<th>TEAM1_SCORE</th>
						<th>TEAM2_SCORE</th>
						<th>STATUS</th>
					</tr>
					<%
						ArrayList<MatchDTO> arr;
						if ("search".equals(mode) && !searchText.trim().isEmpty()) {
							arr = matdao.MatchSearch(searchType, searchText.trim()); 
						} else {
							arr = matdao.MatchList();
						}

						if (arr != null && !arr.isEmpty()) {
							for (int i = 0; i < arr.size(); i++) {
								MatchDTO dto = arr.get(i);
					%>
					<tr>
						<td><%= dto.getMatchIdx() %></td>
						<td><%= dto.getGameName() %></td>
						<td><%= dto.getVenueName() %></td>
						<td><%= dto.getTeam1Name() %></td>
						<td><%= dto.getTeam2Name() %></td>
						<td><%= dto.getMatchDate() %></td>
						<td><%= dto.getRoundName() %></td>
						<td><%= dto.getBestOf() %></td>
						<td><%= dto.getTeam1Score() %></td>
						<td><%= dto.getTeam2Score() %></td>
						<td><%= dto.getStatus() %></td>
					</tr>
					<%
							}
						} else {
					%>
					<tr>
						<td colspan="11">조회된 경기 데이터가 없습니다.</td>
					</tr>
					<%
						}
					%>
				</table>
			</form>
		</fieldset>
	</article>
</section>
</body>
</html>
