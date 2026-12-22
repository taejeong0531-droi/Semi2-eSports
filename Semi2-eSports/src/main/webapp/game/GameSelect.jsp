<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>MatchSchedule.jsp</title>

<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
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

<%@include file="../duoheader.jsp" %>

<!-- Game Select -->
<section class="hi-banner">
	<article>
		<div>
		
			
		</div>
	</article>
</section>

</body>
</html>
