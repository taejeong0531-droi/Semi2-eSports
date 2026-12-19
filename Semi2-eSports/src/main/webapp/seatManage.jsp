<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    String matchIdParam = request.getParameter("matchId");
    Object matchIdAttr = request.getAttribute("matchId");
    String matchId = (matchIdAttr != null) ? String.valueOf(matchIdAttr)
                   : (matchIdParam != null && !matchIdParam.trim().isEmpty() ? matchIdParam.trim() : "1");

    @SuppressWarnings("unchecked")
    Set<String> reservedSeats = (Set<String>) request.getAttribute("reservedSeats");
    if (reservedSeats == null) {
        // 테스트용 더미 데이터 (실제 운영 시 Servlet에서 request.setAttribute로 전달)
        reservedSeats = new HashSet<>(Arrays.asList("F-11", "F-12", "G-11", "H-12"));
    }

    @SuppressWarnings("unchecked")
    Set<String> blockedSeats = (Set<String>) request.getAttribute("blockedSeats");
    if (blockedSeats == null) {
        // 테스트용 더미 데이터 (실제 운영 시 Servlet에서 request.setAttribute로 전달)
        blockedSeats = new HashSet<>(Arrays.asList(
            "A-2","A-3","A-4","A-5","A-6",
            "B-2","B-3","B-4","B-5","B-6",
            "C-2","C-3","C-4","C-5","C-6",
            "D-2","D-3","D-4","D-5","D-6",
            "A-19","A-20","A-21","A-22","A-23",
            "B-19","B-20","B-21","B-22","B-23",
            "C-19","C-20","C-21","C-22","C-23",
            "D-19","D-20","D-21","D-22","D-23"
        ));
        for (int c = 1; c <= 24; c++) {
            blockedSeats.add("N-" + c);
        }
    }

    // 좌석코드 -> 예약자명 (실제 운영 시 Servlet에서 Map<String, String>으로 전달)
    @SuppressWarnings("unchecked")
    Map<String, String> reserverMap = (Map<String, String>) request.getAttribute("reserverMap");
    if (reserverMap == null) {
        reserverMap = new HashMap<>();
        reserverMap.put("F-11", "김민수");
        reserverMap.put("F-12", "이지은");
        reserverMap.put("G-11", "박서준");
        reserverMap.put("H-12", "최유나");
    }

    String msg = request.getParameter("msg");
    String err = request.getParameter("err");
    String[] rows = {"A","B","C","D","E"," ","F","G","H","I","J","K","L","M"};
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>관리자 좌석 관리 (seatManage)</title>
<link rel="stylesheet" href="css/seat.css">
<style>
    * { box-sizing: border-box; }
    body {
        margin: 0;
        padding: 24px 16px 48px;
        font-family: 'Malgun Gothic', sans-serif;
        background: #f4f5f9;
        color: #1e1b2e;
    }
    .container {
        max-width: 1120px;
        margin: 0 auto;
    }
    .top-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 12px;
        background: #ffffff;
        padding: 18px 24px;
        border-radius: 14px;
        box-shadow: 0 4px 16px rgba(24, 20, 44, 0.06);
        margin-bottom: 16px;
    }
    .top-header h1 {
        margin: 0;
        font-size: 21px;
        font-weight: 800;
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
        border: 1px solid #cbd5e1;
        background: #ffffff;
        color: #1e1b2e;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        cursor: pointer;
    }
    .btn-apply {
        background: #2563eb !important;
        color: #ffffff !important;
        border-color: #2563eb !important;
    }
    .btn-apply:disabled {
        opacity: 0.45;
        cursor: not-allowed;
    }
    .alert {
        padding: 12px 16px;
        border-radius: 10px;
        margin-bottom: 16px;
        font-size: 13px;
        font-weight: 700;
        background: #dbeafe;
        color: #1e40af;
    }
    .alert.error {
        background: #fee2e2;
        color: #b91c1c;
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
    }
    .legend-item {
        display: inline-flex;
        align-items: center;
        gap: 7px;
    }
    .box-available { background: #3fa9f5; }
    .box-blocked { background: #cbd5e1; }
    .box-reserved { background: #1e293b; }
    .box-staged { background: #f59e0b; border: 2px dashed #92400e; }
   
    .seat:hover {
        transform: scale(1.08);
    }
    .seat.blocked {
        background: #cbd5e1; /* 예매 불가(N) - 관리자 화면에서는 클릭 가능 */
    }
    .seat.reserved {
        background: #1e293b; /* 예매 완료 - 클릭 시 예약 취소 장바구니에 담김 */
    }
    .seat.staged {
        background: #f59e0b; /* 미적용 상태 변경 대기 중 */
        box-shadow: 0 0 0 2px #92400e inset;
    }
    .seat.cart-selected {
        box-shadow: 0 0 0 3px #ef4444;
    }

    /* 하단 2단 패널: 좌측 미적용 변경 적용바 / 우측 예약 취소 장바구니 */
    .bottom-panels {
        display: grid;
        grid-template-columns: 1fr 1.2fr;
        gap: 18px;
    }

    .panel {
        background: #ffffff;
        border-radius: 14px;
        padding: 20px 22px;
        box-shadow: 0 4px 16px rgba(24, 20, 44, 0.06);
    }
    .panel h2 {
        margin: 0 0 12px;
        font-size: 16px;
        font-weight: 800;
    }
    .staged-list {
        min-height: 70px;
        max-height: 180px;
        overflow-y: auto;
        font-size: 13px;
        margin-bottom: 14px;
        padding: 10px;
        background: #f8fafc;
        border-radius: 8px;
    }
    .staged-chip {
        display: inline-block;
        margin: 3px;
        padding: 4px 8px;
        border-radius: 6px;
        background: #fef3c7;
        color: #92400e;
        font-weight: 700;
        font-size: 12px;
    }
    .panel-actions {
        display: flex;
        gap: 10px;
        justify-content: flex-end;
    }
    .btn-reset {
        background: #f1f5f9;
        color: #334155;
        border: 1px solid #cbd5e1;
        padding: 9px 14px;
        border-radius: 8px;
        font-weight: 700;
        font-size: 13px;
        cursor: pointer;
    }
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
    .btn-save:disabled {
        opacity: 0.45;
        cursor: not-allowed;
    }

    /* 장바구니형 예약 취소 리스트 */
    .cart-item {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 10px 12px;
        border: 1px solid #e2e8f0;
        border-radius: 10px;
        margin-bottom: 8px;
        gap: 10px;
    }
    .cart-meta {
        font-size: 13px;
    }
    .cart-seat {
        font-weight: 800;
        color: #1d4ed8;
        margin-right: 8px;
    }
    .cart-user {
        color: #334155;
        font-weight: 700;
    }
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
    .btn-cancel-res:hover {
        background: #dc2626;
    }
    .muted {
        color: #64748b;
        font-size: 13px;
    }
</style>
</head>
<body>
<div class="container">

    <div class="top-header">
        <h1>좌석 상태 및 예약 관리</h1>
        <div class="controls">
            <form method="get" action="<%= request.getContextPath() %>/seatManage" style="margin:0; display:inline-flex; gap:8px;">
                <select name="matchId" onchange="this.form.submit()">
                    <option value="1" <%= "1".equals(matchId) ? "selected" : "" %>>1경기</option>
                    <option value="2" <%= "2".equals(matchId) ? "selected" : "" %>>2경기</option>
                    <option value="3" <%= "3".equals(matchId) ? "selected" : "" %>>3경기</option>
                </select>
            </form>
            <a href="<%= request.getContextPath() %>/seatSelect?matchId=<%= matchId %>" target="_blank">사용자 화면 미리보기</a>
            <button type="button" class="btn-apply" id="topApplyBtn" onclick="submitSeatChanges()" disabled>
                변경사항 적용 (<span id="topStagedCount">0</span>)
            </button>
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
                        if (isCameraOverlap) {
                            continue;
                        }

                        boolean isEmptySpace = false;
                        if (r <= 4) {
                            if ( c == 7 || c == 8 || (c >= 15 && c <= 18)) {
                                isEmptySpace = true;
                            }
                        } else if(r==5){
                            isEmptySpace = true;                           
                        } else if (r >= 5 && r <= 13) {
                            if (c == 5 || c == 6 || c == 19 || c == 20) {
                                isEmptySpace = true;
                            }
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
        <!-- 좌측: 예매 가능/불가 임시 변경 적용 패널 -->
        <div class="panel">
            <h2>좌석 상태 변경 대기 (<span id="panelStagedCount">0</span>건)</h2>
            <div class="staged-list" id="stagedList">
                <span class="muted">가능/불가 좌석을 클릭해 변경 사항을 담은 뒤 [변경사항 적용]을 누르세요.</span>
            </div>
            <form action="<%= request.getContextPath() %>/admin/seatApply" method="post" id="applySeatForm">
                <input type="hidden" name="matchId" value="<%= matchId %>">
                <input type="hidden" name="changesJson" id="changesJsonInput" value="[]">
                <div class="panel-actions">
                    <button type="button" class="btn-reset" onclick="resetStagedChanges()">초기화</button>
                    <button type="submit" class="btn-save" id="panelApplyBtn" disabled>변경사항 적용</button>
                </div>
            </form>
        </div>

        <!-- 우측: 예매 완료 좌석 장바구니형 취소 패널 -->
        <div class="panel">
            <h2>예약 취소 대기함 (<span id="cartCount">0</span>건)</h2>
            <div id="cancelCartList">
                <div class="muted">어두운 '예매 완료' 좌석을 클릭하면 이곳에 담깁니다.</div>
            </div>
        </div>
    </div>

</div>

<script>
    const CONTEXT_PATH = "<%= request.getContextPath() %>";
    const MATCH_ID = "<%= matchId %>";

    // seatCode -> { seatCode, fromStatus, toUsable ('Y' | 'N') }
    const stagedMap = new Map();
    // seatCode -> { seatCode, reserver }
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
            // 이미 임시 변경 큐에 있으면 원래대로 되돌림
            stagedMap.delete(seatCode);
            btn.classList.remove("staged");
        } else {
            // AVAILABLE('Y') -> 'N', BLOCKED('N') -> 'Y'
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
        document.getElementById("topStagedCount").textContent = count;
        document.getElementById("panelStagedCount").textContent = count;
        document.getElementById("topApplyBtn").disabled = (count === 0);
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

    function submitSeatChanges() {
        if (stagedMap.size === 0) return;
        document.getElementById("applySeatForm").submit();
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

    function renderCancelCart() {
        const listEl = document.getElementById("cancelCartList");
        document.getElementById("cartCount").textContent = cancelCartMap.size;

        if (cancelCartMap.size === 0) {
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
            form.action = CONTEXT_PATH + "/admin/reservationCancel";
            form.style.margin = "0";
            form.onsubmit = () => confirm(seatCode + " (" + info.reserver + ") 좌석 예매를 취소하시겠습니까?");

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