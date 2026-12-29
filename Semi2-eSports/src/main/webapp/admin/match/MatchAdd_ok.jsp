<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="com.project2.match.*" %>
<%
request.setCharacterEncoding("UTF-8");

String returnUrl = request.getContextPath() + "/admin/match/Match.jsp";

String gameIdxStr  = request.getParameter("gameIdx");
String venueIdxStr = request.getParameter("venueIdx");
String team1IdxStr = request.getParameter("team1Idx");
String team2IdxStr = request.getParameter("team2Idx");
String roundName   = request.getParameter("roundName");
String bestOfStr   = request.getParameter("bestOf");
String dateStr     = request.getParameter("date");
String timeStr     = request.getParameter("time");

if (dateStr == null || dateStr.trim().isEmpty()) {
%>
<script>
	alert("경기 날짜를 선택해 주세요.");
	location.href = "<%= returnUrl %>";
</script>
<%
	return;
}

int gameIdx = 0, venueIdx = 0, team1Idx = 0, team2Idx = 0, bestOf = 3;
try {
	gameIdx  = Integer.parseInt(gameIdxStr.trim());
	venueIdx = Integer.parseInt(venueIdxStr.trim());
	team1Idx = Integer.parseInt(team1IdxStr.trim());
	team2Idx = Integer.parseInt(team2IdxStr.trim());
	bestOf   = (bestOfStr == null || bestOfStr.trim().isEmpty()) ? 3 : Integer.parseInt(bestOfStr.trim());
} catch (Exception e) {
%>
<script>
	alert("입력값 형식이 올바르지 않습니다.");
	location.href = "<%= returnUrl %>";
</script>
<%
	return;
}

if (team1Idx <= 0 || team2Idx <= 0) {
%>
<script>
	alert("1팀과 2팀을 올바르게 선택해 주세요. (team1=<%= team1Idx %>, team2=<%= team2Idx %>)");
	location.href = "<%= returnUrl %>";
</script>
<%
	return;
}

Timestamp matchDate = null;
try {
	String cleanDate = dateStr.trim();
	String cleanTime = (timeStr == null || timeStr.trim().isEmpty()) ? "00:00:00" : timeStr.trim();
	if (cleanTime.length() == 5) {
		cleanTime = cleanTime + ":00";
	}
	matchDate = Timestamp.valueOf(cleanDate + " " + cleanTime);
} catch (Exception e) {
%>
<script>
	alert("경기 일자/시간 형식이 올바르지 않습니다.");
	location.href = "<%= returnUrl %>";
</script>
<%
	return;
}

MatchDTO matdto = new MatchDTO();
matdto.setGameIdx(gameIdx);
matdto.setVenueIdx(venueIdx);
matdto.setTeam1Idx(team1Idx);
matdto.setTeam2Idx(team2Idx);
matdto.setRoundName(roundName != null ? roundName.trim() : "");
matdto.setBestOf(bestOf);
matdto.setMatchDate(matchDate);

MatchDAO matdao = new MatchDAO();
int count = matdao.MatchAdd(matdto);

String msg = (count > 0) ? "Match가 정상적으로 추가되었습니다." : "Match 추가를 실패하였습니다.";
%>
<script>
	alert("<%= msg %>");
	location.href = "<%= returnUrl %>";
</script>
