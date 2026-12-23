<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.match.*" %>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
<%
	String game = request.getParameter("game");
	if (game == null || game.isBlank()) game = "lol";

	String tab = request.getParameter("tab");
	if (tab == null || tab.isBlank()) tab = "today";

	String selDate = request.getParameter("date");
	if (selDate == null) selDate = "";

	String modalParam = request.getParameter("modal");
	if (modalParam == null) modalParam = "";

	ArrayList<MatchDTO> allList = matdao.MatchAllList();
	if (allList == null) allList = new ArrayList<MatchDTO>();

	// 현재 시각 기준 주간 / 월간 캘린더 계산
	Calendar nowCal = Calendar.getInstance(Locale.KOREA);
	Date nowTime = nowCal.getTime();
	int realYear = nowCal.get(Calendar.YEAR);
	int realMonth = nowCal.get(Calendar.MONTH) + 1;
	int weekOfMonth = nowCal.get(Calendar.WEEK_OF_MONTH);

	int currentYear = realYear;
	int currentMonth = realMonth;
	try {
		String yParam = request.getParameter("year");
		String mParam = request.getParameter("month");
		if (yParam != null && !yParam.isBlank()) currentYear = Integer.parseInt(yParam);
		if (mParam != null && !mParam.isBlank()) {
			int mVal = Integer.parseInt(mParam);
			if (mVal >= 1 && mVal <= 12) currentMonth = mVal;
		}
	} catch (NumberFormatException e) {
		currentYear = realYear;
		currentMonth = realMonth;
	}

	int prevYear = (currentMonth == 1) ? currentYear - 1 : currentYear;
	int prevMonth = (currentMonth == 1) ? 12 : currentMonth - 1;
	int nextYear = (currentMonth == 12) ? currentYear + 1 : currentYear;
	int nextMonth = (currentMonth == 12) ? 1 : currentMonth + 1;

	Calendar weekCal = (Calendar) nowCal.clone();
	weekCal.setFirstDayOfWeek(Calendar.MONDAY);
	int diffFromMon = (weekCal.get(Calendar.DAY_OF_WEEK) + 5) % 7;
	weekCal.add(Calendar.DATE, -diffFromMon);

	// 월간 달력용 계산 (1일의 요일, 말일)
	Calendar monthCal = Calendar.getInstance(Locale.KOREA);
	monthCal.set(currentYear, currentMonth - 1, 1);
	int firstDayOfWeek = monthCal.get(Calendar.DAY_OF_WEEK) - 1; // 일=0 ... 토=6
	int lastDayOfMonth = monthCal.getActualMaximum(Calendar.DAY_OF_MONTH);

	SimpleDateFormat dayFmt = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat numFmt = new SimpleDateFormat("dd");
	SimpleDateFormat viewFmt = new SimpleDateFormat("M월 d일 E HH:mm", Locale.KOREAN);
	SimpleDateFormat todayLabelFmt = new SimpleDateFormat("M월 d일", Locale.KOREAN);

	String todayStr = dayFmt.format(nowTime);
	String todayLabel = todayLabelFmt.format(nowTime) + "(오늘)";

	String[] weekDays = {"월", "화", "수", "목", "금", "토", "일"};
	String[] weekNums = new String[7];
	String[] weekDates = new String[7];
	int[] weekCounts = new int[7];

	for (int d = 0; d < 7; d++) {
		Date dt = weekCal.getTime();
		weekDates[d] = dayFmt.format(dt);
		weekNums[d] = numFmt.format(dt);
		weekCal.add(Calendar.DATE, 1);
	}

	// 월간 날짜별 경기 수 저장 (dateStr -> count)
	HashMap<String, Integer> dateCountMap = new HashMap<String, Integer>();

	MatchDTO liveMatch = null;
	ArrayList<MatchDTO> lolList = new ArrayList<MatchDTO>();
	ArrayList<MatchDTO> doneList = new ArrayList<MatchDTO>();
	ArrayList<MatchDTO> tabList = new ArrayList<MatchDTO>();

	// 1차: LoL 필터 + LIVE / 상태가 '종료'인 경기만 분리 + 주간/월간 카운트
	for (int i = 0; i < allList.size(); i++) {
		MatchDTO m = allList.get(i);
		String gName = (m.getGameName() == null) ? "" : m.getGameName().trim().toLowerCase();

		boolean isLol = gName.isEmpty()
			|| gName.contains("lol")
			|| gName.contains("리그")
			|| gName.contains("lck");

		if ("lol".equalsIgnoreCase(game) && !isLol) {
			continue;
		}
		lolList.add(m);

		String status = (m.getStatus() == null) ? "" : m.getStatus().trim();
		Date mDate = m.getMatchDate();
		String matchDay = (mDate != null) ? dayFmt.format(mDate) : "";

		boolean isLiveStatus = "진행중".equals(status) || "LIVE".equalsIgnoreCase(status);
		boolean isDoneStatus = "종료".equals(status) || "COMPLETED".equalsIgnoreCase(status);

		if (liveMatch == null && isLiveStatus) {
			liveMatch = m;
		}

		if (isDoneStatus) {
			doneList.add(m);
		}

		if (!matchDay.isEmpty()) {
			Integer prev = dateCountMap.get(matchDay);
			dateCountMap.put(matchDay, prev == null ? 1 : prev + 1);
		}

		for (int d = 0; d < 7; d++) {
			if (weekDates[d].equals(matchDay)) {
				weekCounts[d]++;
			}
		}
	}

	// 2차: 탭(오늘 / 전체) + 날짜 클릭 필터링
	for (int i = 0; i < lolList.size(); i++) {
		MatchDTO m = lolList.get(i);
		String status = (m.getStatus() == null) ? "" : m.getStatus().trim();
		Date mDate = m.getMatchDate();
		String matchDay = (mDate != null) ? dayFmt.format(mDate) : "";

		boolean isDoneStatus = "종료".equals(status) || "COMPLETED".equalsIgnoreCase(status);

		if (!selDate.isBlank()) {
			if (selDate.equals(matchDay)) {
				tabList.add(m);
			}
		} else if ("all".equals(tab)) {
			tabList.add(m);
		} else {
			if (todayStr.equals(matchDay) && !isDoneStatus) {
				tabList.add(m);
			}
		}
	}

	String baseUrl = request.getContextPath() + "/game/MatchSchedule.jsp";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>MatchSchedule.jsp</title>

