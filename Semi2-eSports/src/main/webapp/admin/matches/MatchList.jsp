<%@page import="java.util.ArrayList"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
<%@ page import="com.project2.match.*" %>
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
			<legend>MatchList.jsp</legend>
			<table border="1">
				<tr>
					<td>MATCH_IDX</td>
					<td>GAME_IDX</td>
					<td>VENUE_IDX</td>
					<td>TEAM1_IDX</td>
					<td>TEAM2_IDX</td>
					<td>MATCH_DATE</td>
					<td>ROUND_NAME</td>
					<td>BEST_OF</td>
					<td>TEAM1_SCORE</td>
					<td>TEAM2_SCORE</td>
					<td>STATUS</td>
				</tr>
				<% 
				ArrayList<MatchDTO> arr=matdao.MatchList(); 
				 
				for(int i=0;i<arr.size();i++){
				%>
					<tr>
						<td><%=arr.get(i).getMatchIdx() %></td>
						<td><%=arr.get(i).getGameName() %></td>
						<td><%=arr.get(i).getVenueName() %></td> 
						<td><%=arr.get(i).getTeam1Name() %></td>
						<td><%=arr.get(i).getTeam2Name() %></td>
						<td><%=arr.get(i).getMatchDate() %></td>
						<td><%=arr.get(i).getRoundName() %></td>
						<td><%=arr.get(i).getBestOf() %></td>
						<td><%=arr.get(i).getTeam1Score() %></td>
						<td><%=arr.get(i).getTeam2Score() %></td>
						<td><%=arr.get(i).getStatus() %></td>
						
					</tr>
				<%
				}
				%>
			</table>	
		</fieldset>
	</article>
</section>

</body>
</html>