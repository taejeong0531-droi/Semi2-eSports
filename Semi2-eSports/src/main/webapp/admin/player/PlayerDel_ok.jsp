<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.project2.player.*" %>
<%@ include file="../board/adminAuth.jsp" %>
<%
  String msg = "잘못된 요청입니다.";

  // 주소창으로 바로 들어와서 삭제되는 일이 없도록 POST만 허용
  if ("POST".equals(request.getMethod())) {
    try {
      int result = new PlayerDAO().deletePlayer(Integer.parseInt(request.getParameter("player_idx")));
      if (result > 0) msg = "선수를 삭제했습니다.";
      else if (result == 0) msg = "경기 기록이 있거나 이미 삭제된 선수입니다.";
      else msg = "삭제에 실패했습니다. 콘솔을 확인해주세요.";
    } catch (NumberFormatException ignored) {}
  }
%>
<script>
  alert("<%= msg %>");
  location.href = "PlayerAdd.jsp";
</script>
