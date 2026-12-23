<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    String ctx = request.getContextPath();

    Object matchIdAttr = request.getAttribute("matchId");
    String matchId = (matchIdAttr != null)
            ? String.valueOf(matchIdAttr)
            : (request.getParameter("matchId") != null ? request.getParameter("matchId") : "1");

    @SuppressWarnings("unchecked")
    Set<String> reservedSeats = (Set<String>) request.getAttribute("reservedSeats");
    if (reservedSeats == null) reservedSeats = new HashSet<>();

    @SuppressWarnings("unchecked")
    Set<String> blockedSeats = (Set<String>) request.getAttribute("blockedSeats");
    if (blockedSeats == null) blockedSeats = new HashSet<>();

    String[] rows = {"A","B","C","D","E"," ","F","G","H","I","J","K","L","M"};
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>좌석 예매</title>
<<<<<<< Updated upstream
<link rel="stylesheet" href="css/seat.css">
=======
<link rel="stylesheet" href="<%= ctx %>/css/seat.css">
>>>>>>> Stashed changes
<style>
    *, *::before, *::after { box-sizing: border-box; }

    body {
        margin: 0;
        padding: 0 0 48px;
        font-family: 'Malgun Gothic', sans-serif;
        background-color: #070a0f;
        color: #e6edf7;
    }

    .seat-shell {
        width: calc(100% - 32px);
        max-width: 1200px;
        margin: 16px auto 0;
        padding: 28px 24px;
        background-color: #0b1018;
        border: 1px solid #1e293b;
        border-radius: 12px;
    }

    .booking-footer {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 22px;
        padding: 16px 20px;
        background: #0b1018;
        border: 1px solid #29364a;
        border-radius: 10px;
        flex-wrap: wrap;
        gap: 12px;
    }
    .selected-info {
        font-size: 15px;
        font-weight: 600;
        color: #e6edf7;
    }
    .selected-info span {
        color: #ff6b35;
        font-weight: 800;
    }
    .btn-submit {
        background: #a3e635;
        color: #091006;
        border: none;
        padding: 12px 26px;
        border-radius: 8px;
        font-size: 15px;
        font-weight: 800;
        cursor: pointer;
    }
    .btn-submit:disabled {
        background: #334155;
        color: #94a3b8;
        cursor: not-allowed;
    }
</style>
</head>
<body>

<jsp:include page="/duoheader.jsp" />

<div class="seat-shell">
    <div class="booking-wrap">
        <h1 class="page-title">좌석 안내 및 예매</h1>

        <div class="legend">
            <div class="legend-item"><span class="legend-box legend-available"></span>예매 가능</div>
            <div class="legend-item"><span class="legend-box legend-selected"></span>선택한 좌석</div>
            <div class="legend-item"><span class="legend-box legend-reserved"></span>예매 완료</div>
            <div class="legend-item"><span class="legend-box legend-blocked"></span>예매 불가</div>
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
                                if (c == 7 || c == 8 || (c >= 15 && c <= 18)) {
                                    isEmptySpace = true;
                                }
                            } else if (r == 5) {
                                isEmptySpace = true;
                            } else if (r >= 6 && r <= 13) {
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

                                String statusClass = "";
                                String disabledAttr = "";
                                if (isReserved) {
                                    statusClass = "reserved";
                                    disabledAttr = "disabled";
                                } else if (isBlocked) {
                                    statusClass = "blocked";
                                    disabledAttr = "disabled";
                                }
                %>
                                <button type="button"
                                        class="seat <%= statusClass %>"
                                        data-seat="<%= seatCode %>"
                                        title="<%= seatCode %>"
                                        <%= disabledAttr %>></button>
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

        <form action="<%= ctx %>/reservationCreate" method="post" id="reserveForm">
            <input type="hidden" name="matchId" value="<%= matchId %>">
            <input type="hidden" name="selectedSeats" id="selectedSeatsInput" value="">

            <div class="booking-footer">
                <div class="selected-info">
                    선택한 좌석: <span id="selectedSeatsText">없음</span>
                </div>
                <button type="submit" class="btn-submit" id="submitBtn" disabled>예매하기</button>
            </div>
        </form>
    </div>
</div>

<jsp:include page="/duofooter.jsp" />

<script>
    const maxSelect = 2;
    const selectedSet = new Set();

    const seats = document.querySelectorAll('.seat:not(:disabled)');
    const selectedSeatsText = document.getElementById('selectedSeatsText');
    const selectedSeatsInput = document.getElementById('selectedSeatsInput');
    const submitBtn = document.getElementById('submitBtn');

    seats.forEach(seat => {
        seat.addEventListener('click', () => {
            const seatCode = seat.dataset.seat;

            if (selectedSet.has(seatCode)) {
                selectedSet.delete(seatCode);
                seat.classList.remove('selected');
            } else {
                if (selectedSet.size >= maxSelect) {
                    alert('최대 ' + maxSelect + '석까지 선택할 수 있습니다.');
                    return;
                }
                selectedSet.add(seatCode);
                seat.classList.add('selected');
            }

            const arr = Array.from(selectedSet);
            selectedSeatsText.textContent = arr.length > 0 ? arr.join(', ') : '없음';
            selectedSeatsInput.value = arr.join(',');
            submitBtn.disabled = arr.length === 0;
        });
    });
</script>

</body>
</html>