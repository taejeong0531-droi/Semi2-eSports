<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>MatchSchedule.jsp</title>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }

body {
	width: 1200px;
	margin: 10px auto;
	background: #0b101b;
	color: #eef2f7;
}

ul {
	list-style-type: none;
}

a {
	color: #94a3b8;
	text-decoration: none;
}

a:hover {
	color: #eef2f7;
}

/* 카드 박스 */
header, .hi-banner, .cal, .left-side, .schedule-card {
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 12px;
	padding: 16px;
}

/* 버튼 */
button {
	background: #253654;
	color: #eef2f7;
	border: 1px solid #475b7d;
	border-radius: 8px;
	padding: 6px 12px;
	cursor: pointer;
}

button:hover {
	background: #354b73;
}

/* 강조 버튼(중계 시청, 하이라이트 첫 버튼) */
.live-actions button, .match-actions button:first-child {
	background: #a3e635;
	color: #0b101b;
	border: none;
	font-weight: bold;
}

/* 헤더 */
header {
	display: flex;
	justify-content: space-between;
	align-items: center;
}

header div {
	display: flex;
	align-items: center;
	gap: 20px;
}

header nav {
	display: flex;
	gap: 16px;
}

/* 상단 배너 */
.hi-banner {
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-top: 10px;
}

/* 캘린더 라인 */
.cal {
	display: flex;
	justify-content: space-between;
	align-items: center;
	gap: 16px;
	margin-top: 10px;
}

.cal-div {
	display: flex;
	flex: 1;
	gap: 8px;
}

.cal-ul {
	flex: 1;
	text-align: center;
	padding: 8px 4px;
	background: #0f1726;
	border: 1px solid #2b3a55;
	border-radius: 8px;
}

.cal-button {
	display: flex;
	justify-content: center;
	align-items: center;
	white-space: nowrap;
}

/* 본문 레이아웃 */
.main-layout {
	display: flex;
	gap: 20px;
	margin-top: 16px;
	align-items: flex-start;
}

.left-side {
	width: 280px;
	flex-shrink: 0;
	padding: 16px;
	display: flex;
	flex-direction: column;
	gap: 14px;
}

.left-side-div {
	display: flex;
	align-items: center;
	gap: 8px;
}

.main-right {
	flex: 1;
	display: flex;
	flex-direction: column;
	gap: 20px;
}

/* 진행 중인 경기 */
.live-card {
	display: flex;
	flex-direction: column;
	gap: 10px;
}

.live-header {
	display: flex;
	justify-content: space-between;
	align-items: center;
	padding: 0 4px;
}

.live-box {
	display: flex;
	flex-direction: column;
	gap: 14px;
	padding: 16px;
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 12px;
}

.live-sub {
	display: flex;
	justify-content: flex-start;
	align-items: center;
	gap: 8px;
}

.scoreboard {
	display: flex;
	justify-content: space-between;
	align-items: center;
	width: 100%;
	padding: 8px 24px;
}

.team {
	display: flex;
	align-items: center;
	gap: 8px;
}

.score {
	display: flex;
	align-items: center;
	gap: 12px;
	font-weight: bold;
}

.live-bottom {
	display: flex;
	justify-content: space-between;
	align-items: center;
	gap: 16px;
}

.map-row {
	flex: 1;
}

.map-list {
	display: flex;
	gap: 16px;
}

.map-list li {
	display: flex;
	gap: 6px;
}

.live-footer {
	display: flex;
	align-items: center;
	gap: 16px;
	margin-left: auto;
	white-space: nowrap;
}

.live-actions {
	display: flex;
	flex-direction: column;
	align-items: center;
	gap: 4px;
	white-space: nowrap;
}

/* 오늘 경기 / 종료된 경기 */
.schedule-block {
	display: flex;
	flex-direction: column;
	gap: 10px;
}

.card-head {
	display: flex;
	justify-content: space-between;
	align-items: center;
	gap: 18px;
	padding: 0 4px;
}

.card-tabs {
	display: flex;
	align-items: center;
	gap: 12px;
}

.match-box {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
	padding: 14px 16px;
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 12px;
}

.match-time {
	width: 145px;
	flex-shrink: 0;
	white-space: nowrap;
}

