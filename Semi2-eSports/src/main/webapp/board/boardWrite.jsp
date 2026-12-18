<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	request.setCharacterEncoding("UTF-8");

	Integer loginMemberIdx=(Integer)session.getAttribute("loginMemberIdx");
	String loginRole=(String) session.getAttribute("loginRole");
	if(loginMemberIdx==null) {
%>
<script>
	alert("로그인 후 글을 작성할 수 있습니다.");
	location.href="<%=request.getContextPath() %>/login.jsp";
</script>
<%
		return;
	}
	boolean isAdmin="ADMIN".equalsIgnoreCase(loginRole);
%>
<!DOCTYPE html>
<html lang="ko">
<head>
	<meta charset="UTF-8">
	<title>글쓰기 - 통합 커뮤니티</title>
	<link rel="stylesheet" href="<%= request.getContextPath() %>/css/community.css">
	<style>
		.es-form-card { background:#131924; border:1px solid #222b3a; border-radius:14px; padding:26px 28px; }
		.es-field { margin-bottom:18px; }
		.es-field label { display:block; font-size:13px; font-weight:700; color:#d5deee; margin-bottom:8px; }
		.es-field select, .es-field input[type="text"], .es-field textarea {
			width:100%; box-sizing:border-box; border-radius:8px; border:1px solid #222b3a;
			background:#0b0f17; color:#e6edf7; font-size:14px; font-family:inherit;
		}
		.es-field select, .es-field input[type="text"] { height:42px; padding:0 12px; }
		.es-field textarea { min-height:220px; padding:12px; resize:vertical; }
		.es-form-btns { display:flex; justify-content:flex-end; gap:10px; margin-top:20px; }
		.es-btn-cancel {
			display:inline-flex; align-items:center; height:40px; padding:0 16px; border-radius:8px;
			border:1px solid #2d3b52; background:#18202e; color:#d5deee; text-decoration:none; font-size:14px; font-weight:600;
		}
	</style>
</head>
<body style="background:#0b0f17; margin:0;">
	<div class="es-comm-wrap">
		<div class="es-hero-card">
			<div>
				<div class="es-eyebrow">NEW POST · ANONYMOUS(<%="익명"+loginMemberIdx %>)</div>
				<h2 class="es-hero-title">커뮤니티 글쓰기</h2>
				<p class="es-hero-sub">게시글은 <strong>익명<%=loginMemberIdx %></strong>로 등록됩니다.</p>
			</div>
			<a href="boardList.jsp" class="es-btn-cancel">목록으로</a>
		</div>

		<div class="es-form-card">
			<form action="boardWrite_ok.jsp" method="post">
				<div class="es-field">
					<label for="category">말머리</label>
					<select id="category" name="category" required>
						<option value="CHEER">경기응원</option>
						<option value="QNA">문의</option>
						<%if(isAdmin) { %>
							<option value="NOTICE">공지</option>
						<%} %>
					</select>
				</div>

				<div class="es-field">
					<label for="match_idx">연동 경기 번호 (선택)</label>
					<input type="text" id="match_idx" name="match_idx" placeholder="특정 경기와 연결하려면 경기 번호(예: 1) 입력, 없으면 비워두세요">
				</div>

				<div class="es-field">
					<label for="title">제목</label>
					<input type="text" id="title" name="title" maxlength="200" placeholder="제목을 입력하세요" required>
				</div>

				<div class="es-field">
					<label for="content">내용</label>
					<textarea id="content" name="content" placeholder="내용을 입력하세요" required></textarea>
				</div>

				<div class="es-form-btns">
					<a href="boardList.jsp" class="es-btn-cancel">취소</a>
					<button type="submit" class="es-btn-lime">등록하기</button>
				</div>
			</form>
		</div>
	</div>
</body>
</html>