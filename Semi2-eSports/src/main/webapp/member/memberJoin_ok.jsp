<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.member.memberDAO"%>
<%
    request.setCharacterEncoding("UTF-8");

    String userId = request.getParameter("userId");
    String userPw = request.getParameter("userPw");
    String userPwConfirm = request.getParameter("userPwConfirm");
    String userName = request.getParameter("userName");

    memberDAO dao = new memberDAO();
    String errorMsg = dao.registerMember(userId, userPw, userPwConfirm, userName);

    if (errorMsg == null) {
%>
        <script>
            alert("회원가입이 완료되었습니다. 로그인해 주세요.");
            location.href = "login.jsp";
        </script>
<%
    } else {
        request.setAttribute("joinError", errorMsg);
        request.getRequestDispatcher("memberJoin.jsp").forward(request, response);
    }
%>