.match-info {
	flex: 1;
	display: flex;
	flex-direction: column;
	gap: 2px;
}

.match-score {
	margin-right: 12px;
	font-weight: bold;
	white-space: nowrap;
}

.match-actions {
	display: flex;
	gap: 8px;
	white-space: nowrap;
}
</style>
</head>
<body>

<!-- 헤더 -->
<header>
	<div>
		<span>taejeong</span>
		<nav>
			<a href="#">경기 일정</a>
			<a href="#">리그</a>
			<a href="#">팀/선수</a>
			<a href="#">뉴스</a>
		</nav>
	</div>
	<div>
		<span>LEAGUE OF LEGENDS / LCK</span>
		<span>KST / 한국 시간</span>
	</div>
</header>

<!-- 상단 배너 -->
<section class="hi-banner">
	<div>
		<div>
			<img alt="LCK" src="">
			<span>SEASON 2026 / LCK FINALS</span>
		</div>
		<div><h2>프로 e스포츠 경기 일정</h2></div>
		<div>리그 오브 레전드 · 2026 우리은행 LCK 파이널</div>
		<div>SEOUL / KSPO DOME</div>
	</div>
	<div>
		<span>결승 주말 · FINALS WEEKEND</span>
		<div>09.12-13</div>
	</div>
</section> 

<!-- 캘린더 라인 -->
<section class="cal">
	<div>
		<div>9월 둘째 주</div>
		<span>(SEPTEMBER WEEK 2)</span>
	</div>

	<div class="cal-div">
		<ul class="cal-ul">
			<li>월</li>
			<li>07</li>
			<li>경기없음</li>
		</ul>
		<ul class="cal-ul">
			<li>화</li>
			<li>08</li>
			<li>경기없음</li>
		</ul>
		<ul class="cal-ul">
			<li>수</li>
			<li>09</li>
			<li>경기없음</li>
		</ul>
		<ul class="cal-ul">
			<li>목</li>
			<li>10</li>
			<li>경기없음</li>
		</ul>
		<ul class="cal-ul">
			<li>금</li>
			<li>11</li>
			<li>경기없음</li>
		</ul>
		<ul class="cal-ul">
			<li>토</li>
			<li>12</li>
			<li>결승 진출전</li>
		</ul>
		<ul class="cal-ul">
			<li>일</li>
			<li>13</li>
			<li>최종 결승전</li>
		</ul>
	</div>

	<div class="cal-button">
		<button type="button">캘린더 보기</button>
	</div>
</section>

