<%@page import="com.project2.matchresult.MatchResultDTO"%>
<%@page import="java.util.regex.MatchResult"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="com.project2.match.*" %>

<%
	request.setCharacterEncoding("UTF-8");

	String matchIdx_s = request.getParameter("matchIdx");
	if (matchIdx_s == null || matchIdx_s.trim().isEmpty()) {
%>
	<script>
		alert("matchIdx가 없습니다.");
		location.href = "/Semi2-eSports/admin/matches/MatchList.jsp";
	</script>
<%
		return;
	}

	String game_idx_s  = request.getParameter("gameIdx");
	String venue_idx_s = request.getParameter("venueIdx");
	if (venue_idx_s == null) {
		venue_idx_s = request.getParameter("vanueIdx"); // 기존 폼 호환용
	}
	String team1Idx_s  = request.getParameter("team1Idx");
	String team2Idx_s  = request.getParameter("team2Idx");
	String bestOf_s    = request.getParameter("bestOf");
	String score1_s    = request.getParameter("team1Score");
	String score2_s    = request.getParameter("team2Score");
	String roundName   = request.getParameter("roundName");
	String status      = request.getParameter("status");
	String dateStr     = request.getParameter("date");
	String timeStr     = request.getParameter("time");

	if (dateStr == null || dateStr.trim().isEmpty()) {
%>
	<script>
		alert("경기 날짜를 선택해 주세요.");
		location.href = "/Semi2-eSports/admin/matches/MatchUpdate.jsp?matchIdx=<%= matchIdx_s %>";
	</script>
<%
		return;
	}

	int matchIdx;
	int gameIdx;
	int venueIdx;
	int team1Idx;
	int team2Idx;
	int bestOf;
	int team1Score = 0;
	int team2Score = 0;

	try {
		matchIdx = Integer.parseInt(matchIdx_s.trim());
		gameIdx  = Integer.parseInt(game_idx_s.trim());
		venueIdx = Integer.parseInt(venue_idx_s.trim());
		team1Idx = Integer.parseInt(team1Idx_s.trim());
		team2Idx = Integer.parseInt(team2Idx_s.trim());
		bestOf   = Integer.parseInt(bestOf_s.trim());
		if (score1_s != null && !score1_s.trim().isEmpty()) {
			team1Score = Integer.parseInt(score1_s.trim());
		}
		if (score2_s != null && !score2_s.trim().isEmpty()) {
			team2Score = Integer.parseInt(score2_s.trim());
		}
	} catch (Exception e) {
%>
	<script>
		alert("입력값 형식이 올바르지 않습니다.");
		location.href = "/Semi2-eSports/admin/matches/MatchUpdate.jsp?matchIdx=<%= matchIdx_s %>";
	</script>
<%
		return;
	}

	if (team1Idx <= 0 || team2Idx <= 0) {
%>
	<script>
		alert("1팀과 2팀을 올바르게 선택해 주세요.");
		location.href = "/Semi2-eSports/admin/matches/MatchUpdate.jsp?matchIdx=<%= matchIdx %>";
	</script>
<%
		return;
	}

	dateStr = dateStr.trim();
	timeStr = (timeStr == null || timeStr.trim().isEmpty()) ? "00:00:00" : timeStr.trim();
	if (timeStr.length() == 5) {
		timeStr = timeStr + ":00";
	}
	Timestamp matchDate = Timestamp.valueOf(dateStr + " " + timeStr);

	MatchDTO matdto = new MatchDTO();
	matdto.setMatchIdx(matchIdx);
	matdto.setGameIdx(gameIdx);
	matdto.setVenueIdx(venueIdx);
	matdto.setTeam1Idx(team1Idx);
	matdto.setTeam2Idx(team2Idx);
	matdto.setMatchDate(matchDate);
	matdto.setRoundName(roundName);
	matdto.setBestOf(bestOf);

	matdto.setStatus((status == null || status.trim().isEmpty()) ? "예정" : status.trim());
	

	MatchDAO matdao = new MatchDAO();
	int count = matdao.MatchUpdate(matdto);

	String msg = count > 0 ? "MatchUpdate에 성공하셨습니다." : "MatchUpdate에 실패하셨습니다.";
%>
<script>
	alert('<%= msg %>');
	location.href = "/Semi2-eSports/admin/match/Match.jsp";
</script>
