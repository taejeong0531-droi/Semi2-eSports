<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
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
<link rel="stylesheet" href="/Semi2-eSports/css/seat.css">
<style>
    * { box-sizing: border-box; }
    body {
        margin: 0;
        padding: 30px 16px;
        font-family: 'Malgun Gothic', sans-serif;
        background-color: #f4f5f9;
        color: #1e1b2e;
    }

    .page-title {
        text-align: center;
        font-size: 26px;
        font-weight: 800;
        margin: 0 0 20px;
        letter-spacing: -0.5px;
    }

    .legend-available { background: #3fa9f5; }
    .legend-selected  { background: #ff6b35; }
    .legend-reserved  { background: #9ca3af; }
    .legend-blocked   { background: #cbd5e1; border: 1px dashed #64748b; }
   
    /* 상태별 스타일 */
    .seat.selected {
        background: #ff6b35; /* 내가 선택한 좌석 */
        box-shadow: 0 0 0 2px #1f1930 inset;
    }
   .seat reserved {
        background: #9ca3af; /* 다른 사람이 예매한 좌석 */
        cursor: not-allowed;
    }
    .seat blocked {
        background: #cbd5e1; /* 운영상 예매 불가 좌석 */
        cursor: not-allowed;
    }

    /* 하단 선택 정보 & 예매 버튼 */
    .booking-footer {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 22px;
        padding: 16px 20px;
        background: #f1f5f9;
        border-radius: 10px;
        flex-wrap: wrap;
        gap: 12px;
    }
    .selected-info {
        font-size: 15px;
        font-weight: 600;
    }
    .selected-info span {
        color: #ff6b35;
        font-weight: 800;
    }
    .btn-submit {
        background: #1f1930;
        color: #ffffff;
        border: none;
        padding: 12px 26px;
        border-radius: 8px;
        font-size: 15px;
        font-weight: 700;
        cursor: pointer;
    }
    .btn-submit:disabled {
        background: #94a3b8;
        cursor: not-allowed;
    }
</style>
</head>
<body>

<div class="booking-wrap">
    <h1 class="page-title">좌석 안내 및 예매</h1>

    <!-- 상태 범례 -->
    <div class="legend">
        <div class="legend-item"><span class="legend-box legend-available"></span>예매 가능</div>
        <div class="legend-item"><span class="legend-box legend-selected"></span>선택한 좌석</div>
        <div class="legend-item"><span class="legend-box legend-reserved"></span>예매 완료</div>
        <div class="legend-item"><span class="legend-box legend-blocked"></span>예매 불가</div>
    </div>

    <div class="stadium">

        <div class="seat-grid" id="seatGrid">
            <!-- 중앙 카메라 영역 (A~E행 9~14열 위치) -->
            <div class="mainstage">MAIN STAGE</div>

            <%
                for (int r = 0; r < rows.length; r++) {
                    String rowLabel = rows[r];
            %>
                <div class="row-label"><%= rowLabel %></div>
            <%
                    for (int c = 1; c <= 24; c++) {
                        String seatCode = rowLabel + "-" + c;

                        // A~E행: 이미지처럼 양쪽(2~6열, 19~23열)만 좌석, 9~14열은 카메라 영역이 덮음
                        boolean isCameraOverlap = (r <= 4 && c >= 9 && c <= 14);
                        if (isCameraOverlap) {
                            continue;
                        }

                        boolean isEmptySpace = false;
                        if (r <= 4) {
                            // A~E행에서 1, 7, 8, 15, 16, 17, 18, 24열은 여백
                            if (c == 7 || c == 8 || (c >= 15 && c <= 18) ) {
                                isEmptySpace = true;
                            }
                        }else if(r==5){
                                isEmptySpace = true;
                      	}else if (r >= 6 && r <= 13) {
                            // F~M행: 5~6열, 19~20열 통로 여백
                            if (c == 5 || c == 6 || c ==19 || c == 20) {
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

            <!-- 하단 열 번호 (1 ~ 24) -->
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

    <!-- 선택 좌석 전송 폼 -->
    <form action="<%= request.getContextPath() %>/reservationCreate" method="post" id="reserveForm">
        <input type="hidden" name="matchId" value="<%= matchId %>">
        <input type="hidden" name="selectedSeats" id="selectedSeatsInput" value="">

        <div class="booking-footer">
            <div class="selected-info">
                선택한 좌석: <span id="selectedSeatsText">없음</span>
            </div>
            <div >
            <button type="submit" class="btn-submit" id="submitBtn" disabled>예매하기</button>
            </div>
        </div>
    </form>
</div>

<script>
    const maxSelect = 2; // 1인 최대 선택 가능 좌석 수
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