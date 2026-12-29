<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.member.memberDAO, com.project2.member.memberDTO"%>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();
    String memberId = (String) session.getAttribute("memberId");
    if (memberId == null) {
        memberId = (String) session.getAttribute("userId");
    }

    if (memberId == null) {
        out.println("<script>alert('로그인이 필요합니다.'); location.href='" + ctx + "/index.jsp';</script>");
        return;
    }

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect(ctx + "/memberEdit.jsp");
        return;
    }

    String userName     = request.getParameter("userName");
    String currentPw    = request.getParameter("currentPw");
    String newPw        = request.getParameter("newPw");
    String newPwConfirm = request.getParameter("newPwConfirm");

    if (userName == null || userName.trim().isEmpty()) {
        out.println("<script>alert('이름/닉네임을 입력해주세요.'); history.back();</script>");
        return;
    }

    String trimmedName = userName.trim();
    boolean changePw = (newPw != null && !newPw.isEmpty());

    if (changePw) {
        if (!newPw.equals(newPwConfirm)) {
            out.println("<script>alert('새 비밀번호와 확인이 일치하지 않습니다.'); history.back();</script>");
            return;
        }
        if (currentPw == null || currentPw.isEmpty()) {
            out.println("<script>alert('비밀번호를 변경하려면 현재 비밀번호를 입력해주세요.'); history.back();</script>");
            return;
        }
    }

    memberDAO dao = new memberDAO();

    try {
        memberDTO dto = new memberDTO();
        dto.setUserId(memberId);
        dto.setUserName(trimmedName);
        if (changePw) {
            dto.setUserPw(newPw);
        }

        boolean updated = dao.updateMember(dto, currentPw, changePw);

        if (updated) {
            session.setAttribute("nickname", trimmedName);
            session.setAttribute("userName", trimmedName);
            out.println("<script>alert('회원정보가 수정되었습니다.'); location.href='" + ctx + "/member/myPage.jsp';</script>");
        } else {
            out.println("<script>alert('현재 비밀번호가 일치하지 않거나 수정에 실패했습니다.'); history.back();</script>");
        }
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('회원정보 수정 중 오류가 발생했습니다.'); history.back();</script>");
    }
%>