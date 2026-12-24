<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.project2.seat.seatDAO, com.project2.match.MatchDTO" %>
<%@ page import="java.util.*, java.text.SimpleDateFormat, com.project2.seat.seatDAO, com.project2.match.MatchDTO, com.project2.team.TeamDAO, com.project2.team.TeamDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    String ctx = request.getContextPath();

    // 게임 선택 파라미터 수신 (최초 진입 시 null -> 경기 일정 영역 숨김)
    String game_idx = request.getParameter("game");
    boolean isGameSelected = ("1".equals(game_idx) || "2".equals(game_idx));

    List<MatchDTO> matchList = new ArrayList<>();
    if (isGameSelected) {
        seatDAO dao = new seatDAO();
        matchList = dao.getMatchesByGame(Integer.parseInt(game_idx));
    }

    // 1. 경기 번호(matchId) 결정
    String matchIdParam = request.getParameter("matchId");
    Object matchIdAttr = request.getAttribute("matchId");
    String matchId = (matchIdAttr != null) ? String.valueOf(matchIdAttr)
                   : (matchIdParam != null && !matchIdParam.trim().isEmpty() ? matchIdParam.trim() : "1");

    @SuppressWarnings("unchecked")
    Set<String> reservedSeats = (Set<String>) request.getAttribute("reservedSeats");
    if (reservedSeats == null) reservedSeats = new HashSet<>();

    @SuppressWarnings("unchecked")
    Set<String> blockedSeats = (Set<String>) request.getAttribute("blockedSeats");
    if (blockedSeats == null) blockedSeats = new HashSet<>();

    @SuppressWarnings("unchecked")
    Map<String, String> reserverMap = (Map<String, String>) request.getAttribute("reserverMap");
    if (reserverMap == null) reserverMap = new HashMap<>();

    String msg = request.getParameter("msg");
    String err = request.getParameter("err");

    String[] rows = {"A","B","C","D","E"," ","F","G","H","I","J","K","L","M"};
    
    Map<Integer, String> teamNameMap = new HashMap<>();
    SimpleDateFormat matchFmt = new SimpleDateFormat("MM/dd HH:mm");
    if (isGameSelected) {
        seatDAO dao = new seatDAO();
        matchList = dao.getMatchesByGame(Integer.parseInt(game_idx));

        TeamDAO teamDao = new TeamDAO();
        ArrayList<TeamDTO> teamList = teamDao.TeamNameList();
        if (teamList != null) {
            for (TeamDTO td : teamList) {
                if (td.getTeam_name() != null) {
                    teamNameMap.put(td.getTeam_idx(), td.getTeam_name().trim());
                }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>관리자 좌석 관리 (seatManage)</title>
<link rel="stylesheet" href="<%= ctx %>/css/seat.css">
<style>
    *, *::before, *::after { box-sizing: border-box; }
    body {
        margin: 0;
        padding: 0 0 48px;
        font-family: 'Malgun Gothic', sans-serif;
        background: #070a0f;
        color: #e6edf7;
    }
    .container {
        width: calc(100% - 32px);
        max-width: 1200px;
        margin: 16px auto 0;
    }

    /* 관리자 페이지 스타일 헤더 & 관리 메뉴 */
    .admin-header-box {
        background-color: #161a24;
        border: 1px solid #c8aa6e;
        padding: 15px 20px;
        margin-bottom: 12px;
        text-align: center;
    }
    .admin-header-box h1 {
        margin: 0 0 8px 0;
        font-size: 22px;
        color: #f0e6d2;
    }
    .admin-badge {
        background-color: #e2012d;
        color: #ffffff;
        font-size: 12px;
        padding: 2px 6px;
        margin-right: 8px;
        vertical-align: middle;
    }
    .admin-header-links {
        display: inline-flex;
        gap: 14px;
        flex-wrap: wrap;
        justify-content: center;
    }
    .admin-home-link {
        color: #ffffff;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-home-link:hover {
        color: #c8aa6e;
    }
    .admin-nav-box {
        background-color: #161a24;
        border: 1px solid #333333;
        padding: 16px 20px;
        margin-bottom: 16px;
    }
    .admin-nav-title {
        margin: 0 0 12px 0;
        font-size: 16px;
        color: #c8aa6e;
    }
    .admin-menu-list {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
        align-items: center;
    }
    .admin-menu-btn {
        display: inline-block;
        padding: 10px 16px;
        background-color: #232a3a;
        border: 1px solid #555555;
        color: #ffffff;
        text-decoration: none;
        font-size: 14px;
    }
    .admin-menu-btn:hover {
        background-color: #2e374d;
        border-color: #c8aa6e;
    }
    .admin-menu-btn.is-active {
        background-color: #2e374d;
        border-color: #c8aa6e;
    }

    .filter-bar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 12px;
        background: #101726;
        border: 1px solid #2b3a55;
        padding: 14px 20px;
        border-radius: 12px;
        margin-bottom: 16px;
    }
    .controls {
        display: flex;
        align-items: center;
        gap: 10px;
        flex-wrap: wrap;
    }
    .controls select, .controls button, .controls a {
        height: 36px;
        padding: 0 12px;
        border-radius: 8px;
        font-size: 13px;
        font-weight: 700;
        border: 1px solid #2b3a55;
        background: #141e30;
        color: #eef2f7;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        cursor: pointer;
    }
    .controls select:hover, .controls button:hover, .controls a:hover {
        border-color: #c8aa6e;
        color: #c8aa6e;
    }
    .alert {
        padding: 12px 16px;
        border-radius: 10px;
        margin-bottom: 16px;
        font-size: 13px;
        font-weight: 700;
        background: rgba(37, 99, 235, 0.18);
        border: 1px solid rgba(96, 165, 250, 0.45);
        color: #bfdbfe;
    }
    .alert.error {
        background: rgba(239, 68, 68, 0.18);
        border-color: rgba(248, 113, 113, 0.45);
        color: #fecaca;
    }

    /* 바깥 좌석 박스 다크 통일 */
    .booking-wrap,
    .container .booking-wrap {
        max-width: 100%;
        background: #0f1622 !important;
        border: 1px solid #1e293b !important;
        color: #e6edf7 !important;
        box-shadow: 0 12px 30px rgba(0, 0, 0, 0.45) !important;
    }
    .booking-wrap .stadium {
        background: #0b1018 !important;
        border-color: #29364a !important;
    }
    .booking-wrap .entrance {
        background: #141e30 !important;
        border: 1px solid #2b3a55 !important;
        color: #cbd5e1 !important;
    }

    /* 범례 */
    .legend {
        display: flex;
        gap: 18px;
        flex-wrap: wrap;
        padding: 12px 20px;
        border-radius: 12px;
        margin-bottom: 16px;
        font-size: 13px;
        font-weight: 700;
        color: #cbd5e1;
    }
    .legend-item {
        display: inline-flex;
        align-items: center;
        gap: 7px;
    }
    .box-available { background: #3fa9f5; }
    .box-blocked { background: #1e293b; border: 1px dashed #64748b; }
    .box-reserved { background: #334155; border: 1px solid #64748b; }
    .box-staged { background: #f59e0b; border: 2px dashed #92400e; }

    .seat:hover { transform: scale(1.08); }
    .seat.blocked {
        background: #1e293b;
        border: 1px dashed #64748b;
        cursor: pointer;
    }
    .seat.reserved {
        background: #334155;
        border: 1px solid #64748b;
        cursor: pointer;
    }
    .seat.staged {
        background: #f59e0b;
        box-shadow: 0 0 0 2px #92400e inset;
    }
    .seat.cart-selected { box-shadow: 0 0 0 3px #ef4444; }

    /* 하단 2단 패널 */
    .bottom-panels {
        display: grid;
        grid-template-columns: 1fr 1.2fr;
        gap: 18px;
        margin-top: 18px;
    }
    @media (max-width: 900px) {
        .bottom-panels { grid-template-columns: 1fr; }
    }
    .panel {
        background: #101726;
        border: 1px solid #2b3a55;
        border-radius: 12px;
        padding: 20px 22px;
        box-shadow: 0 8px 24px rgba(0, 0, 0, 0.35);
    }
    .panel h2 {
        margin: 0 0 12px;
        font-size: 16px;
        font-weight: 800;
        color: #f1f5f9;
    }
    .staged-list {
        min-height: 70px;
        max-height: 180px;
        overflow-y: auto;
        font-size: 13px;
        margin-bottom: 14px;
        padding: 10px;
        background: #0b1018;
        border: 1px solid #1e293b;
        border-radius: 8px;
    }
    .staged-chip {
        display: inline-block;
        margin: 3px;
        padding: 4px 8px;
        border-radius: 6px;
        background: rgba(245, 158, 11, 0.18);
        border: 1px solid rgba(245, 158, 11, 0.5);
        color: #fcd34d;
        font-weight: 700;
        font-size: 12px;
    }
    .panel-actions {
        display: flex;
        gap: 10px;
        justify-content: flex-end;
    }
    .btn-reset {
        background: #141e30;
        color: #cbd5e1;
        border: 1px solid #334155;
        padding: 9px 14px;
        border-radius: 8px;
        font-weight: 700;
        font-size: 13px;
        cursor: pointer;
    }
    .btn-reset:hover { border-color: #64748b; color: #ffffff; }
    .btn-save {
        background: #2563eb;
        color: #ffffff;
        border: none;
        padding: 9px 18px;
        border-radius: 8px;
        font-weight: 700;
        font-size: 13px;
        cursor: pointer;
    }
    .btn-save:disabled { opacity: 0.45; cursor: not-allowed; }
    .cart-item {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 10px 12px;
        background: #0b1018;
        border: 1px solid #29364a;
        border-radius: 10px;
        margin-bottom: 8px;
        gap: 10px;
    }
    .cart-meta { font-size: 13px; }
    .cart-seat { font-weight: 800; color: #60a5fa; margin-right: 8px; }
    .cart-user { color: #cbd5e1; font-weight: 700; }
    .btn-cancel-res {
        background: #ef4444;
        color: #ffffff;
        border: none;
        padding: 6px 12px;
        border-radius: 7px;
        font-size: 12px;
        font-weight: 700;
        cursor: pointer;
    }
    .btn-cancel-res:hover { background: #dc2626; }
    .btn-cancel-res:disabled { opacity: 0.45; cursor: not-allowed; }
    .muted { color: #94a3b8; font-size: 13px; }
</style>
</head>
<body>

<div class="container">
    <div class="admin-header-box">
        <h1><span class="admin-badge">ADMIN</span>Semi2 eSports 관리자 페이지</h1>
        <div class="admin-header-links">
            <a href="<%= ctx %>/index.jsp" class="admin-home-link">[ 메인 화면으로 돌아가기 ]</a>
            <a href="<%= ctx %>/admin/admin.jsp" class="admin-home-link">[ 관리자 페이지로 돌아가기 ]</a>
        </div>
    </div>

    <div class="admin-nav-box">
        <h2 class="admin-nav-title">관리 메뉴</h2>
        <div class="admin-menu-list">
            <a href="<%= ctx %>/admin/match/Match.jsp" class="admin-menu-btn">대회 / 경기 관리</a>
            <a href="<%= ctx %>/admin/player/PlayerAdd.jsp" class="admin-menu-btn">팀 관리</a>
            <a href="<%= ctx %>/admin/ranking/RankingAdd.jsp" class="admin-menu-btn">랭킹 관리</a>
            <a href="<%= ctx %>/seat/seatManage.jsp" class="admin-menu-btn is-active">좌석 예매 현황 &amp; 수정</a>
            <a href="<%= ctx %>/admin/board/boardManage.jsp" class="admin-menu-btn">커뮤니티 관리</a>
        </div>
    </div>

    <div class="filter-bar">
        <div class="controls">
            <form method="get" action="<%= ctx %>/seat/seatManage.jsp" style="margin:0; display:inline-flex; gap:8px;">
                <select id="game" name="game" onchange="this.form.submit()">
                    <option value="" <%= !isGameSelected ? "selected" : "" %>>-- 선택 --</option>
                    <option value="1" <%= "1".equals(game_idx) ? "selected" : "" %>>리그 오브 레전드</option>
                    <option value="2" <%= "2".equals(game_idx) ? "selected" : "" %>>발로란트</option>
                </select>
            </form>

            <div class="controls" <%= !isGameSelected ? "hidden" : "" %>>
                <form method="get" action="<%= ctx %>/seatManage" style="margin:0;">
                    <input type="hidden" name="game" value="<%= request.getParameter("game") != null && !"null".equals(request.getParameter("game")) ? request.getParameter("game") : "" %>">
                    <select id="matchId" name="matchId" onchange="this.form.submit()" required>
                        <option value="" disabled <%= (matchIdParam == null || matchIdParam.trim().isEmpty()) ? "selected" : "" %>>-- 경기 선택 --</option>
                        <%
                            if (matchList != null && !matchList.isEmpty()) {
                                for (MatchDTO m : matchList) {
                                    String t1Name = (m.getTeam1Name() != null && !m.getTeam1Name().isBlank())
                                            ? m.getTeam1Name().trim()
                                            : teamNameMap.getOrDefault(m.getTeam1Idx(), "팀#" + m.getTeam1Idx());
                                    String t2Name = (m.getTeam2Name() != null && !m.getTeam2Name().isBlank())
                                            ? m.getTeam2Name().trim()
                                            : teamNameMap.getOrDefault(m.getTeam2Idx(), "팀#" + m.getTeam2Idx());
                                    String dateText = (m.getMatchDate() != null) ? matchFmt.format(m.getMatchDate()) : "";
                                    String label = m.getRoundName() + " (" + t1Name + " vs " + t2Name + " / " + dateText + ")";
                                    boolean isSelected = String.valueOf(m.getMatchIdx()).equals(matchId);
                        %>
                                    <option value="<%= m.getMatchIdx() %>" <%= isSelected ? "selected" : "" %>><%= label %></option>
                        <%
                                }
                            } else if (isGameSelected) {
                        %>
                                <option value="" disabled selected>등록된 경기 일정이 없습니다</option>
                        <%
                            }
                        %>
                    </select>
                </form>
            </div>
        </div>

        <div class="controls">
            <a href="<%= ctx %>/seat/seat/seatSelect?matchId=<%= matchId %>" target="_blank">사용자 화면 미리보기</a>
        </div>
    </div>

    <% if (msg != null && !msg.trim().isEmpty()) { %>
        <div class="alert"><%= msg %></div>
    <% } %>
    <% if (err != null && !err.trim().isEmpty()) { %>
        <div class="alert error"><%= err %></div>
    <% } %>

    <div class="booking-wrap">
        <div class="legend">
            <div class="legend-item"><span class="legend-box box-available"></span>예매 가능(클릭 시 불가로 임시변경)</div>
            <div class="legend-item"><span class="legend-box box-blocked"></span>예매 불가(클릭 시 가능으로 임시변경)</div>
            <div class="legend-item"><span class="legend-box box-staged"></span>미적용 변경 대기</div>
            <div class="legend-item"><span class="legend-box box-reserved"></span>예매 완료(클릭 시 취소 목록에 담기)</div>
        </div>

        <div class="stadium">
            <div class="seat-grid" id="seatGrid">
                <div class="mainstage">MAIN STAGE</div>

                <%
                    for (int r = 0; r < rows.length; r++) {
                        String rowLabel = rows[r];
                %>
                    <div class="row-label"><%= rowLabel %></div>
                <%
                        for (int c = 1; c <= 24; c++) {
                            String seatCode = rowLabel + "-" + c;

                            boolean isCameraOverlap = (r <= 4 && c >= 9 && c <= 14);
                            if (isCameraOverlap) continue;

                            boolean isEmptySpace = false;
                            if (r <= 4) {
                                if (c == 7 || c == 8 || (c >= 15 && c <= 18)) isEmptySpace = true;
                            } else if (r == 5) {
                                isEmptySpace = true;
                            } else if (r >= 6 && r <= 13) {
                                if (c == 5 || c == 6 || c == 19 || c == 20) isEmptySpace = true;
                            }

                            if (isEmptySpace) {
                %>
                                <div class="empty"></div>
                <%
                            } else {
                                boolean isReserved = reservedSeats.contains(seatCode);
                                boolean isBlocked = blockedSeats.contains(seatCode);

                                String baseStatus = isReserved ? "RESERVED" : (isBlocked ? "BLOCKED" : "AVAILABLE");
                                String statusClass = isReserved ? "reserved" : (isBlocked ? "blocked" : "");
                                String reserverName = isReserved ? (reserverMap.getOrDefault(seatCode, "예약자 정보 없음")) : "";
                %>
                                <button type="button"
                                        class="seat <%= statusClass %>"
                                        data-seat="<%= seatCode %>"
                                        data-base-status="<%= baseStatus %>"
                                        data-reserver="<%= reserverName %>"
                                        title="<%= seatCode %> (<%= baseStatus %>)"></button>
                <%
                            }
                        }
                    }
                %>

                <div></div>
                <% for (int c = 1; c <= 24; c++) { %>
                    <div class="col-label"><%= c %></div>
                <% } %>
            </div>

            <div class="entrance-bar">
                <div class="entrance">출입구</div>
                <div class="entrance">출입구</div>
            </div>
        </div>
    </div>

    <div class="bottom-panels">
        <div class="panel">
            <h2>좌석 상태 변경 대기 (<span id="panelStagedCount">0</span>건)</h2>
            <div class="staged-list" id="stagedList">
                <span class="muted">가능/불가 좌석을 클릭해 변경 사항을 담은 뒤 [변경사항 적용]을 누르세요.</span>
            </div>
            <form action="<%= ctx %>/seatManage" method="post" id="applySeatForm">
                <input type="hidden" name="action" value="apply">
                <input type="hidden" name="matchId" value="<%= matchId %>">
                <input type="hidden" name="changesJson" id="changesJsonInput" value="[]">
                <div class="panel-actions">
                    <button type="button" class="btn-reset" onclick="resetStagedChanges()">초기화</button>
                    <button type="submit" class="btn-save" id="panelApplyBtn" disabled>변경사항 적용</button>
                </div>
            </form>
        </div>

        <div class="panel">
            <h2>예약 취소 대기함 (<span id="cartCount">0</span>건)</h2>
            <div id="cancelCartList">
                <div class="muted">어두운 '예매 완료' 좌석을 클릭하면 이곳에 담깁니다.</div>
            </div>
            <form action="<%= ctx %>/seatManage" method="post" id="cancelBatchForm" style="margin-top:14px;">
                <input type="hidden" name="action" value="cancelBatch">
                <input type="hidden" name="game" value="<%= (game_idx != null) ? game_idx : "" %>">
                <input type="hidden" name="matchId" value="<%= matchId %>">
                <input type="hidden" name="seatCodes" id="cancelSeatCodesInput" value="">
                <div class="panel-actions">
                    <button type="button" class="btn-reset" onclick="resetCancelCart()">초기화</button>
                    <button type="submit" class="btn-cancel-res" id="batchCancelBtn" disabled>선택 예약 일괄 취소</button>
                </div>
            </form>
        </div>
    </div>

</div>

<jsp:include page="/duofooter.jsp" />

<script>
    const CONTEXT_PATH = "<%= ctx %>";
    const MATCH_ID = "<%= matchId %>";

    const stagedMap = new Map();
    const cancelCartMap = new Map();

    document.querySelectorAll(".seat").forEach(btn => {
        btn.addEventListener("click", () => {
            const seatCode = btn.dataset.seat;
            const baseStatus = btn.dataset.baseStatus;

            if (baseStatus === "RESERVED") {
                toggleCancelCart(seatCode, btn.dataset.reserver || "예약자 정보 없음", btn);
            } else {
                toggleStagedAvailability(seatCode, baseStatus, btn);
            }
        });
    });

    function toggleStagedAvailability(seatCode, baseStatus, btn) {
        if (stagedMap.has(seatCode)) {
            stagedMap.delete(seatCode);
            btn.classList.remove("staged");
        } else {
            const nextUsable = (baseStatus === "AVAILABLE") ? "N" : "Y";
            stagedMap.set(seatCode, {
                seatCode: seatCode,
                fromStatus: baseStatus,
                toUsable: nextUsable
            });
            btn.classList.add("staged");
        }
        renderStagedPanel();
    }

    function renderStagedPanel() {
        const count = stagedMap.size;
        document.getElementById("panelStagedCount").textContent = count;
        document.getElementById("panelApplyBtn").disabled = (count === 0);

        const listEl = document.getElementById("stagedList");
        if (count === 0) {
            listEl.innerHTML = '<span class="muted">가능/불가 좌석을 클릭해 변경 사항을 담은 뒤 [변경사항 적용]을 누르세요.</span>';
            document.getElementById("changesJsonInput").value = "[]";
            return;
        }

        const items = Array.from(stagedMap.values());
        listEl.innerHTML = items.map(item => {
            const labelText = item.toUsable === "N" ? "예매 불가(N)로 변경" : "예매 가능(Y)으로 변경";
            return '<span class="staged-chip">' + item.seatCode + ' → ' + labelText + '</span>';
        }).join("");

        document.getElementById("changesJsonInput").value = JSON.stringify(items);
    }

    function resetStagedChanges() {
        stagedMap.clear();
        document.querySelectorAll(".seat.staged").forEach(btn => btn.classList.remove("staged"));
        renderStagedPanel();
    }

    function toggleCancelCart(seatCode, reserver, btn) {
        if (cancelCartMap.has(seatCode)) {
            cancelCartMap.delete(seatCode);
            btn.classList.remove("cart-selected");
        } else {
            cancelCartMap.set(seatCode, { seatCode, reserver });
            btn.classList.add("cart-selected");
        }
        renderCancelCart();
    }

    function resetCancelCart() {
        cancelCartMap.clear();
        document.querySelectorAll(".seat.cart-selected").forEach(btn => btn.classList.remove("cart-selected"));
        renderCancelCart();
    }

    function renderCancelCart() {
        const listEl = document.getElementById("cancelCartList");
        const countEl = document.getElementById("cartCount");
        const codesInput = document.getElementById("cancelSeatCodesInput");
        const batchBtn = document.getElementById("batchCancelBtn");
        if (!listEl || !countEl) return;

        const count = cancelCartMap.size;
        countEl.textContent = count;

        const codes = Array.from(cancelCartMap.keys());
        if (codesInput) codesInput.value = codes.join(",");
        if (batchBtn) batchBtn.disabled = (count === 0);

        if (count === 0) {
            listEl.innerHTML = '<div class="muted">어두운 \'예매 완료\' 좌석을 클릭하면 이곳에 담깁니다.</div>';
            return;
        }

        listEl.innerHTML = "";
        cancelCartMap.forEach((info, seatCode) => {
            const row = document.createElement("div");
            row.className = "cart-item";

            const meta = document.createElement("div");
            meta.className = "cart-meta";
            meta.innerHTML = '<span class="cart-seat">' + escapeHtml(seatCode) + '</span>'
                           + '<span class="cart-user">예약자: ' + escapeHtml(info.reserver) + '</span>';

            const form = document.createElement("form");
            form.method = "post";
            form.action = CONTEXT_PATH + "/seatManage";
            form.style.margin = "0";
            form.onsubmit = () => confirm(seatCode + " (" + info.reserver + ") 좌석 예매를 취소하시겠습니까?");

            const actionInput = document.createElement("input");
            actionInput.type = "hidden";
            actionInput.name = "action";
            actionInput.value = "cancel";
            form.appendChild(actionInput);

            const gameInput = document.createElement("input");
            gameInput.type = "hidden";
            gameInput.name = "game";
            gameInput.value = "<%= (game_idx != null) ? game_idx : "" %>";
            form.appendChild(gameInput);

            const matchInput = document.createElement("input");
            matchInput.type = "hidden";
            matchInput.name = "matchId";
            matchInput.value = MATCH_ID;

            const seatInput = document.createElement("input");
            seatInput.type = "hidden";
            seatInput.name = "seatCode";
            seatInput.value = seatCode;

            const submitBtn = document.createElement("button");
            submitBtn.type = "submit";
            submitBtn.className = "btn-cancel-res";
            submitBtn.textContent = "예약 취소";

            form.appendChild(matchInput);
            form.appendChild(seatInput);
            form.appendChild(submitBtn);

            row.appendChild(meta);
            row.appendChild(form);
            listEl.appendChild(row);
        });

        const batchForm = document.getElementById("cancelBatchForm");
        if (batchForm) {
            batchForm.onsubmit = () => {
                if (cancelCartMap.size === 0) return false;
                return confirm("선택한 " + cancelCartMap.size + "개 좌석 예매를 모두 취소하시겠습니까?");
            };
        }
    }

    function escapeHtml(str) {
        return String(str)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;");
    }
</script>
</body>
</html>