<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.member.memberDAO, com.project2.member.memberDTO" %>
<%
    request.setCharacterEncoding("UTF-8");

    String userId   = request.getParameter("userId");
    String userPw   = request.getParameter("userPw");
    String userName = request.getParameter("userName");

    memberDTO dto = new memberDTO();
    dto.setUserId(userId);
    dto.setUserPw(userPw);
    dto.setUserName(userName);

    memberDAO dao = new memberDAO();
    String errorMsg = null;

    try {
        int result = dao.join(dto);

        if (result > 0) {
%>
            <script>
                alert("회원가입이 완료되었습니다! 로그인해 주세요.");
                location.href = "index.jsp";
            </script>
<%
            return;
        } else {
            errorMsg = "회원가입에 실패했습니다. 다시 시도해 주세요.";
        }
    } catch (Exception e) {
        errorMsg = "가입 오류 (중복된 아이디일 수 있습니다): " + e.getMessage();
    }

    request.setAttribute("joinError", errorMsg);
    request.getRequestDispatcher("memberJoin.jsp").forward(request, response);
%>