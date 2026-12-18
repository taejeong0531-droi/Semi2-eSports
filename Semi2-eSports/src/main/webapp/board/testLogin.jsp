<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	String roleParam = request.getParameter("role");
	String role = ("ADMIN".equalsIgnoreCase(roleParam)) ? "ADMIN" : "USER";

	int memberIdx = 1;
	try {
		if (request.getParameter("member_idx") != null) {
			memberIdx = Integer.parseInt(request.getParameter("member_idx"));
		}
	} catch (Exception ignored) {
		memberIdx = 1;
	}

	session.setAttribute("loginMemberIdx", memberIdx);
	session.setAttribute("loginRole", role);
	response.sendRedirect("boardList.jsp");
%>