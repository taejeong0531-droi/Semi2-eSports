<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.board.*, com.project2.member.memberDAO, com.project2.member.memberDTO" %>
<%
	request.setCharacterEncoding("UTF-8");

	String loginMemberId = (String) session.getAttribute("memberId");
	String loginRole = (String) session.getAttribute("role");
	if (loginMemberId == null || loginMemberId.trim().isEmpty()) {
%>
<script>
	alert("로그인 후 글을 작성할 수 있습니다.");
	location.href = "<%= request.getContextPath() %>/index.jsp";
</script>
<%
		return;
	}

	Integer loginMemberIdx = null;
	Object sessionIdx = session.getAttribute("memberIdx");
	if (sessionIdx instanceof Integer) {
		loginMemberIdx = (Integer) sessionIdx;
	} else if (sessionIdx != null) {
		try {
			loginMemberIdx = Integer.parseInt(sessionIdx.toString());
		} catch (NumberFormatException ignored) {
			loginMemberIdx = null;
		}
	}

	if (loginMemberIdx == null) {
		memberDAO mDao = new memberDAO();
		loginMemberIdx = mDao.getMemberIdxByUserId(loginMemberId);
		if (loginMemberIdx != null) {
			session.setAttribute("memberIdx", loginMemberIdx);
		}
	}

	if (loginMemberIdx == null || loginMemberIdx <= 0) {
%>
<script>
	alert("회원 정보를 확인할 수 없습니다. 다시 로그인해주세요.");
	location.href = "<%= request.getContextPath() %>/index.jsp";
</script>
<%
		return;
	}

	String category = request.getParameter("category");
	if (category == null || category.trim().isEmpty()) {
		category = "FREE";
	}
	category = category.trim().toUpperCase();

	if (!"FREE".equals(category) && !"MATCH".equals(category) && !"NOTICE".equals(category)) {
		category = "FREE";
	}
	if ("NOTICE".equals(category) && !"ADMIN".equalsIgnoreCase(loginRole)) {
		category = "FREE";
	}

	Integer matchIdx = null;
	String matchIdxParam = request.getParameter("matchIdx");
	if (matchIdxParam != null && !matchIdxParam.trim().isEmpty()) {
		try {
			int parsed = Integer.parseInt(matchIdxParam.trim());
			if (parsed > 0) matchIdx = parsed;
		} catch (NumberFormatException ignored) {
			matchIdx = null;
		}
	}

	String title = request.getParameter("title");
	String content = request.getParameter("content");

	if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
%>
<script>
	alert("제목과 내용을 모두 입력해주세요.");
	history.back();
</script>
<%
		return;
	}

	title = title.trim();
	if (title.length() > 150) {
		title = title.substring(0, 150);
	}

	BoardDTO dto = new BoardDTO();
	dto.setMemberIdx(loginMemberIdx);
	dto.setMatchIdx(matchIdx);
	dto.setCategory(category);
	dto.setTitle(title);
	dto.setContent(content.trim());

	int result = new BoardDAO().insertBoard(dto);
	if (result > 0) {
%>
<script>
	alert("게시글이 등록되었습니다.");
	location.href = "boardList.jsp";
</script>
<%
	} else {
%>
<script>
	alert("게시글 등록에 실패했습니다. DB 연결 및 시퀀스/테이블을 확인해주세요.");
	history.back();
</script>
<%
	}
%>