<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
<style>

* { box-sizing: border-box; margin: 0; padding: 0; }

header, .hi-banner, .cal, .left-side, .schedule-card {
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 12px;
	padding: 16px;
}

body {
	width: 1200px;
	margin: 10px auto;
	background: #0b101b;
	color: #eef2f7;
}

ul { list-style-type: none; }
a { color: #94a3b8; text-decoration: none; }
a:hover { color: #eef2f7; }

button {
	background: #253654;
	color: #eef2f7;
	border: 1px solid #475b7d;
	border-radius: 8px;
	padding: 6px 12px;
	cursor: pointer;
}
button:hover { background: #354b73; }

.hi-banner {
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-top: 10px;
}

.cal {
	display: flex;
	justify-content: space-between;
	align-items: center;
	gap: 16px;
	margin-top: 10px;
}
.cal-div { display: flex; flex: 1; gap: 8px; }
.cal-ul {
	flex: 1;
	text-align: center;
	padding: 8px 4px;
	background: #0f1726;
	border: 1px solid #2b3a55;
	border-radius: 8px;
}
.cal-ul.active-day { border-color: #a3e635; color: #eef2f7; }
.cal-button { display: flex; justify-content: center; align-items: center; white-space: nowrap; }

.main-layout { display: flex; gap: 20px; margin-top: 16px; align-items: flex-start; }
.left-side { width: 280px; flex-shrink: 0; padding: 16px; display: flex; flex-direction: column; gap: 14px; }
.left-side-div { display: flex; align-items: center; gap: 8px; }
.main-right { flex: 1; display: flex; flex-direction: column; gap: 20px; }

.live-card { display: flex; flex-direction: column; gap: 10px; }
.live-header { display: flex; justify-content: space-between; align-items: center; padding: 0 4px; }
.live-box {
	display: flex; flex-direction: column; gap: 14px; padding: 16px;
	background: #141e30; border: 1px solid #2b3a55; border-radius: 12px;
}
.live-box.is-live { border-color: #a3e635; }
.live-badge {
	display: inline-flex; align-items: center; gap: 6px;
	background: #ef4444; color: #fff; font-size: 11px; font-weight: bold;
	padding: 2px 8px; border-radius: 999px;
}
.live-sub { display: flex; justify-content: flex-start; align-items: center; gap: 8px; }
.scoreboard { display: flex; justify-content: space-between; align-items: center; width: 100%; padding: 8px 24px; }
.team { display: flex; align-items: center; gap: 8px; font-weight: bold; }
.score { display: flex; align-items: center; gap: 12px; font-weight: bold; font-size: 20px; }
.live-bottom { display: flex; justify-content: space-between; align-items: center; gap: 16px; }
.map-row { flex: 1; }
.map-list { display: flex; gap: 16px; }
.map-list li { display: flex; gap: 6px; }
.live-footer { display: flex; align-items: center; gap: 16px; margin-left: auto; white-space: nowrap; }

.schedule-block { display: flex; flex-direction: column; gap: 10px; }
.card-head { display: flex; justify-content: space-between; align-items: center; gap: 18px; padding: 0 4px; flex-wrap: wrap; }
.card-tabs { display: flex; align-items: center; gap: 12px; }
.card-tabs a.active { color: #a3e635; font-weight: bold; }

/* 두 줄 카드 구조 */
.match-box {
	display: flex;
	flex-direction: column;
	gap: 8px;
	padding: 14px 16px;
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 12px;
}
.match-row-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
}
.match-row-bottom {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 16px;
	font-size: 13px;
	color: #94a3b8;
}
.match-time { width: 155px; flex-shrink: 0; white-space: nowrap; font-weight: bold; color: #eef2f7; }
.match-teams { flex: 1; display: flex; align-items: center; gap: 8px; white-space: nowrap; }
.match-status { white-space: nowrap; font-size: 13px; color: #cbd5e1; }
.match-score { font-weight: bold; white-space: nowrap; color: #a3e635; }
.match-venue { white-space: nowrap; }
.team-logo { width: 24px; height: 24px; object-fit: contain; }
.main_img { width: 30px; }

/* 월간 달력 모달 */
.modal-backdrop {
	display: none; position: fixed; inset: 0; background: rgba(0,0,0,0.65);
	justify-content: center; align-items: center; z-index: 999;
}
.modal-backdrop.open { display: flex; }
.modal-card {
	width: 560px; max-width: 94vw; background: #141e30; border: 1px solid #2b3a55;
	border-radius: 12px; padding: 18px; display: flex; flex-direction: column; gap: 14px;
}
.modal-head { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.modal-nav { display: flex; align-items: center; gap: 10px; }

.cal-grid {
	display: grid;
	grid-template-columns: repeat(7, 1fr);
	gap: 6px;
}
.cal-weekday {
	text-align: center;
	font-size: 12px;
	color: #94a3b8;
	padding-bottom: 4px;
}
.cal-cell {
	height: 60px;
	background: #0f1726;
	border: 1px solid #2b3a55;
	border-radius: 8px;
	padding: 6px;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	font-size: 13px;
}
.cal-cell.empty {
	background: transparent;
	border-color: transparent;
}
.cal-cell.today {
	border-color: #60a5fa;
}
.cal-cell.selected {
	border-color: #a3e635;
}
.cal-cell-count {
	font-size: 11px;
	color: #a3e635;
	font-weight: bold;
}
</style>
</head>
<body>

<%@include file="../duoheader.jsp" %>

<!-- 상단 배너 -->
<section class="hi-banner">
	<div>
		<div>
			<img alt="LCK" src="../img/banner/lck.jpg" class="main_img">
			<span>SEASON 2026 / LCK FINALS</span>
		</div>
		<div><h2>프로 e스포츠 경기 일정</h2></div>
		<div>리그 오브 레전드 · 2026 우리은행 LCK 파이널</div>
		<div>SEOUL / KSPO DOME</div>
	</div>
	<div>
		<span>기준일 · TODAY</span>
		<div><%= todayStr.substring(5).replace('-', '.') %></div>
	</div>
</section>

<!-- 캘린더 라인 -->
<section class="cal">
	<div>
		<div><%= realMonth %>월 <%= weekOfMonth %>째 주</div>
		<span>(<%= todayStr %> 기준)</span>
	</div>

	<div class="cal-div">
		<% for (int d = 0; d < 7; d++) {
			boolean isSelected = weekDates[d].equals(selDate);
		%>
		<a class="cal-ul <%= isSelected ? "active-day" : "" %>"
		   href="<%= baseUrl %>?game=<%= game %>&tab=all&date=<%= weekDates[d] %>&year=<%= realYear %>&month=<%= realMonth %>">
			<ul class="cal-ul" style="border:none; padding:0; background:none;">
				<li><%= weekDays[d] %></li>
				<li><%= weekNums[d] %></li>
				<li><%= weekCounts[d] > 0 ? (weekCounts[d] + "경기") : "경기없음" %></li>
			</ul>
		</a>
		<% } %>
	</div>

	<div class="cal-button">
		<button type="button" onclick="location.href='<%= baseUrl %>?game=<%= game %>&tab=<%= tab %>&year=<%= currentYear %>&month=<%= currentMonth %>&modal=cal'">캘린더 보기</button>
	</div>
</section>

<!-- 본문 -->
<section class="main-layout">
	<aside class="left-side">
		<div class="left-side-div">
			<img alt="LCK 로고" src="" class="team-logo" onerror="this.style.display='none'">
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
	</aside>

	<div class="main-right">
		<!-- 진행 중인 경기 -->
		<article class="live-card">
			<div class="live-header">
				<span>진행 중인 경기</span>
				<span>LIVE MATCH</span>
			</div>
			<% if (liveMatch != null) {
				String lt1 = (liveMatch.getTeam1Name() != null) ? liveMatch.getTeam1Name() : "";
				String lt2 = (liveMatch.getTeam2Name() != null) ? liveMatch.getTeam2Name() : "";
			%>
			<div class="live-box is-live">
				<div class="live-sub">
					<span class="live-badge">LIVE</span>
					<span><%= liveMatch.getMatchDate() != null ? viewFmt.format(liveMatch.getMatchDate()) : "-" %> <%= liveMatch.getRoundName() != null ? liveMatch.getRoundName() : "" %> (Bo<%= liveMatch.getBestOf() %>)</span>
				</div>
				<div class="scoreboard">
					<div class="team">
						<img alt="<%= lt1 %>" src="<%= request.getContextPath() %>/img/team/<%= lt1.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
						<span><%= lt1 %></span>
					</div>
					<div class="score">
						<span><%= liveMatch.getTeam1Score() %></span>
						<span>vs</span>
						<span><%= liveMatch.getTeam2Score() %></span>
					</div>
					<div class="team">
						<span><%= lt2 %></span>
						<img alt="<%= lt2 %>" src="<%= request.getContextPath() %>/img/team/<%= lt2.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
					</div>
				</div>
				<div class="live-bottom">
					<div class="map-row">
						<ul class="map-list">
							<li><span>경기장</span><span><%= liveMatch.getVenueName() != null ? liveMatch.getVenueName() : "-" %></span></li>
						</ul>
					</div>
					<div class="live-footer">
						<span><%= liveMatch.getGameName() != null ? liveMatch.getGameName() : "리그 오브 레전드" %> Bo<%= liveMatch.getBestOf() %></span>
					</div>
				</div>
			</div>
			<% } else { %>
			<div class="live-box">
				<div class="live-sub">
					<span class="live-badge" style="background:#475569;">LIVE</span>
					<span>현재 진행 중인 경기가 없습니다.</span>
				</div>
			</div>
			<% } %>
		</article>

		<!-- 날짜/전체 일정 (스코어 미표시, 경기장만 표시) -->
		<section class="schedule-block">
			<div class="card-head">
				<div class="card-tabs">
					<a href="<%= baseUrl %>?game=<%= game %>&tab=today" class="<%= (selDate.isBlank() && "today".equals(tab)) ? "active" : "" %>"><%= todayLabel %></a>
					<a href="<%= baseUrl %>?game=<%= game %>&tab=all" class="<%= (selDate.isBlank() && "all".equals(tab)) ? "active" : "" %>">전체 일정</a>
				</div>
			</div>

			<% if (tabList.size() > 0) {
				for (int i = 0; i < tabList.size(); i++) {
					MatchDTO m = tabList.get(i);
					String t1 = (m.getTeam1Name() != null) ? m.getTeam1Name() : "";
					String t2 = (m.getTeam2Name() != null) ? m.getTeam2Name() : "";
					String round = (m.getRoundName() != null) ? m.getRoundName() : "";
					String st = (m.getStatus() != null) ? m.getStatus().trim() : "";
					String venue = (m.getVenueName() != null) ? m.getVenueName() : "-";
			%>
			<div class="match-box">
				<div class="match-row-top">
					<div class="match-time">
						<%= m.getMatchDate() != null ? viewFmt.format(m.getMatchDate()) : "--:--" %>
					</div>
					<div class="match-teams">
						<img alt="<%= t1 %>" src="<%= request.getContextPath() %>/img/team/<%= t1.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
						<strong><%= t1 %></strong>
						<span>vs</span>
						<strong><%= t2 %></strong>
						<img alt="<%= t2 %>" src="<%= request.getContextPath() %>/img/team/<%= t2.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
					</div>
					<div class="match-status"><%= st %></div>
				</div>
				<div class="match-row-bottom">
					<div><%= round %> · Bo<%= m.getBestOf() %></div>
					<div class="match-venue"><%= venue %></div>
				</div>
			</div>
			<%  }
			   } else { %>
			<div class="match-box">
				<div class="match-row-top">
					<div class="match-time">안내</div>
					<div class="match-teams">조건에 맞는 경기 일정이 없습니다.</div>
				</div>
			</div>
			<% } %>
		</section>

		<!-- 종료된 경기 (스코어 유지) -->
		<section class="schedule-block">
			<div class="card-head">
				<span>종료된 경기</span>
				<span>COMPLETED MATCHES</span>
			</div>

			<% if (doneList.size() > 0) {
				for (int i = 0; i < doneList.size(); i++) {
					MatchDTO m = doneList.get(i);
					String t1 = (m.getTeam1Name() != null) ? m.getTeam1Name() : "";
					String t2 = (m.getTeam2Name() != null) ? m.getTeam2Name() : "";
					String round = (m.getRoundName() != null) ? m.getRoundName() : "";
					String venue = (m.getVenueName() != null) ? m.getVenueName() : "-";
			%>
			<div class="match-box">
				<div class="match-row-top">
					<div class="match-time">
						<%= m.getMatchDate() != null ? viewFmt.format(m.getMatchDate()) : "-" %>
					</div>
					<div class="match-teams">
						<img alt="<%= t1 %>" src="<%= request.getContextPath() %>/img/team/<%= t1.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
						<strong><%= t1 %></strong>
						<span>vs</span>
						<strong><%= t2 %></strong>
						<img alt="<%= t2 %>" src="<%= request.getContextPath() %>/img/team/<%= t2.toLowerCase().replaceAll("\\s+", "") %>.png" class="team-logo" onerror="this.style.display='none'">
					</div>
					<div class="match-score"><%= m.getTeam1Score() %> : <%= m.getTeam2Score() %></div>
				</div>
				<div class="match-row-bottom">
					<div><%= round %> · Bo<%= m.getBestOf() %></div>
					<div class="match-venue"><%= venue %></div>
				</div>
			</div>
			<%  }
			   } else { %>
			<div class="match-box">
				<div class="match-row-top">
					<div class="match-time">안내</div>
					<div class="match-teams">종료된 경기가 없습니다.</div>
				</div>
			</div>
			<% } %>
		</section>
	</div>
</section>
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
</body>
</html>
