<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.project2.comment.CommentDAO, com.project2.comment.CommentDTO, com.project2.member.memberDAO" %>
<%
	request.setCharacterEncoding("UTF-8");

	String loginMemberId = (String) session.getAttribute("memberId");
	if (loginMemberId == null || loginMemberId.trim().isEmpty()) {
%>
<script>
	alert("로그인 후 댓글을 작성할 수 있습니다.");
	location.href = "<%= request.getContextPath() %>/member/login.jsp";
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
			loginMemberIdx = Integer.parseInt(sessionIdx.toString().trim());
		} catch (NumberFormatException ignored) {
			loginMemberIdx = null;
		}
	}

	if (loginMemberIdx == null || loginMemberIdx <= 0) {
		memberDAO mDao = new memberDAO();
		loginMemberIdx = mDao.getMemberIdxByUserId(loginMemberId);
		if (loginMemberIdx != null && loginMemberIdx > 0) {
			session.setAttribute("memberIdx", loginMemberIdx);
		}
	}

	if (loginMemberIdx == null || loginMemberIdx <= 0) {
%>
<script>
	alert("회원 정보를 확인할 수 없습니다. 다시 로그인해주세요.");
	location.href = "<%= request.getContextPath() %>/member/login.jsp";
</script>
<%
		return;
	}

	int boardIdx = 0;
	try {
		boardIdx = Integer.parseInt(request.getParameter("boardIdx"));
	} catch (Exception e) {
		boardIdx = 0;
	}

	String content = request.getParameter("content");
	String pageParam = request.getParameter("page");
	String categoryParam = request.getParameter("category");

	if (boardIdx <= 0 || content == null || content.trim().isEmpty()) {
%>
<script>
	alert("댓글 내용을 입력해주세요.");
	history.back();
</script>
<%
		return;
	}

	CommentDTO dto = new CommentDTO();
	dto.setBoardIdx(boardIdx);
	dto.setMemberIdx(loginMemberIdx);
	dto.setContent(content.trim());

	int result = new CommentDAO().insertComment(dto);
	if (result > 0) {
		String redirectUrl = "boardContent.jsp?boardIdx=" + boardIdx;
		if (pageParam != null && !pageParam.isEmpty()) redirectUrl += "&page=" + pageParam;
		if (categoryParam != null) redirectUrl += "&category=" + categoryParam;
		response.sendRedirect(redirectUrl);
	} else {
%>
<script>
	alert("댓글 등록에 실패했습니다.");
	history.back();
</script>
<%
	}
%>