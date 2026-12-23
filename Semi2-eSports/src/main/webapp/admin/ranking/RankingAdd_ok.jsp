<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import = "com.project2.matchresult.*" %>
<jsp:useBean id="mrdto" class = "com.project2.matchresult.MatchResultDTO"></jsp:useBean>
<jsp:setProperty name = "mrdto" property = "*"/>
<%
    request.setCharacterEncoding("UTF-8");
%>
<%
	String winnerParam = request.getParameter("winner_team_idx");
	Integer winnerTeamIdx = null;
	
	MatchResultDAO mrdao = new MatchResultDAO();
	
	int result = mrdao.insertMatchResult(mrdto);
	if (result > 0) {
        //MATCH_SCHEDULE의 status를 종료로 업데이트
        response.sendRedirect("RankingList.jsp");
    } else {
%>

<script>
  alert("경기 결과 등록에 실패했습니다.");
  history.back();
</script>
<%
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
</head>
<body>
</body>
</html>