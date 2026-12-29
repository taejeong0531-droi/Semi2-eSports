<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.match.*, com.project2.matchresult.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<% request.setCharacterEncoding("UTF-8"); %>
<jsp:useBean id="mrdto" class="com.project2.matchresult.MatchResultDTO" />
<jsp:setProperty name="mrdto" property="*" />
<%
    MatchDTO m = new MatchDAO().MatchList(mrdto.getMatch_idx());
int need = m.getBestOf() / 2 + 1;
int s1 = 0, s2 = 0;
boolean valid = true, blank = false;
java.util.List<Integer> sets = new java.util.ArrayList<Integer>();

for (String p : request.getParameterValues("set_winner")) {
    if (p.isEmpty()) { blank = true; continue; }
    if (blank || s1 == need || s2 == need) valid = false;  // 건너뛰었거나 초과
    if (p.equals("1")) { s1++; sets.add(m.getTeam1Idx()); }
    else { s2++; sets.add(m.getTeam2Idx()); }
}

String msg = "세트 입력이 경기 방식에 맞지 않습니다.";

if (valid && (s1 == need || s2 == need)) {
    mrdto.setTeam1_score(s1);
    mrdto.setTeam2_score(s2);
    mrdto.setWinner_team_idx(s1 > s2 ? m.getTeam1Idx() : m.getTeam2Idx());
    int result = new MatchResultDAO().insertMatchResult(mrdto, sets);

    if (result > 0) {
        // 결과 저장 후 같은 경기의 1세트 선수 기록 입력으로 이동
        response.sendRedirect("../player/PlayerStatAdd.jsp?match_idx=" + mrdto.getMatch_idx() + "&set_no=1");
        return;
    }
    msg = (result == -2) ? "이미 결과가 등록된 경기입니다." : "등록에 실패했습니다.";
}
%>
<script>
  alert("<%= msg %>");
  history.back();
</script>