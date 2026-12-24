<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.Map, java.net.URLEncoder" %>
<%@ page import="com.project2.member.memberDAO" %>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();
    String adminId = (String) session.getAttribute("memberId");
    if (adminId == null) {
        adminId = (String) session.getAttribute("userId");
    }
    String role = (String) session.getAttribute("role");

    if (adminId == null || !"ADMIN".equalsIgnoreCase(role)) {
        response.sendRedirect(ctx + "/index.jsp");
        return;
    }

    boolean isAdmin = "ADMIN".equalsIgnoreCase(role);
    memberDAO memberDao = new memberDAO();
    String msg = request.getParameter("msg");

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String action = request.getParameter("action");
        String resultMsg = "처리할 작업이 없습니다.";
        boolean ok = false;

        if ("add".equals(action)) {
            String newId = request.getParameter("userId") != null ? request.getParameter("userId").trim() : "";
            String newPw = request.getParameter("userPw") != null ? request.getParameter("userPw") : "";
            String newName = request.getParameter("userName") != null ? request.getParameter("userName").trim() : "";

            // 회원 추가는 USER 권한만 가능
            String regResult = memberDao.registerMember(newId, newPw, newPw, newName);
            String trimmed = regResult != null ? regResult.trim() : "";
            ok = "OK".equalsIgnoreCase(trimmed)
              || "SUCCESS".equalsIgnoreCase(trimmed)
              || "TRUE".equalsIgnoreCase(trimmed)
              || "1".equals(trimmed)
              || trimmed.contains("성공")
              || trimmed.contains("완료")
              || trimmed.isEmpty();

            resultMsg = ok ? "USER 회원이 추가되었습니다."
                           : "회원 추가 실패 (반환값: " + trimmed + ")";
        } else if ("edit".equals(action)) {
            int targetIdx = Integer.parseInt(request.getParameter("memberIdx"));
            String editId = request.getParameter("userId");
            String editName = request.getParameter("userName");
            String newPw = request.getParameter("newPw");

            // 수정은 아이디, 비밀번호, 이름만 가능
            ok = memberDao.updateMemberByAdmin(targetIdx, editId, editName, newPw);
            resultMsg = ok ? "회원 정보(아이디/비밀번호/이름)가 수정되었습니다." : "회원 수정에 실패했습니다.";
        } else if ("delete".equals(action)) {
            int targetIdx = Integer.parseInt(request.getParameter("memberIdx"));
            String targetUserId = request.getParameter("targetUserId");

            if (targetUserId != null && targetUserId.equals(adminId)) {
                resultMsg = "현재 로그인한 본인 계정은 삭제할 수 없습니다.";
            } else {
                ok = memberDao.deleteMemberByIdx(targetIdx);
                resultMsg = ok ? "회원이 삭제되었습니다." : "회원 삭제에 실패했습니다.";
            }
        }

        response.sendRedirect(ctx + "/admin/member/memberManage.jsp?msg=" + URLEncoder.encode(resultMsg, "UTF-8"));
        return;
    }

    List memberList = memberDao.getAllMembers();

    String editIdxParam = request.getParameter("editIdx");
    Map editTarget = null;
    if (editIdxParam != null && !editIdxParam.trim().isEmpty()) {
        try {
            int editIdx = Integer.parseInt(editIdxParam);
            if (memberList != null) {
                for (int i = 0; i < memberList.size(); i++) {
                    Object rowObj = memberList.get(i);
                    if (!(rowObj instanceof Map)) continue;
                    Map m = (Map) rowObj;
                    if (String.valueOf(editIdx).equals(String.valueOf(m.get("MEMBER_IDX")))) {
                        editTarget = m;
                        break;
                    }
                }
            }
        } catch (NumberFormatException ignored) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 회원 관리</title>
<style>
    body {
        width: 960px;
        margin: 0 auto;
        font-family: '맑은 고딕';
        background-color: #0b0e14;
        color: white;
    }
    a { color: white; text-decoration: none; }
    .header {
        background-color: #161a24;
        border: 1px solid #c8aa6e;
        padding: 15px 20px;
        margin-top: 20px;
        text-align: center;
    }
    .header h1 { margin: 0 0 10px 0; font-size: 22px; color: #f0e6d2; }
    .badge {
        background-color: #e2012d;
        color: white;
        font-size: 12px;
        padding: 2px 6px;
        margin-right: 8px;
    }
    .box {
        background-color: #161a24;
        border: 1px solid #333;
        padding: 20px;
        margin-top: 15px;
    }
    .box h2 { margin: 0 0 15px 0; font-size: 17px; color: #c8aa6e; }
    table { width: 100%; border-collapse: collapse; font-size: 14px; }
    th, td { border: 1px solid #444; padding: 10px; text-align: center; }
    th { background-color: #232a3a; color: #f0e6d2; }
    .inline-form { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }
    .inline-form input {
        padding: 7px 9px;
        background-color: #0b0e14;
        border: 1px solid #555;
        color: #fff;
        font-size: 13px;
    }
    .btn-sm {
        display: inline-block;
        padding: 6px 11px;
        background-color: #232a3a;
        border: 1px solid #c8aa6e;
        color: #f0e6d2;
        font-size: 13px;
        cursor: pointer;
    }
    .btn-danger { border-color: #e2012d; color: #ff9aa8; }
    .notice {
        margin-bottom: 12px;
        padding: 10px 12px;
        background-color: #232a3a;
        border-left: 3px solid #c8aa6e;
        font-size: 13px;
    }
</style>
</head>
<body>

    <div class="header">
        <h1><span class="badge">ADMIN</span>회원 관리 (추가 / 수정 / 삭제)</h1>
        <a href="<%= ctx %>/admin/admin.jsp">[ 관리자 메인 ]</a>
        &nbsp;|&nbsp;
        <a href="<%= ctx %>/index.jsp">[ 메인 화면 ]</a>
    </div>

    <div class="box">
        <h2>회원 추가 (USER 전용)</h2>
        <form action="<%= ctx %>/member/memberManage.jsp" method="post" class="inline-form">
            <input type="hidden" name="action" value="add">
            <input type="text" name="userId" placeholder="아이디" required>
            <input type="text" name="userPw" placeholder="비밀번호" required>
            <input type="text" name="userName" placeholder="이름" required>
            <button type="submit" class="btn-sm">USER 추가</button>
        </form>
    </div>

    <% if (editTarget != null) { %>
    <div class="box" style="border-color:#c8aa6e;">
        <h2>회원 수정 (#<%= editTarget.get("MEMBER_IDX") %> - 아이디/비밀번호/이름만 수정)</h2>
        <form action="<%= ctx %>/admin/member/memberManage.jsp" method="post" class="inline-form">
            <input type="hidden" name="action" value="edit">
            <input type="hidden" name="memberIdx" value="<%= editTarget.get("MEMBER_IDX") %>">
            <input type="text" name="userId" value="<%= editTarget.get("USER_ID") %>" placeholder="아이디" required>
            <input type="text" name="newPw" placeholder="새 비밀번호(선택)">
            <input type="text" name="userName" value="<%= editTarget.get("USER_NAME") %>" placeholder="이름" required>
            <button type="submit" class="btn-sm">저장</button>
            <a href="<%= ctx %>/admin/member/memberManage.jsp" class="btn-sm">취소</a>
        </form>
    </div>
    <% } %>

    <div class="box">
        <h2>회원 목록 (총 <%= memberList != null ? memberList.size() : 0 %>명)</h2>
        <% if (msg != null) { %>
            <div class="notice"><%= msg %></div>
        <% } %>
        <table>
            <tr>
                <th>번호</th>
                <th>아이디</th>
                <th>비밀번호</th>
                <th>이름</th>
                <th>닉네임</th>
                <th>권한</th>
                <th>관리</th>
            </tr>
            <%
                if (memberList == null || memberList.isEmpty()) {
            %>
            <tr>
                <td colspan="7">가입된 회원이 없습니다.</td>
            </tr>
            <%
                } else {
                    for (int i = 0; i < memberList.size(); i++) {
                        Object rowObj = memberList.get(i);
                        if (!(rowObj instanceof Map)) continue;
                        Map m = (Map) rowObj;

                        Object idxObj = m.get("MEMBER_IDX");
                        Object userId = m.get("USER_ID");
                        Object userPw = isAdmin ? m.get("USER_PW") : null;
                        Object userName = m.get("USER_NAME");
                        Object nickname = m.get("NICKNAME");
                        if (nickname == null) nickname = userName;
                        Object userRole = m.get("ROLE");
            %>
            <tr>
                <td><%= idxObj %></td>
                <td><%= userId != null ? userId : "-" %></td>
                <td><%= (isAdmin && userPw != null && !userPw.toString().trim().isEmpty()) ? userPw : "-" %></td>
                <td><%= userName != null ? userName : "-" %></td>
                <td><%= nickname != null ? nickname : "-" %></td>
                <td><%= userRole != null ? userRole : "USER" %></td>
                <td>
                    <a href="<%= ctx %>/admin/member/memberManage.jsp?editIdx=<%= idxObj %>" class="btn-sm">수정</a>
                    <form action="<%= ctx %>/admin/member/memberManage.jsp" method="post" style="display:inline;"
                          onsubmit="return confirm('정말 이 회원을 삭제하시겠습니까?');">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="memberIdx" value="<%= idxObj %>">
                        <input type="hidden" name="targetUserId" value="<%= userId != null ? userId : "" %>">
                        <button type="submit" class="btn-sm btn-danger">삭제</button>
                    </form>
                </td>
            </tr>
            <%
                    }
                }
            %>
        </table>
    </div>

</body>
</html>