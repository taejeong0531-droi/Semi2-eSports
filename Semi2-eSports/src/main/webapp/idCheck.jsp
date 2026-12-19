<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true"%>
<%@ page import="com.project2.member.memberDAO"%>
<%
    memberDAO dao = new memberDAO();
    out.print(dao.checkIdStatus(request.getParameter("userId")));
%>
