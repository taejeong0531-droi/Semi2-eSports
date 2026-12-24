<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String fCtx = request.getContextPath();
%>
<style type="text/css">
.site-footer {
    width: calc(100% - 32px);
    max-width: 1200px;
    margin: 16px auto 0;
    background: #101726;
    border: 1px solid #2b3a55;
    border-radius: 12px;
    color: #94a3b8;
    font-size: 13px;
    overflow: hidden;
}
.site-footer .footer-inner {
    padding: 18px 24px;
    display: flex;
    flex-direction: column;
    gap: 12px;
}
.site-footer .footer-top {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 16px;
    flex-wrap: wrap;
}
.site-footer .footer-brand {
    font-size: 15px;
    font-weight: 800;
    color: #eef2f7;
    letter-spacing: 0.4px;
}
.site-footer .footer-brand span {
    color: #c8aa6e;
}
.site-footer .footer-links {
    display: flex;
    align-items: center;
    gap: 16px;
    flex-wrap: wrap;
}
.site-footer .footer-links a {
    color: #cbd5e1;
    text-decoration: none;
    white-space: nowrap;
}
.site-footer .footer-links a:hover {
    color: #c8aa6e;
}
.site-footer .footer-bottom {
    padding-top: 12px;
    border-top: 1px solid rgba(148, 163, 184, 0.16);
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    flex-wrap: wrap;
    font-size: 12px;
    color: #64748b;
}
</style>

<footer class="site-footer">
    <div class="footer-inner">
        <div class="footer-top">
            <div class="footer-brand">Semi2<span>_eSports</span></div>
            <nav class="footer-links">
                <a href="<%= fCtx %>/index.jsp">홈</a>
                <a href="<%= fCtx %>/game/MatchSchedule.jsp">경기일정</a>
                <a href="<%= fCtx %>/ranking/ranking.jsp">랭킹</a>
                <a href="<%= fCtx %>/seat/matchSelect.jsp">예매하기</a>
                <a href="<%= fCtx %>/board/boardList.jsp">커뮤니티</a>
                <a href="<%= fCtx %>/board/boardList.jsp?category=NOTICE">공지</a>
            </nav>
        </div>
        <div class="footer-bottom">
            <span>&copy; 2026 Semi2-eSports Team Project. All rights reserved.</span>
            <span>KST · 경기 일정 · 좌석 예매 · 커뮤니티</span>
        </div>
    </div>
</footer>