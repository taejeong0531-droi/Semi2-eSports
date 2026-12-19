<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
<%@ page import="com.project2.member.memberDAO" %>
<%
    String userId = request.getParameter("userId");

    if (userId == null || userId.trim().isEmpty()) {
        out.print("EMPTY");
        return;
    }

    memberDAO dao = new memberDAO();
    try {
        boolean isDup = dao.isDuplicateId(userId.trim());
        out.print(isDup ? "DUP" : "OK");
    } catch (Exception e) {
        out.print("ERROR");
    }
%>