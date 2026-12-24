<%@ page import="java.util.ArrayList" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.sql.Timestamp" %>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO" scope="page" />
<%@ page import="com.project2.match.*" %>
<%
	request.setCharacterEncoding("UTF-8");

	String mode = request.getParameter("mode");
	if (mode == null || mode.trim().isEmpty()) {
		mode = "all";
	}

	String searchType = request.getParameter("searchType");
	if (searchType == null || searchType.trim().isEmpty()) {
		searchType = "MATCH_IDX";
	}

	String searchText = request.getParameter("searchText");
	if (searchText == null) {
		searchText = "";
	}

	int pageSize = 6;
	int curPage = 1;
	try {
		String pageParam = request.getParameter("page");
		if (pageParam != null && !pageParam.trim().isEmpty()) {
			curPage = Math.max(1, Integer.parseInt(pageParam.trim()));
		}
	} catch (NumberFormatException e) {
		curPage = 1;
	}

	int totalCount = matdao.MatchCount(mode, searchType, searchText);
	int totalPages = Math.max(1, (int) Math.ceil((double) totalCount / pageSize));
	if (curPage > totalPages) {
		curPage = totalPages;
	}

	ArrayList<MatchDTO> arr = matdao.MatchListPaged(curPage, pageSize, mode, searchType, searchText.trim());

	String encType = URLEncoder.encode(searchType, "UTF-8");
	String encText = URLEncoder.encode(searchText.trim(), "UTF-8");
	String pageBase = "Match.jsp?mode=" + mode + "&searchType=" + encType + "&searchText=" + encText;

	SimpleDateFormat sdfDate = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat sdfTime = new SimpleDateFormat("HH:mm");
%>
<section>
	<article>
		<fieldset class="match-list-fieldset">
			<legend>
				<select onchange="location.href = this.value;">
					<option value="Match.jsp?mode=all" <%= "all".equals(mode) ? "selected" : "" %>>전체 목록 보기</option>
					<option value="Match.jsp?mode=search" <%= "search".equals(mode) ? "selected" : "" %>>검색 하기</option>
				</select>
			</legend>

			<form name="fm" action="Match.jsp" method="get">
				<input type="hidden" name="mode" value="search">
				<div class="table-wrap">
					<table border="1" class="list-table match-list-table">
						<colgroup>
							<col style="width: 7%;">   <!-- MATCH_IDX -->
							<col style="width: 11%;">  <!-- GAME_NAME -->
							<col style="width: 13%;">  <!-- VENUE_NAME -->
							<col style="width: 17%;">  <!-- TEAM1_NAME -->
							<col style="width: 17%;">  <!-- TEAM2_NAME -->
							<col style="width: 11%;">  <!-- MATCH_DATE -->
							<col style="width: 9%;">   <!-- ROUND_NAME -->
							<col style="width: 7%;">   <!-- BEST_OF -->
							<col style="width: 8%;">   <!-- STATUS -->
						</colgroup>
						<% if ("search".equals(mode)) { %>
						<tr>
							<td colspan="9">
								<select name="searchType">
									<option value="MATCH_IDX" <%= "MATCH_IDX".equals(searchType) ? "selected" : "" %>>MATCH_IDX</option>
									<option value="GAME_NAME" <%= "GAME_NAME".equals(searchType) ? "selected" : "" %>>GAME_NAME</option>
									<option value="VENUE_NAME" <%= "VENUE_NAME".equals(searchType) ? "selected" : "" %>>VENUE_NAME</option>
									<option value="TEAM1_NAME" <%= "TEAM1_NAME".equals(searchType) ? "selected" : "" %>>TEAM1_NAME</option>
									<option value="TEAM2_NAME" <%= "TEAM2_NAME".equals(searchType) ? "selected" : "" %>>TEAM2_NAME</option>
									<option value="MATCH_DATE" <%= "MATCH_DATE".equals(searchType) ? "selected" : "" %>>MATCH_DATE</option>
									<option value="ROUND_NAME" <%= "ROUND_NAME".equals(searchType) ? "selected" : "" %>>ROUND_NAME</option>
									<option value="BEST_OF" <%= "BEST_OF".equals(searchType) ? "selected" : "" %>>BEST_OF</option>
									<option value="STATUS" <%= "STATUS".equals(searchType) ? "selected" : "" %>>STATUS</option>
								</select>
								<input type="text" name="searchText" size="25" value="<%= searchText %>">
								<input type="submit" value="검색하기">
								<a href="Match.jsp?mode=all">초기화</a>
							</td>
						</tr>
						<% } %>
						<tr>
							<th>IDX</th>
							<th>GAME_NAME</th>
							<th>VENUE_NAME</th>
							<th>TEAM1_NAME</th>
							<th>TEAM2_NAME</th>
							<th>MATCH_DATE</th>
							<th>ROUND</th>
							<th>BEST_OF</th>
							<th>STATUS</th>
						</tr>
						<%
							if (arr != null && !arr.isEmpty()) {
								for (int i = 0; i < arr.size(); i++) {
									MatchDTO dto = arr.get(i);
									Timestamp ts = dto.getMatchDate();
									String dateHtml = (ts != null)
										? sdfDate.format(ts) + "<br>" + sdfTime.format(ts)
										: "-";
						%>
						<tr>
							<td><%= dto.getMatchIdx() %></td>
							<td><%= dto.getGameName() %></td>
							<td><%= dto.getVenueName() %></td>
							<td title="<%= dto.getTeam1Name() %>"><%= dto.getTeam1Name() %></td>
							<td title="<%= dto.getTeam2Name() %>"><%= dto.getTeam2Name() %></td>
							<td class="date-cell"><%= dateHtml %></td>
							<td><%= dto.getRoundName() %></td>
							<td><%= dto.getBestOf() %></td>
							<td><%= dto.getStatus() %></td>
						</tr>
						<%
								}
							} else {
						%>
						<tr>
							<td colspan="9">조회된 경기 데이터가 없습니다.</td>
						</tr>
						<%
							}
						%>
					</table>
				</div>
			</form>

			<div class="pagination-bar">
				<span>총 <%= totalCount %>건</span>
				<%
					int blockSize = 5;
					int startPage = ((curPage - 1) / blockSize) * blockSize + 1;
					int endPage = Math.min(startPage + blockSize - 1, totalPages);

					if (startPage > 1) {
				%>
					<a href="<%= pageBase %>&page=<%= startPage - 1 %>">◀ 이전</a>
				<%
					}
					for (int p = startPage; p <= endPage; p++) {
						if (p == curPage) {
				%>
					<strong>[<%= p %>]</strong>
				<%
						} else {
				%>
					<a href="<%= pageBase %>&page=<%= p %>"><%= p %></a>
				<%
						}
					}
					if (endPage < totalPages) {
				%>
					<a href="<%= pageBase %>&page=<%= endPage + 1 %>">다음 ▶</a>
				<%
					}
				%>
			</div>
		</fieldset>
	</article>
</section>
