<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.member.memberDAO"%>
<%
    String ctx = request.getContextPath();
    String memberId = (String) session.getAttribute("memberId");
    if (memberId == null) {
        memberId = (String) session.getAttribute("userId");
    }

    if (memberId == null) {
        response.sendRedirect(ctx + "/index.jsp");
        return;
    }

    String role = (String) session.getAttribute("role");
    if (role == null) role = "USER";

    memberDAO dao = new memberDAO();
    Integer idx = dao.getMemberIdxByUserId(memberId);

    String currentName = (String) session.getAttribute("nickname");
    if (currentName == null) {
        currentName = (String) session.getAttribute("userName");
    }
    if (currentName == null) {
        currentName = memberId;
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원정보 수정 - Semi2 eSports</title>
<link rel="stylesheet" href="<%= ctx %>/css/Allcss.jsp">
<link rel="stylesheet" href="<%= ctx %>/css/css.jsp">
<style>
    body {
        margin: 0;
        background-color: #0b0e14;
        color: #fff;
        font-family: '맑은 고딕', sans-serif;
    }
    .edit-wrap {
        width: 640px;
        margin: 48px auto;
        padding: 28px 32px;
        background-color: rgba(0, 0, 0, 0.82);
        border: 1px solid #c8aa6e;
        border-radius: 6px;
    }
    .edit-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 24px;
        padding-bottom: 12px;
        border-bottom: 1px solid #444;
    }
    .edit-header h2 {
        margin: 0;
        font-size: 20px;
        color: #f0e6d2;
    }
    .edit-header a {
        color: #c8aa6e;
        text-decoration: none;
        font-size: 13px;
    }
    .form-row {
        margin-bottom: 16px;
    }
    .form-row label {
        display: block;
        margin-bottom: 6px;
        font-size: 13px;
        color: #e2e8f0;
    }
    .form-row input {
        width: 100%;
        box-sizing: border-box;
        padding: 10px 12px;
        background-color: #161a24;
        border: 1px solid #555;
        border-radius: 4px;
        color: #fff;
        font-size: 14px;
    }
    .form-row input[readonly] {
        opacity: 0.7;
        cursor: not-allowed;
    }
    .btn-group {
        display: flex;
        gap: 10px;
        justify-content: flex-end;
        margin-top: 24px;
    }
    .btn-submit {
        padding: 10px 22px;
        background-color: #c8aa6e;
        color: #111;
        border: none;
        border-radius: 4px;
        font-weight: bold;
        cursor: pointer;
    }
    .btn-cancel {
        padding: 10px 18px;
        background-color: transparent;
        color: #f0e6d2;
        border: 1px solid #666;
        border-radius: 4px;
        text-decoration: none;
        font-size: 13px;
    }
</style>
</head>
<body>
    <div class="edit-wrap">
        <div class="edit-header">
            <h2>회원정보 수정</h2>
            <a href="<%= ctx %>/member/myPage.jsp">마이페이지로</a>
        </div>

        <form action="<%= ctx %>/member/memberEdit_ok.jsp" method="post">
            <input type="hidden" name="memberIdx" value="<%= idx != null ? idx : "" %>">

            <div class="form-row">
                <label>아이디</label>
                <input type="text" name="userId" value="<%= memberId %>" readonly>
            </div>

            <div class="form-row">
                <label>권한</label>
                <input type="text" value="<%= role %>" readonly>
            </div>

            <div class="form-row">
                <label>이름 / 닉네임</label>
                <input type="text" name="userName" value="<%= currentName %>" required>
            </div>

            <div class="form-row">
                <label>현재 비밀번호 (비밀번호 변경 시 필수)</label>
                <input type="password" name="currentPw" placeholder="현재 비밀번호">
            </div>

            <div class="form-row">
                <label>새 비밀번호 (변경하지 않으려면 비워두세요)</label>
                <input type="password" name="newPw" placeholder="새 비밀번호">
            </div>

            <div class="form-row">
                <label>새 비밀번호 확인</label>
                <input type="password" name="newPwConfirm" placeholder="새 비밀번호 확인">
            </div>

            <div class="btn-group">
                <a class="btn-cancel" href="<%= ctx %>/member/myPage.jsp">취소</a>
                <button type="submit" class="btn-submit">저장하기</button>
            </div>
        </form>
    </div>
    <%@ include file="../footer.jsp" %>
</body>
</html>