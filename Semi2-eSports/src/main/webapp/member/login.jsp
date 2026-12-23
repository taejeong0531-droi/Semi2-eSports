<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.member.memberDAO, com.project2.member.memberDTO" %>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();
    String inputId = request.getParameter("userid");
    String inputPw = request.getParameter("userpwd");

    String redirectUrl = request.getParameter("redirect");
    if (redirectUrl == null || redirectUrl.trim().isEmpty()
            || !redirectUrl.startsWith(ctx + "/")
            || redirectUrl.contains("://")
            || redirectUrl.contains("/member/login.jsp")) {
        redirectUrl = ctx + "/index.jsp";
    }

    memberDAO dao = new memberDAO();
    String errorMsg = null;

    try {
        memberDTO member = dao.login(inputId, inputPw);

        if (member != null) {
            session.setAttribute("memberId", member.getUserId());
            session.setAttribute("nickname", member.getUserName());
            session.setAttribute("role", member.getRole());
<<<<<<< Updated upstream
            response.sendRedirect("index.jsp");
=======
            response.sendRedirect(redirectUrl);
>>>>>>> Stashed changes
            return;
        } else {
            errorMsg = "아이디 또는 비밀번호가 일치하지 않습니다.";
        }
    } catch (Exception e) {
        errorMsg = "DB 오류: " + e.getMessage();
    }

    request.setAttribute("loginError", errorMsg);
    request.setAttribute("loginRedirect", redirectUrl);
    request.getRequestDispatcher("/index.jsp").forward(request, response);
%>