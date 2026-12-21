<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp" %>
<%@ page import="com.project2.match.*" %>
<jsp:useBean id="matdto" class="com.project2.match.MatchDTO"></jsp:useBean>
<jsp:setProperty property="*" name="matdto"/>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
    
<%
	String matchIdx_s = request.getParameter("matchIdx");
	if(matchIdx_s==null){
		%>
			<script>
				alert('matchIdx가 NULL 입니다.');
				location.href="/Semi2-eSports/admin/matches/MatchUpdate.jsp";
			</script>
		<%
	}

	int matchIdx=Integer.parseInt(matchIdx_s);
	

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
	
	matdto.setMatchIdx(matchIdx);
	matdto.setGameIdx(gameIdx);
	matdto.setVenueIdx(vanueIdx);
	matdto.setTeam1Idx(team1Idx);
	matdto.setTeam2Idx(team2Idx);
	matdto.setRoundName(roundName);
	matdto.setBestOf(bestOf);
	matdto.setMatchDate(matchDate); 
	
	int count=matdao.MatchUpdate(matdto);
	
	String msg=count>0?"MatchUpdate에 성공하셨습니다.":"MatchUpdate에 실패하셨습니다.";


%>

<script>
	alert(<%=msg%>);
	location.href="/Semi2-eSports/admin/matches/MatchUpdate.jsp";
</script>