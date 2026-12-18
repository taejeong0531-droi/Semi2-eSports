<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.board.*" %>
<%
	request.setCharacterEncoding("UTF-8");

	Integer loginMemberIdx = (Integer) session.getAttribute("loginMemberIdx");
	String loginRole = (String) session.getAttribute("loginRole");
	if (loginMemberIdx == null) {
%>
<script>
	alert("로그인 후 글을 작성할 수 있습니다.");
	location.href = "<%= request.getContextPath() %>/login.jsp";
</script>
<%
		return;
	}

	String category = request.getParameter("category");
	if (category == null || category.trim().isEmpty()) category = "CHEER";
	category = category.trim().toUpperCase();

	if ("NOTICE".equals(category) && !"ADMIN".equalsIgnoreCase(loginRole)) {
		category = "CHEER";
	}

	Integer matchIdx = null;
	String matchIdxParam = request.getParameter("match_idx");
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

	BoardDTO dto = new BoardDTO();
	dto.setMemberIdx(loginMemberIdx);
	dto.setMatchIdx(matchIdx);
	dto.setCategory(category);
	dto.setTitle(title.trim());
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