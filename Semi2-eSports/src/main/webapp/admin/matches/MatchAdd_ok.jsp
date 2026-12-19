<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="com.project2.match.*" %>
<jsp:useBean id="matdto" class="com.project2.match.MatchDTO"></jsp:useBean>
<jsp:setProperty property="*" name="matdto"/>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>

<%
String game_idx_s=request.getParameter("gameIdx");
String vanue_idx_s=request.getParameter("vanueIdx");
String team1Idx_s=request.getParameter("team1Idx");
String team2Idx_s=request.getParameter("team2Idx");
int gameIdx=Integer.parseInt(game_idx_s);
int vanueIdx=Integer.parseInt(vanue_idx_s);
int team1Idx=Integer.parseInt(team1Idx_s);
int team2Idx=Integer.parseInt(team2Idx_s);

String roundName=request.getParameter("roundName");
String bestOf_s=request.getParameter("bestOf");
int bestOf=Integer.parseInt(bestOf_s);

String dateStr = request.getParameter("date");
String timeStr = request.getParameter("time");

if (dateStr == null || dateStr.trim().isEmpty()) {
%>
<script>
	alert("경기 날짜를 선택해 주세요.");
	history.back();
</script>
<%
	return;
}

dateStr = dateStr.trim();
timeStr = (timeStr == null || timeStr.trim().isEmpty()) ? "00:00:00" : timeStr.trim();

if (timeStr.length() == 5) { // "HH:mm"
	timeStr = timeStr + ":00";
}

Timestamp matchDate = Timestamp.valueOf(dateStr + " " + timeStr);


matdto.setGameIdx(gameIdx);
matdto.setVenueIdx(vanueIdx);
matdto.setTeam1Idx(team1Idx);
matdto.setTeam2Idx(team2Idx);
matdto.setRoundName(roundName);
matdto.setBestOf(bestOf);
matdto.setMatchDate(matchDate); 

int count=matdao.MatchAdd(matdto);

String msg="";
if(count>0){
	msg="Match가 정상적으로 추가되었습니다.";
}else{
	msg="Matche추가를 실패하였습니다.";
}

%>
<script>
	alert('<%=msg%>');
	location.href="/Semi2-eSports/admin/matches/MatchAdd.jsp"
</script>




