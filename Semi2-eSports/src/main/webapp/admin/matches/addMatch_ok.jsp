<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.Timestamp" %>
<jsp:useBean id="mdto" class="com.project2.match.MatchDTO"></jsp:useBean>
<jsp:setProperty property="*" name="mdto"/>
<jsp:useBean id="mdao" class="com.project2.match.MatchDAO"></jsp:useBean>

<%
String game_idx_s=request.getParameter("game_idx");
if(game_idx_s!=null||game_idx_s.equals("")){
	int game_idx=Integer.parseInt(game_idx_s);
}

String vanue_idx_s=request.getParameter("vanue_idx");
if(vanue_idx_s!=null||vanue_idx_s.equals("")){
	int vanue_idx=Integer.parseInt(vanue_idx_s);
}

String team1_idx=request.getParameter("team1_idx");
String team2_idx=request.getParameter("team2_idx");
String round_name=request.getParameter("round_name");
String best_of=request.getParameter("best_of");

String dateStr = request.getParameter("date"); // 예: "2026-12-20"
String timeStr = request.getParameter("time"); // 예: "17:00" 또는 빈 값

Timestamp matchDate = null;
if (dateStr != null && !dateStr.isBlank()) {
    String normalizedTime;
    if (timeStr == null || timeStr.isBlank()) {
        normalizedTime = "00:00:00";
    } else if (timeStr.length() == 5) {
        normalizedTime = timeStr + ":00";
    } else {
        normalizedTime = timeStr;
    }
    matchDate = Timestamp.valueOf(dateStr + " " + normalizedTime);
}

mdto.setMatchDate(matchDate); //아직 이해 못함




%>


