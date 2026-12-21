<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String adminRole = (String) session.getAttribute("role");
    if (!"ADMIN".equals(adminRole)) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
%>