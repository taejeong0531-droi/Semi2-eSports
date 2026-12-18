<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.project2.board.*" %>
<%
	request.setCharacterEncoding("UTF-8");

	Integer loginMemberIdx=(Integer)session.getAttribute("loginMemberIdx");
	if(loginMemberIdx==null) {
%>
<script>
	alert("로그인 후 커뮤니티를 이용할 수 있습니다.");
	location.href="<%=request.getContextPath() %>/login.jsp";
</script>
<%
		return;
	}

	String category=request.getParameter("category");
	if(category==null||category.trim().isEmpty()) category="ALL";

	String searchType = request.getParameter("searchType");
	if(searchType==null||searchType.trim().isEmpty()) searchType="title";

	String keyword=request.getParameter("keyword");
	if(keyword==null) keyword="";

	int currentPage=1;
	try {
		if(request.getParameter("page")!=null) {
			currentPage=Integer.parseInt(request.getParameter("page"));
		}
	} catch (Exception e) {
		currentPage=1;
	}
	if (currentPage<1) currentPage=1;

	int pageSize=10;
	int startRow=(currentPage-1)*pageSize+1;
	int endRow=currentPage*pageSize;

	BoardDAO boardDAO=new BoardDAO();
	int totalCount=boardDAO.getBoardCount(category, searchType, keyword);
	int totalPage=(int) Math.ceil((double) totalCount/pageSize);
	if(totalPage<1) totalPage=1;

	List<BoardDTO> list=boardDAO.getBoardList(category, searchType, keyword, startRow, endRow);
	String encodedKeyword=java.net.URLEncoder.encode(keyword, "UTF-8");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
	<meta charset="UTF-8">
	<title>통합 커뮤니티 - eSports</title>
	<link rel="stylesheet" href="<%= request.getContextPath() %>/css/community.css">
	<style>
		.es-pagination { display:flex; justify-content:center; gap:6px; margin-top:22px; flex-wrap:wrap; }
		.es-pagination a, .es-pagination span {
			min-width:34px; height:34px; padding:0 10px; display:inline-flex; align-items:center; justify-content:center;
			border-radius:8px; background:#131924; border:1px solid #222b3a; color:#9aa6bd; text-decoration:none; font-size:13px; font-weight:700;
		}
		.es-pagination .current { background:#a3ff12; border-color:#a3ff12; color:#0b0f17; }
	</style>
</head>
<body style="background:#0b0f17; margin:0;">
	<div class="es-comm-wrap">
		<div class="es-hero-card">
			<div>
				<div class="es-eyebrow">SEASON 2026 · INTEGRATED COMMUNITY</div>
				<h2 class="es-hero-title">통합 커뮤니티</h2>
				<p class="es-hero-sub">모든 멤버가 익명(<%="익명"+loginMemberIdx %>)으로 참여하는 공지·경기응원·문의 공간입니다.</p>
			</div>
			<a href="boardWrite.jsp" class="es-btn-lime">+ 글쓰기</a>
		</div>

		<div class="es-toolbar">
			<div class="es-tabs">
				<a href="boardList.jsp?category=ALL" class="es-tab <%= "ALL".equalsIgnoreCase(category)?"active":"" %>">전체</a>
				<a href="boardList.jsp?category=NOTICE" class="es-tab <%="NOTICE".equalsIgnoreCase(category)?"active":"" %>">공지</a>
				<a href="boardList.jsp?category=CHEER" class="es-tab <%="CHEER".equalsIgnoreCase(category)?"active":"" %>">경기응원</a>
				<a href="boardList.jsp?category=QNA" class="es-tab <%="QNA".equalsIgnoreCase(category)?"active":"" %>">문의</a>
			</div>

			<form action="boardList.jsp" method="get" class="es-search">
				<input type="hidden" name="category" value="<%= category %>">
				<select name="searchType">
					<option value="title" <%="title".equals(searchType)?"selected":"" %>>제목</option>
					<option value="content" <%="content".equals(searchType)?"selected":"" %>>내용</option>
					<option value="writer" <%="writer".equals(searchType)?"selected":"" %>>작성자(익명)</option>
				</select>
				<input type="text" name="keyword" value="<%=keyword %>" placeholder="검색어 입력">
				<button type="submit" class="es-btn-lime">검색</button>
			</form>
		</div>

		<div class="es-board-box">
			<table class="es-board-table">
				<thead>
					<tr>
						<th style="width:70px;">번호</th>
						<th style="width:105px;">말머리</th>
						<th>제목</th>
						<th style="width:110px;">작성자</th>
						<th style="width:135px;">작성일</th>
						<th style="width:75px;">좋아요</th>
						<th style="width:75px;">조회</th>
					</tr>
				</thead>
				<tbody>
					<%if(list==null||list.isEmpty()) { %>
						<tr>
							<td colspan="7" style="padding:36px 12px; color:#8f9bb3;">등록된 게시글이 없습니다.</td>
						</tr>
						<% }else {
						    for(int i=0;i<list.size();i++) {
						        BoardDTO dto=list.get(i);
						
						        boolean isNotice="NOTICE".equalsIgnoreCase(dto.getCategory());
						        String badgeClass="es-badge-cheer";
						        String badgeLabel="경기응원";
						
						        if(isNotice) {
						            badgeClass="es-badge-notice";
						            badgeLabel="공지";
						        }else if("QNA".equalsIgnoreCase(dto.getCategory())) {
						            badgeClass="es-badge-qna";
						            badgeLabel="문의";
						        }
						%>
						<tr class="<%=isNotice?"notice-item":"" %>">
							<td><%=dto.getBoardIdx() %></td>
							<td><span class="es-badge <%=badgeClass %>"><%=badgeLabel %></span></td>
							<td class="title-col">
								<%if(dto.getMatchTitle()!=null&&!dto.getMatchTitle().trim().isEmpty()) { %>
									<span class="es-match-chip"><%=dto.getMatchTitle() %></span>
								<%} %>
								<a href="boardView.jsp?board_idx=<%=dto.getBoardIdx() %>" class="es-board-link">
									<%=dto.getTitle() %>
								</a>
								<%if(dto.getCommentCount()>0) { %>
									<span class="es-reply-cnt">[<%=dto.getCommentCount() %>]</span>
								<%} %>
							</td>
							<td>익명<%=dto.getMemberIdx() %></td>
							<td><%=dto.getRegDate() %></td>
							<td>♥ <%=dto.getLikeCount() %></td>
							<td><%=dto.getHitCnt() %></td>
						</tr>
					<%} } %>
				</tbody>
			</table>
		</div>

		<div class="es-pagination">
			<%for(int p=1;p<=totalPage;p++) {
				String qs="?category="+category+"&searchType="+searchType+"&keyword="+encodedKeyword+"&page="+p;
				if(p==currentPage) {
			%>
				<span class="current"><%=p %></span>
			<%}else { %>
				<a href="boardList.jsp<%=qs %>"><%=p %></a>
			<%} } %>
		</div>
	</div>
</body>
</html>