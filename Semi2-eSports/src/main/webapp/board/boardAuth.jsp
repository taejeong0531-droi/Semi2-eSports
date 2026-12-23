<%@ page import="com.project2.member.memberDAO" %>
<%
    Integer loginMemberIdx = null;
    String[] idxKeys = {"memberIdx", "loginMemberIdx", "member_idx", "userIdx", "idx"};
    for (String key : idxKeys) {
        Object val = session.getAttribute(key);
        if (val instanceof Number) {
            int n = ((Number) val).intValue();
            if (n > 0) {
                loginMemberIdx = n;
                break;
            }
        } else if (val != null) {
            try {
                int n = Integer.parseInt(val.toString().trim());
                if (n > 0) {
                    loginMemberIdx = n;
                    break;
                }
            } catch (NumberFormatException ignored) {}
        }
    }

    String loginMemberId = (String) session.getAttribute("memberId");
    if ((loginMemberIdx == null || loginMemberIdx <= 0) && loginMemberId != null && !loginMemberId.trim().isEmpty()) {
        memberDAO mDao = new memberDAO();
        Integer foundIdx = mDao.getMemberIdxByUserId(loginMemberId.trim());
        if (foundIdx != null && foundIdx > 0) {
            loginMemberIdx = foundIdx;
            session.setAttribute("memberIdx", loginMemberIdx);
        }
    }

    if (loginMemberIdx == null) {
        loginMemberIdx = 0;
    }

    String role = (String) session.getAttribute("role");
    boolean isAdmin = "ADMIN".equalsIgnoreCase(role);
%>