<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
<%
String matchIdxStr=request.getParameter("matchIdx");
int matchIdx=Integer.parseInt(matchIdxStr);


int count =matdao.MatchDel(matchIdx);

String msg = count > 0 ? "삭제에 성공하셨습니다." : "삭제에 실패하셨습니다.";
%>
<script>
alert('<%= msg %>');
location.href = "/Semi2-eSports/admin/match/Match.jsp";
</script>