<!-- 본문 -->
<section class="main-layout">
	<!-- 왼쪽 컨텐츠 모음 -->
	<aside class="left-side">
		<div class="left-side-div">
			<img alt="LCK 로고" src="">
			<span>LCK FINALS 2026</span>
		</div>
		<div>리그 오브 레전드 2026 우리은행 LCK 파이널</div>
		<div>
			<div>KSPO DOME (올림픽체조경기장)</div>
			<div>서울 송파구 올림픽로 424</div>
		</div>
		<div>
			<div>토너먼트 정보</div>
			<div>결승전 · Bo5 | 현장 관객 15,000석 | 총 상금 4억원</div>
		</div>
		<div>
			<button type="button">대진표 보기 (Bracket)</button>
		</div>
	</aside>

	<!-- 오른쪽 컨텐츠 모음 -->
	<div class="main-right">
		<!-- 진행 중인 경기 -->
		<article class="live-card">
			<div class="live-header">
				<span>진행 중인 경기</span>
				<span>LIVE MATCH</span>
			</div>

			<div class="live-box">
				<div class="live-sub">
					<span>LIVE</span>
					<span>실시간 - 9월 13일 일 14:00 결승전 (Bo5)</span>
				</div>
				<div class="scoreboard">
					<div class="team">
						<img alt="GEN" src="">
						<span>GEN</span>
					</div>
					<div class="score">
						<span>1</span>
						<span>vs</span>
						<span>1</span>
					</div>
					<div class="team">
						<span>HLE</span>
						<img alt="HLE" src="">
					</div>
				</div>
				<div class="live-bottom">
					<div class="map-row">
						<ul class="map-list">
							<li><span>Map 1</span><span>GEN 승</span></li>
							<li><span>Map 2</span><span>HLE 승</span></li>
							<li><span>Map 3</span><span>ING</span></li>
						</ul>
					</div>
					<div class="live-footer">
						<span>2026 LCK FINALS Bo5</span>
						<div class="live-actions">
							<button type="button">실시간 중계 시청</button>
							<div>100명 시청중</div>
						</div>
					</div>
				</div>
			</div>
		</article>

		<!-- 오늘 경기 일정 -->
		<section class="schedule-block">
			<div class="card-head">
				<div class="card-tabs">
					<span>오늘 경기 일정</span>
					<a href="#">9월 13일(오늘)</a>
					<a href="#">9월 12일(종료)</a>
					<a href="#">전체 일정</a>
				</div>
				<span>토너먼트 진행</span>
			</div>
		
			<div class="match-box">
				<div class="match-time">14:00</div>
				<ul class="match-info">
					<li>Gen.G vs 한화생명e스포츠</li>
					<li>결승전 Bo5 생중계 진행 중</li>
				</ul>
				<div class="match-actions">
					<button type="button">중계 화면</button>
				</div>
			</div>
		</section>
		
		<!-- 종료된 경기 -->
		<section class="schedule-block">
			<div class="card-head">
				<span>종료된 경기</span>
				<span>COMPLETED MATCHES</span>
			</div>
		
			<div class="match-box">
				<div class="match-time">9월 12일 토 14:00</div>
				<div class="match-info">
					<div>한화생명e스포츠 vs T1</div>
					<div>결승 진출전 · Bo5</div>
				</div>
				<div class="match-score">3 : 1</div>
				<div class="match-actions">
					<button type="button">하이라이트</button>
					<button type="button">VOD 보기</button>
				</div>
			</div>
		</section>
	</div>
</section>

<<<<<<< Updated upstream
=======
<!-- 월간 달력 모달 -->
<div class="modal-backdrop <%= "cal".equals(modalParam) ? "open" : "" %>" id="calModal">
	<div class="modal-card">
		<div class="modal-head">
			<div class="modal-nav">
				<a href="<%= baseUrl %>?game=<%= game %>&tab=<%= tab %>&year=<%= prevYear %>&month=<%= prevMonth %>&modal=cal">◀ 이전 달</a>
				<h3><%= currentYear %>년 <%= currentMonth %>월 경기 캘린더</h3>
				<a href="<%= baseUrl %>?game=<%= game %>&tab=<%= tab %>&year=<%= nextYear %>&month=<%= nextMonth %>&modal=cal">다음 달 ▶</a>
			</div>
			<button type="button" onclick="closeModal('calModal')">닫기</button>
		</div>
		<div class="cal-grid">
			<div class="cal-weekday">일</div>
			<div class="cal-weekday">월</div>
			<div class="cal-weekday">화</div>
			<div class="cal-weekday">수</div>
			<div class="cal-weekday">목</div>
			<div class="cal-weekday">금</div>
			<div class="cal-weekday">토</div>

			<% for (int b = 0; b < firstDayOfWeek; b++) { %>
				<div class="cal-cell empty"></div>
			<% } %>

			<% for (int day = 1; day <= lastDayOfMonth; day++) {
				String dStr = String.format("%04d-%02d-%02d", currentYear, currentMonth, day);
				int cnt = dateCountMap.containsKey(dStr) ? dateCountMap.get(dStr) : 0;
				boolean isToday = dStr.equals(todayStr);
				boolean isSel = dStr.equals(selDate);
			%>
				<a class="cal-cell <%= isToday ? "today" : "" %> <%= isSel ? "selected" : "" %>"
				   href="<%= baseUrl %>?game=<%= game %>&tab=all&date=<%= dStr %>&year=<%= currentYear %>&month=<%= currentMonth %>">
					<span><%= day %></span>
					<% if (cnt > 0) { %>
						<span class="cal-cell-count"><%= cnt %>경기</span>
					<% } %>
				</a>
			<% } %>
		</div>
	</div>
</div>

<script>
function closeModal(id) {
	document.getElementById(id).classList.remove('open');
}
</script>
<jsp:include page="/duofooter.jsp" />
>>>>>>> Stashed changes
</body>
</html>
