<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.member.memberDAO" %>
<%@ page import="com.project2.board.BoardDAO, com.project2.board.BoardDTO" %>
<%@ page import="com.project2.match.MatchDAO, com.project2.match.MatchDTO" %>
<%
    String ctx = request.getContextPath();

    // index.jsp와 동일한 세션 키 이름 사용
    String memberId = (String) session.getAttribute("memberId");
    String nickname = (String) session.getAttribute("nickname");
    String role     = (String) session.getAttribute("role");

    // 비로그인 상태면 현재 주소를 redirect로 넘겨 로그인 페이지로 이동
    if (memberId == null || memberId.trim().isEmpty()) {
        String currentUri = request.getRequestURI();
        String query = request.getQueryString();
        String returnUrl = (query != null && !query.isEmpty()) ? currentUri + "?" + query : currentUri;
        String loginRedirectUrl = ctx + "/member/login.jsp?redirect=" + URLEncoder.encode(returnUrl, "UTF-8");
%>
        <script>
            alert("로그인이 필요한 페이지입니다.");
            location.href = "<%= loginRedirectUrl %>";
        </script>
<%
        return;
    }

    if (nickname == null || nickname.trim().isEmpty()) nickname = memberId;
    if (role == null || role.trim().isEmpty()) role = "USER";

    // 변수명 충돌 방지용 member_id
    String member_id = memberId;
    List myReservations = Collections.emptyList();
    try {
        memberDAO mDao = new memberDAO();
        List fetched = mDao.getMyReservations(member_id);
        if (fetched != null) {
            myReservations = fetched;
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    List<BoardDTO> myBoards = Collections.emptyList();
    try {
        BoardDAO bDao = new BoardDAO();
        List<BoardDTO> fetchedBoards = bDao.getBoardsByMemberId(member_id);
        if (fetchedBoards != null) {
            myBoards = fetchedBoards;
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    long nowMs = System.currentTimeMillis();

    // 경기 번호 -> 경기 정보 맵 (match-chip 표시용)
    Map<Integer, MatchDTO> matchMap = new HashMap<Integer, MatchDTO>();
    try {
        MatchDAO matDao = new MatchDAO();
        ArrayList<MatchDTO> matchList = matDao.MatchAllList();
        if (matchList != null) {
            for (MatchDTO m : matchList) {
                matchMap.put(m.getMatchIdx(), m);
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    SimpleDateFormat matchFmt = new SimpleDateFormat("MM/dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 마이페이지</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/All.css">
<style>
    .mypage-shell {
        width: calc(100% - 32px);
        max-width: 1200px;
        margin: 16px auto 0;
    }
    .profile-box {
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 20px;
    }
    .profile-info {
        display: flex;
        align-items: center;
        gap: 18px;
    }
    .profile-avatar {
        width: 64px;
        height: 64px;
        border-radius: 50%;
        background-color: #1a2233;
        border: 2px solid #c8aa6e;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 24px;
        font-weight: bold;
        color: #c8aa6e;
    }
    .profile-name {
        font-size: 20px;
        font-weight: bold;
        color: #f0e6d2;
        display: flex;
        align-items: center;
        gap: 8px;
    }
    .profile-id {
        font-size: 13px;
        color: #8892a4;
        margin-top: 4px;
    }
    .profile-actions {
        display: flex;
        gap: 8px;
    }
    .match-chip {
        display: inline-block;
        margin-left: 6px;
        padding: 2px 8px;
        font-size: 11px;
        font-weight: 600;
        color: #b7ff2b;
        background: rgba(183, 255, 43, 0.12);
        border: 1px solid rgba(183, 255, 43, 0.45);
        border-radius: 999px;
        vertical-align: middle;
        white-space: nowrap;
    }
        /* 게임명 뱃지 (기본: 알약/동그라미 느낌 + 형광 테두리) */
    .game-chip {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 3px 10px;
        margin-right: 7px;
        border-radius: 999px;
        font-size: 11.5px;
        font-weight: 700;
        letter-spacing: 0.2px;
        line-height: 1.2;
        vertical-align: middle;
        white-space: nowrap;
        border: 1px solid rgba(200, 170, 110, 0.55);
        background: rgba(200, 170, 110, 0.14);
        color: #f0e6d2;
        box-shadow: 0 0 10px rgba(200, 170, 110, 0.22);
    }

    /* 앞쪽 작은 점(동그라미 포인트) */
    .game-chip::before {
        content: "";
        width: 6px;
        height: 6px;
        border-radius: 50%;
        background: currentColor;
        box-shadow: 0 0 6px currentColor;
    }

    /* 종목별 형광 컬러 */
    .game-chip.game-lol {
        color: #5ef2ff;
        background: rgba(94, 242, 255, 0.12);
        border-color: rgba(94, 242, 255, 0.55);
        box-shadow: 0 0 12px rgba(94, 242, 255, 0.28);
    }

    .game-chip.game-val {
        color: #ff6b8b;
        background: rgba(255, 107, 139, 0.13);
        border-color: rgba(255, 107, 139, 0.55);
        box-shadow: 0 0 12px rgba(255, 107, 139, 0.28);
    }

    .game-chip.game-fc {
        color: #7dff9b;
        background: rgba(125, 255, 155, 0.12);
        border-color: rgba(125, 255, 155, 0.52);
        box-shadow: 0 0 12px rgba(125, 255, 155, 0.25);
    }
</style>
</head>
<body>
    <jsp:include page="/duoheader.jsp" />

    <main class="container mypage-shell">
        <h1 class="page-title">마이페이지</h1>

        <!-- 1. 내 정보 카드 -->
        <section class="card profile-box mb-20">
            <div class="profile-info">
                <div class="profile-avatar">
                    <%= nickname.substring(0, 1) %>
                </div>
                <div>
                    <div class="profile-name">
                        <%= nickname %>님
                        <% if ("ADMIN".equalsIgnoreCase(role)) { %>
                            <span class="badge badge-admin">ADMIN</span>
                        <% } else { %>
                            <span class="badge badge-gold">USER</span>
                        <% } %>
                    </div>
                    <div class="profile-id">아이디: <%= memberId %></div>
                </div>
            </div>
            <div class="profile-actions">
                <a href="memberEdit.jsp" class="btn btn-secondary btn-sm">정보 수정</a>
                <a href="<%= ctx %>/member/logout.jsp" class="btn btn-danger btn-sm">로그아웃</a>
            </div>
        </section>

        <!-- 2. 내 좌석 예매 내역 -->
        <section class="mb-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내 좌석 예매 내역</h2>
                <a href="/Semi2-eSports/seat/matchSelect.jsp" class="btn btn-blue btn-sm">새 예매하기</a>
            </div>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 10%;">번호</th>
                        <th style="width: 30%;">경기명</th>
                        <th style="width: 18%;">경기 일시</th>
                        <th style="width: 14%;">좌석</th>
                        <th style="width: 14%;">상태</th>
                        <th style="width: 14%;">관리</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (myReservations == null || myReservations.isEmpty()) { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 20px; color: #8892a4;">
                                예매한 좌석 내역이 없습니다.
                            </td>
                        </tr>
                    <% } else {
                        for (int i = 0; i < myReservations.size(); i++) {
                            Map res = (Map) myReservations.get(i);
                            Object resIdx = res.get("RES_IDX");
                            Object gameName = res.get("GAME_NAME");
                            Object matchDateObj = res.get("MATCH_DATE");
                            String matchDateStr = (matchDateObj instanceof java.util.Date)
                                ? sdf.format((java.util.Date) matchDateObj)
                                : "-";
                            boolean isPastMatch = (matchDateObj instanceof java.util.Date)
                                && (((java.util.Date) matchDateObj).getTime() <= nowMs);
                            Object seatCode = res.get("SEAT_CODE");
                            Object status = res.get("STATUS");
                    %>
                        <tr>
                            <td><%= resIdx %></td>
					<%
							    Object matchTitleObj = res.get("MATCH_TITLE");
							    Object gameNameObj   = res.get("GAME_NAME");
							
							    String displayMatchTitle = (matchTitleObj != null && !matchTitleObj.toString().trim().isEmpty())
							        ? matchTitleObj.toString().trim()
							        : (gameNameObj != null && !gameNameObj.toString().trim().isEmpty()
							            ? gameNameObj.toString().trim()
							            : ("경기 #" + res.get("MATCH_IDX")));
							
							    String gameNameStr = (gameNameObj != null) ? gameNameObj.toString().trim() : "";
							    String chipClass = "game-chip";
							    String lowerGame = gameNameStr.toLowerCase();
							    if (gameNameStr.contains("리그") || gameNameStr.contains("롤") || lowerGame.contains("league")) {
							        chipClass += " game-lol";
							    } else if (gameNameStr.contains("발로란트") || lowerGame.contains("val")) {
							        chipClass += " game-val";
							    } else if (lowerGame.contains("fc") || gameNameStr.contains("피파")) {
							        chipClass += " game-fc";
							    }
							
							    String vsText = displayMatchTitle;
							    if (!gameNameStr.isEmpty() && displayMatchTitle.startsWith(gameNameStr)) {
							        vsText = displayMatchTitle.substring(gameNameStr.length()).trim();
							    }
							%>
							<td class="text-left">
							    <% if (!gameNameStr.isEmpty()) { %>
							        <span class="<%= chipClass %>"><%= gameNameStr %></span>
							    <% } %>
							    <span><%= !vsText.isEmpty() ? vsText : displayMatchTitle %></span>
							</td>


                            <td><%= matchDateStr %></td>
                            <td><%= seatCode != null ? seatCode : res.get("SEAT_IDX") %></td>
                            <td><span class="badge badge-blue"><%= status != null ? status : "예매완료" %></span></td>
                            <td>
                                <% if (!isPastMatch) { %>
                                    <button type="button" class="btn btn-danger btn-sm"
                                            onclick="if(confirm('예매를 취소하시겠습니까?')) location.href='reserveCancel.jsp?idx=<%= resIdx %>';">
                                        취소
                                    </button>
                                <% } else { %>
                                    <span style="color: #8892a4; font-size: 12px;">-</span>
                                <% } %>
                            </td>
                        </tr>
                    <%  }
                       } %>
                </tbody>
            </table>
        </section>

        <!-- 3. 내가 작성한 게시글 -->
        <section class="mt-20">
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <h2 class="sub-title">내가 작성한 게시글</h2>
                
                <a href="<%= ctx %>/board/boardWrite.jsp" class="btn btn-primary btn-sm">글쓰기</a>
            </div>
            <table class="table">
                <thead>
                    <tr>
                        <th style="width: 8%;">번호</th>
                        <th style="width: 12%;">말머리</th>
                        <th>제목</th>
                        <th style="width: 10%;">조회수</th>
                        <th style="width: 10%;">좋아요</th>
                        <th style="width: 16%;">작성일</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (myBoards == null || myBoards.isEmpty()) { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 20px; color: #8892a4;">
                                작성한 게시글이 없습니다.
                            </td>
                        </tr>
                    <% } else {
                        for (BoardDTO b : myBoards) {
                            String cat = b.getCategory();
                            String catClass = "cat-free";
                            if ("NOTICE".equals(cat)) catClass = "cat-notice";
                            else if ("MATCH".equals(cat)) catClass = "cat-match";

                            String matchLabel = null;
                            if (b.getMatchIdx() != null) {
                                MatchDTO matched = matchMap.get(b.getMatchIdx());
                                if (matched != null) {
                                    String dStr = (matched.getMatchDate() != null) ? matchFmt.format(matched.getMatchDate()) : "";
                                    String t1 = (matched.getTeam1Name() != null) ? matched.getTeam1Name() : "";
                                    String t2 = (matched.getTeam2Name() != null) ? matched.getTeam2Name() : "";
                                    matchLabel = (dStr.isEmpty() ? "" : dStr + " ") + t1 + " vs " + t2;
                                } else {
                                    matchLabel = "경기 #" + b.getMatchIdx();
                                }
                            }
                    %>
                        <tr>
                            <td><%= b.getBoardIdx() %></td>
                            <td><span class="cat-pill <%= catClass %>"><%= cat != null ? cat : "-" %></span></td>
                            <td class="text-left">
                                <a href="<%= ctx %>/board/boardContent.jsp?boardIdx=<%= b.getBoardIdx() %>">
                                    <%= b.getTitle() %>
                                </a>
                                <% if (matchLabel != null) { %>
                                    <span class="match-chip"><%= matchLabel %></span>
                                <% } %>
                            </td>
                            <td><%= b.getHitCnt() %></td>
                            <td><%= b.getLikeCnt() %></td>
                            <td><%= b.getRegDate() %></td>
                        </tr>
                    <%  }
                       } %>
                </tbody>
            </table>
        </section>
    </main>

    <jsp:include page="/duofooter.jsp" />

</body>
</html>