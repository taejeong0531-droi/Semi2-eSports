<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Object rawIdx = session.getAttribute("memberIdx");
    Integer loginMemberIdx = null;
    if (rawIdx instanceof Integer) {
        loginMemberIdx = (Integer) rawIdx;
    } else if (rawIdx instanceof Number) {
        loginMemberIdx = ((Number) rawIdx).intValue();
    } else if (rawIdx != null) {
        try {
            loginMemberIdx = Integer.parseInt(rawIdx.toString());
        } catch (NumberFormatException ignored) {}
    }

    String loginUserId = (String) session.getAttribute("memberId");
    String loginUserName = (String) session.getAttribute("nickname");
    String loginRole = (String) session.getAttribute("role");
    boolean isAdmin = "ADMIN".equalsIgnoreCase(loginRole);

    if (loginMemberIdx == null) {
        String uri = request.getRequestURI();
        String qs = request.getQueryString();
        session.setAttribute("returnUrl", uri + (qs != null ? "?" + qs : ""));
%>
<script>
  alert("로그인 후 이용할 수 있습니다.");
  location.href = "<%= request.getContextPath() %>/login.jsp";
</script>
<%
        return;
    }
%>