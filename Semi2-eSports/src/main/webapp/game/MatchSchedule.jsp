<%@page import="com.project2.ranking.RankingDTO"%>
<%@page import="com.project2.team.TeamDTO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.match.*" %>
<%@ page import="com.project2.matchresult.*" %>
<%@ page import="com.project2.ranking.*" %>

<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
<jsp:useBean id="teamdao" class="com.project2.team.TeamDAO"></jsp:useBean>

<%
	String ctxPath = request.getContextPath();

	// 세션 권한 확인 ('ADMIN'일 때만 관리자 수정 링크 노출)
	String sessionRole = (String) session.getAttribute("role");
	boolean isAdmin = sessionRole != null && "ADMIN".equalsIgnoreCase(sessionRole.trim());

	String game = request.getParameter("game");
	if (game == null || game.isBlank()) game = "lol";
	boolean isValGame = "val".equalsIgnoreCase(game.trim());
	String activeGame = isValGame ? "val" : "lol";

	String tab = request.getParameter("tab");
	if (tab == null || tab.isBlank()) tab = "date";

	String selDate = request.getParameter("date");
	if (selDate == null) selDate = "";

	String modalParam = request.getParameter("modal");
	if (modalParam == null) modalParam = "";

	ArrayList<MatchDTO> allList = matdao.MatchAllList();
	if (allList == null) allList = new ArrayList<MatchDTO>();

	// 팀 IDX -> TeamDTO 캐시 맵 (selectTeamByIdx 기반 보완 + 팀명 맵)
	Map<Integer, TeamDTO> teamByIdxMap = new HashMap<Integer, TeamDTO>();
	HashMap<String, String> teamLogoMap = new HashMap<String, String>();
	ArrayList<TeamDTO> teamList = teamdao.TeamNameList();
	if (teamList != null) {
		for (int t = 0; t < teamList.size(); t++) {
			TeamDTO td = teamList.get(t);
			teamByIdxMap.put(td.getTeam_idx(), td);
			if (td.getTeam_name() != null && td.getTeam_logo() != null && !td.getTeam_logo().trim().isEmpty()) {
				String raw = td.getTeam_logo().trim();
				teamLogoMap.put(td.getTeam_name().trim().toLowerCase(), raw);
			}
		}
	}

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

	Calendar monthCal = Calendar.getInstance(Locale.KOREA);
	monthCal.set(currentYear, currentMonth - 1, 1);
	int firstDayOfWeek = monthCal.get(Calendar.DAY_OF_WEEK) - 1;
	int lastDayOfMonth = monthCal.getActualMaximum(Calendar.DAY_OF_MONTH);

	SimpleDateFormat dayFmt = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat numFmt = new SimpleDateFormat("dd");
	SimpleDateFormat viewFmt = new SimpleDateFormat("M월 d일 E HH:mm", Locale.KOREAN);
	SimpleDateFormat timeOnlyFmt = new SimpleDateFormat("HH:mm");
	SimpleDateFormat todayLabelFmt = new SimpleDateFormat("M월 d일", Locale.KOREAN);
	SimpleDateFormat groupDateFmt = new SimpleDateFormat("E M월 d일", Locale.KOREAN);

	String todayStr = dayFmt.format(nowTime);
	if ("date".equals(tab) && selDate.isBlank()) {
		selDate = todayStr;
	}

	String displayDateLabel = todayLabelFmt.format(nowTime) + "(오늘)";
	if (!selDate.isBlank()) {
		try {
			Date parsedSelDate = dayFmt.parse(selDate);
			String baseLabel = todayLabelFmt.format(parsedSelDate);
			displayDateLabel = selDate.equals(todayStr) ? (baseLabel + "(오늘)") : baseLabel;
		} catch (Exception e) {
			displayDateLabel = selDate;
		}
	}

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

	HashMap<String, Integer> dateCountMap = new HashMap<String, Integer>();

	MatchDTO liveMatch = null;
	MatchDTO nextMatchAfterNow = null;
	ArrayList<MatchDTO> lolList = new ArrayList<MatchDTO>();
	ArrayList<MatchDTO> valList = new ArrayList<MatchDTO>();
	ArrayList<MatchDTO> dateMatches = new ArrayList<MatchDTO>();
	Map<String, ArrayList<MatchDTO>> allByDateMap = new LinkedHashMap<String, ArrayList<MatchDTO>>();

	// 1차: 게임별 분류 + 선택된 게임 기준 LIVE/다음경기 요약 및 주간/월간 카운트 집계
	for (int i = 0; i < allList.size(); i++) {
		MatchDTO m = allList.get(i);
		String gName = (m.getGameName() == null) ? "" : m.getGameName().trim().toLowerCase();

		boolean isVal = gName.contains("val")
			|| gName.contains("발로")
			|| gName.contains("vct")
			|| gName.contains("챌린저스");
		boolean isLol = !isVal && (gName.isEmpty()
			|| gName.contains("lol")
			|| gName.contains("리그")
			|| gName.contains("lck"));

		if (isVal) {
			valList.add(m);
		} else if (isLol) {
			lolList.add(m);
		}

		// 현재 선택된 게임과 다르면 요약·캘린더 카운트에서 제외
		if (isValGame != isVal) {
			continue;
		}

		String status = (m.getStatus() == null) ? "" : m.getStatus().trim();
		Date mDate = m.getMatchDate();
		String matchDay = (mDate != null) ? dayFmt.format(mDate) : "";

		boolean isLiveStatus = "진행중".equals(status) || "진행 중".equals(status) || "LIVE".equalsIgnoreCase(status);
		boolean isFinishedStatus = "종료".equals(status) || "COMPLETED".equalsIgnoreCase(status) || "FINISHED".equalsIgnoreCase(status);

		if (liveMatch == null && isLiveStatus) {
			liveMatch = m;
		}

		// 진행중이 없을 때 쓸 '현재 시각 기준 바로 다음 경기'
		if (!isLiveStatus && !isFinishedStatus && mDate != null && !mDate.before(nowTime)) {
			if (nextMatchAfterNow == null || mDate.before(nextMatchAfterNow.getMatchDate())) {
				nextMatchAfterNow = m;
			}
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

	// 2차: 탭 분기 (상단 요약과 중복 노출 허용)
	// - tab=all: 예정 / 진행중 / 종료 모두 날짜별로 묶음
	// - tab=date: 선택한 날짜(기본 오늘)만 날짜 그룹 헤더 없이 출력
	ArrayList<MatchDTO> targetList = isValGame ? valList : lolList;
	for (int i = 0; i < targetList.size(); i++) {
		MatchDTO m = targetList.get(i);
		Date mDate = m.getMatchDate();
		String matchDay = (mDate != null) ? dayFmt.format(mDate) : "";

		if ("all".equals(tab)) {
			String dKey = (mDate != null) ? groupDateFmt.format(mDate) : "날짜 미정";
			ArrayList<MatchDTO> grp = allByDateMap.get(dKey);
			if (grp == null) {
				grp = new ArrayList<MatchDTO>();
				allByDateMap.put(dKey, grp);
			}
			grp.add(m);
		} else {
			if (selDate.equals(matchDay)) {
				dateMatches.add(m);
			}
		}
	}

	String baseUrl = ctxPath + "/game/MatchSchedule.jsp";

	MatchResultDAO dao = new MatchResultDAO();
	int lolGameIdx = 1;
	int valGameIdx = 2;
	ArrayList<RankingDTO> lollist = dao.getRankingByGame(lolGameIdx);
	ArrayList<RankingDTO> vallist = dao.getRankingByGame(valGameIdx);
	ArrayList<RankingDTO> rankingList = isValGame ? vallist : lollist;
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>MatchSchedule.jsp</title>
<link rel="stylesheet" href="<%= ctxPath %>/css/main.css">

<style>
* { box-sizing: border-box; margin: 0; padding: 0; }

:root {
	--bg-page: #070c14;
	--bg-card: #101929;
	--bg-sub: #0b121e;
	--border: #24344d;
	--text: #eef2f7;
	--muted: #8fa3bd;
	--accent: #a3e635;
	--live: #ef4444;
}

body {
	width: 1200px;
	margin: 12px auto 36px;
	background: var(--bg-page);
	color: var(--text);
	font-family: "Pretendard", "Malgun Gothic", sans-serif;
}

ul { list-style: none; }
a { color: var(--muted); text-decoration: none; transition: color 0.15s ease, border-color 0.15s ease; }
a:hover { color: var(--text); }

button {
	background: #1a2942;
	color: var(--text);
	border: 1px solid #395075;
	border-radius: 8px;
	padding: 8px 14px;
	font-weight: 600;
	cursor: pointer;
}
button:hover { background: #263b5e; border-color: var(--accent); }

/* 상단 배너: 검정 기본 + 형광 포인트 */
.hi-banner {
	display: flex;
	height : 230px;
	justify-content: space-between;
	align-items: center;
	gap: 24px;
	margin-top: 12px;
	padding: 22px 28px;
	background:
		radial-gradient(ellipse 45% 120% at 92% 55%, rgba(182, 255, 46, 0.12), transparent 70%),
		#090e11;
	border: 1px solid #1e292b;
	border-radius: 14px;
}
.banner-eyebrow {
	display: flex;
	align-items: center;
	gap: 7px;
	font-size: 11px;
	font-weight: 800;
	letter-spacing: 0.12em;
	color: #b6ff2c;
}
.hi-banner h2 {
	font-size: 28px;
	font-weight: 900;
	margin: 4px 0 3px;
	letter-spacing: -0.3px;
	color: #fff;
}
.banner-sub { font-size: 13px; color: #849490; }
.banner-venue { font-size: 11px; color: #677673; letter-spacing: 0.06em; margin-top: 2px; }
.main_img { width: 20px; height: 20px; border-radius: 4px; object-fit: cover; vertical-align: middle; }
.banner-date-box { display: flex; flex-direction: column; align-items: flex-end; gap: 4px; flex-shrink: 0; }
.banner-today-pill {
	font-size: 11px;
	font-weight: 700;
	color: #cde88a;
	background: rgba(182, 255, 46, 0.1);
	border: 1px solid rgba(182, 255, 46, 0.3);
	padding: 3px 10px;
	border-radius: 6px;
}
.banner-date-num {
	font-size: 38px;
	font-weight: 900;
	line-height: 1;
	letter-spacing: -0.03em;
	color: #b6ff2c;
}

/* 주간 캘린더: 예전 스타일 복원 */
.cal {
	display: flex;
	align-items: center;
	gap: 16px;
	margin-top: 12px;
	padding: 14px 18px;
	background: var(--bg-card);
	border: 1px solid var(--border);
	border-radius: 14px;
}
.cal-div { display: flex; flex: 1; gap: 8px; }
.cal-ul {
	flex: 1;
	text-align: center;
	padding: 10px 6px;
	background: var(--bg-sub);
	border: 1px solid var(--border);
	border-radius: 10px;
}
.cal-ul li:first-child { font-size: 12px; color: var(--muted); }
.cal-ul li:nth-child(2) { font-size: 18px; font-weight: 800; color: var(--text); margin: 2px 0; }
.cal-ul li:last-child { font-size: 11px; color: var(--muted); }
.cal-ul.active-day { border-color: var(--accent); background: rgba(163, 230, 53, 0.12); }
.cal-ul.active-day li:last-child { color: var(--accent); font-weight: 700; }
.cal-button { white-space: nowrap; }

/* [복원] 본문 2단 레이아웃 */
.main-layout { display: flex; gap: 20px; margin-top: 18px; align-items: flex-start; }
.left-side {
	width: 270px;
	flex-shrink: 0;
	padding: 18px;
	display: flex;
	flex-direction: column;
	gap: 14px;
	background: var(--bg-card);
	border: 1px solid var(--border);
	border-radius: 14px;
}
.left-side-div { display: flex; align-items: center; gap: 8px; font-weight: 800; font-size: 14px; }
.left-side table { width: 100%; border-collapse: collapse; font-size: 13px; }
.left-side th { color: var(--muted); font-weight: 600; text-align: left; padding: 0 4px 10px; border-bottom: 1px solid var(--border); }
.left-side td { padding: 9px 4px; border-bottom: 1px solid rgba(36, 52, 77, 0.55); vertical-align: middle; }
.left-side td:first-child { width: 34px; font-weight: 800; color: var(--accent); }
.left-side td:last-child { text-align: right; font-weight: 700; }

.main-right { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 22px; }

/* [복원] LIVE / 예정 요약 카드 */
.live-card { display: flex; flex-direction: column; gap: 10px; }
.live-header { display: flex; justify-content: space-between; align-items: center; padding: 0 4px; font-size: 13px; color: var(--muted); }
.live-box {
	display: flex;
	flex-direction: column;
	gap: 16px;
	padding: 20px 24px;
	background: linear-gradient(180deg, #152238 0%, var(--bg-card) 100%);
	border: 1px solid var(--border);
	border-radius: 14px;
}
.live-box.is-live { border-color: var(--accent); box-shadow: 0 0 0 1px rgba(163, 230, 53, 0.18); }
.live-badge {
	display: inline-flex;
	align-items: center;
	background: var(--live);
	color: #fff;
	font-size: 11px;
	font-weight: 800;
	padding: 3px 9px;
	border-radius: 999px;
}
.live-badge.upcoming { background: #2563eb; }
.live-badge.empty { background: #475569; }
.live-sub { display: flex; align-items: center; gap: 10px; font-size: 13px; color: #cbd5e1; }
.scoreboard { display: flex; justify-content: space-between; align-items: center; padding: 8px 28px; gap: 16px; }
.team { display: flex; align-items: center; gap: 14px; font-size: 26px; font-weight: 800; }
.team .team-logo { width: 52px; height: 52px; }
.score { display: flex; align-items: center; gap: 16px; font-size: 34px; font-weight: 900; }
.score span:nth-child(2) { font-size: 16px; color: var(--muted); font-weight: 600; }
.live-bottom { display: flex; justify-content: space-between; align-items: center; font-size: 13px; color: var(--muted); border-top: 1px solid rgba(36, 52, 77, 0.7); padding-top: 12px; }
.map-list { display: flex; gap: 16px; }
.map-list li { display: flex; gap: 6px; }
.live-footer { white-space: nowrap; }

/* [복원] 일정 섹션 */
.schedule-block { display: flex; flex-direction: column; gap: 10px; }
.card-head { display: flex; justify-content: space-between; align-items: center; padding: 0 4px; font-size: 13px; color: var(--muted); }
.card-tabs { display: flex; align-items: center; gap: 10px; }
.card-tabs a {
	padding: 5px 12px;
	border-radius: 999px;
	border: 1px solid transparent;
	font-size: 14px;
	font-weight: 700;
}
.card-tabs a.active { color: #0b101b; background: var(--accent); }

.date-group { display: flex; flex-direction: column; gap: 10px; margin-top: 6px; }
.date-group-title { font-size: 15px; font-weight: 800; color: var(--text); padding: 2px 4px; }

/* [복원] 경기 카드 */
.match-box {
	display: flex;
	align-items: center;
	min-height: 86px;
	background: var(--bg-card);
	border: 1px solid var(--border);
	border-radius: 14px;
	overflow: hidden;
}
.match-box:hover { border-color: #3b557d; }
.match-time {
	width: 124px;
	flex-shrink: 0;
	align-self: stretch;
	display: flex;
	align-items: center;
	justify-content: center;
	background: var(--bg-sub);
	border-right: 1px solid var(--border);
	font-size: 25px;
	font-weight: 900;
	white-space: nowrap;
}
.match-content { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 6px; padding: 12px 20px; }
.match-row-top { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
.match-row-bottom { display: flex; justify-content: flex-end; align-items: center; gap: 12px; font-size: 12px; color: var(--muted); }

.match-teams-inline {
	flex: 1;
	min-width: 0;
	display: grid;
	grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr);
	align-items: center;
	gap: 16px;
	font-size: 20px;
	white-space: nowrap;
}
.match-teams-done {
	flex: 1;
	min-width: 0;
	display: grid;
	grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr);
	align-items: center;
	gap: 20px;
	font-size: 20px;
	white-space: nowrap;
}
.team-side { display: flex; align-items: center; gap: 10px; min-width: 0; }
.team-side.home { justify-content: flex-end; }
.team-side.away { justify-content: flex-start; }
.match-teams-inline .team-logo,
.match-teams-done .team-logo { width: 34px; height: 34px; flex-shrink: 0; }
.match-vs { font-size: 14px; color: var(--muted); font-weight: 700; padding: 0 4px; }
.match-score-center { font-size: 22px; font-weight: 900; color: var(--accent); padding: 0 8px; white-space: nowrap; }

.match-right-meta { width: 92px; flex-shrink: 0; display: flex; justify-content: flex-end; align-items: center; }
.match-status { font-size: 13px; font-weight: 700; color: #cbd5e1; white-space: nowrap; }
.admin-edit-link {
	font-size: 12px;
	color: var(--accent);
	border: 1px solid rgba(163, 230, 53, 0.45);
	padding: 2px 8px;
	border-radius: 6px;
	white-space: nowrap;
}
.admin-edit-link:hover { background: rgba(163, 230, 53, 0.14); color: #fff; }
.match-venue { white-space: nowrap; }
.team-logo { width: 24px; height: 24px; object-fit: contain; }

/* [복원] 월간 달력 모달 */
.modal-backdrop {
	display: none;
	position: fixed;
	inset: 0;
	background: rgba(0, 0, 0, 0.7);
	justify-content: center;
	align-items: center;
	z-index: 999;
}
.modal-backdrop.open { display: flex; }
.modal-card {
	width: 560px;
	max-width: 94vw;
	background: var(--bg-card);
	border: 1px solid var(--border);
	border-radius: 14px;
	padding: 20px;
	display: flex;
	flex-direction: column;
	gap: 14px;
}
.modal-head { display: flex; justify-content: space-between; align-items: center; gap: 10px; }
.modal-nav { display: flex; align-items: center; gap: 10px; }
.cal-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 6px; }
.cal-weekday { text-align: center; font-size: 12px; color: var(--muted); padding-bottom: 4px; }
.cal-cell {
	height: 60px;
	background: var(--bg-sub);
	border: 1px solid var(--border);
	border-radius: 8px;
	padding: 6px;
	display: flex;
	flex-direction: column;
	justify-content: space-between;
	font-size: 13px;
}
.cal-cell.empty { background: transparent; border-color: transparent; }
.cal-cell.today { border-color: #60a5fa; }
.cal-cell.selected { border-color: var(--accent); }
.cal-cell-count { font-size: 11px; color: var(--accent); font-weight: 700; }
</style>
</head>
<body>

<%@include file="../duoheader.jsp" %>

<!-- 상단 배너 -->
<% if (isValGame) { %>
	<section class="hi-banner">
		<div>
			<div class="banner-eyebrow">
				<img alt="VCT" src="<%= ctxPath %>/img/banner/val.jpg" class="main_img">
				<span>SEASON 2026 / 챌린저스 코리아</span>
			</div>
			<h2>프로 e스포츠 경기 일정</h2>
			<p class="banner-sub">발로란트 · 2026 챌린저스 코리아</p>
			<p class="banner-venue">SEOUL / 잠실 비타500 콜로세움</p>
		</div>
		<div class="banner-date-box">
			<span class="banner-today-pill">기준일 · TODAY</span>
			<div class="banner-date-num"><%= todayStr.substring(5).replace('-', '.') %></div>
		</div>
	</section>
<% } else { %>
	<section class="hi-banner">
		<div>
			<div class="banner-eyebrow">
				<img alt="LCK" src="<%= ctxPath %>/img/banner/lck.jpg" class="main_img">
				<span>SEASON 2026 / LCK FINALS</span>
			</div>
			<h2>프로 e스포츠 경기 일정</h2>
			<p class="banner-sub">리그 오브 레전드 · 2026 우리은행 LCK 파이널</p>
			<p class="banner-venue">SEOUL / LoL PARK</p>
		</div>
		<div class="banner-date-box">
			<span class="banner-today-pill">기준일 · TODAY</span>
			<div class="banner-date-num"><%= todayStr.substring(5).replace('-', '.') %></div>
		</div>
	</section>
<% } %>

<!-- 캘린더 라인 -->
<section class="cal">
	<div>
		<div><%= realMonth %>월 <%= weekOfMonth %>째 주</div>
		<span>(<%= todayStr %> 오늘)</span>
	</div>

	<div class="cal-div">
		<% for (int d = 0; d < 7; d++) {
			boolean isSelected = weekDates[d].equals(selDate) && "date".equals(tab);
		%>
		<a class="cal-ul <%= isSelected ? "active-day" : "" %>"
		   href="<%= baseUrl %>?game=<%= activeGame %>&tab=date&date=<%= weekDates[d] %>&year=<%= realYear %>&month=<%= realMonth %>">
			<ul class="cal-ul" style="border:none; padding:0; background:none;">
				<li><%= weekDays[d] %></li>
				<li><%= weekNums[d] %></li>
				<li><%= weekCounts[d] > 0 ? (weekCounts[d] + "경기") : "경기없음" %></li>
			</ul>
		</a>
		<% } %>
	</div>

	<div class="cal-button">
		<button type="button" onclick="location.href='<%= baseUrl %>?game=<%= activeGame %>&tab=<%= tab %>&date=<%= selDate %>&year=<%= currentYear %>&month=<%= currentMonth %>&modal=cal'">캘린더 보기</button>
	</div>
</section>

<!-- 본문 -->
<section class="main-layout">
	<aside class="left-side">
		<div class="left-side-div">
			<img alt="랭킹 로고" src="<%= ctxPath %>/img/banner/<%= isValGame ? "val.jpg" : "lck.jpg" %>" class="team-logo" onerror="this.style.display='none'">
			<span><%= isValGame ? "VAL POWER RANKINGS" : "LOL POWER RANKINGS" %></span>
		</div>
		<table>
			<tr>
				<th>순위</th>
				<th>팀</th>
				<th>점수</th>
			</tr>

			<%
				if (rankingList == null || rankingList.isEmpty()) {
			%>
			<tr>
				<td colspan="3">랭킹 데이터가 없습니다.</td>
			</tr>
			<%
				} else {
					for (int i = 0; i < rankingList.size(); i++) {
						if (i >= 8) break;
						RankingDTO dto = rankingList.get(i);
						String rankStr = String.format("%d", dto.getRank());
						String logo = dto.getTeamLogo();
						if (logo != null && logo.trim().startsWith("../")) {
							logo = ctxPath + "/" + logo.trim().substring(3);
						}
			%>
			<tr>
				<td><%= rankStr %></td>
				<td class="team-name">
					<% if (logo != null && !logo.trim().isEmpty()) { %>
					<img src="<%= logo %>" width="28" height="26" style="vertical-align: middle;">&nbsp;
					<% } %>
					<a href="<%= ctxPath %>/team/team_detail.jsp?team_idx=<%= dto.getTeamIdx() %>"><%= dto.getTeamName() %></a>
				</td>
				<td><%= dto.getPoints() %></td>
			</tr>
			<%
					}
				}
			%>
		</table>
	</aside>

	<div class="main-right">
		<!-- 상단 진행중 요약 / 없을 시 현재시간 기준 다음 경기 -->
		<%
			boolean isLiveSummary = (liveMatch != null);
			MatchDTO summaryMatch = isLiveSummary ? liveMatch : nextMatchAfterNow;
			MatchResultDTO liveResultDto = isLiveSummary ? dao.GetMatchResult(summaryMatch.getMatchIdx()) : null;
		%>
		<article class="live-card">
			<div class="live-header">
				<span><%= isLiveSummary ? "진행 중 경기" : "다음 경기" %></span>
				<span><%= isLiveSummary ? "LIVE" : "NEXT MATCH" %></span>
			</div>
			<%
				if (summaryMatch != null) {
					TeamDTO t1Dto = teamByIdxMap.get(summaryMatch.getTeam1Idx());
					TeamDTO t2Dto = teamByIdxMap.get(summaryMatch.getTeam2Idx());
					if (t1Dto == null && summaryMatch.getTeam1Idx() > 0) {
						t1Dto = teamdao.selectTeamByIdx(summaryMatch.getTeam1Idx());
						if (t1Dto != null) teamByIdxMap.put(summaryMatch.getTeam1Idx(), t1Dto);
					}
					if (t2Dto == null && summaryMatch.getTeam2Idx() > 0) {
						t2Dto = teamdao.selectTeamByIdx(summaryMatch.getTeam2Idx());
						if (t2Dto != null) teamByIdxMap.put(summaryMatch.getTeam2Idx(), t2Dto);
					}

					String lt1 = (summaryMatch.getTeam1Name() != null && !summaryMatch.getTeam1Name().isBlank())
						? summaryMatch.getTeam1Name()
						: (t1Dto != null ? t1Dto.getTeam_name() : "");
					String lt2 = (summaryMatch.getTeam2Name() != null && !summaryMatch.getTeam2Name().isBlank())
						? summaryMatch.getTeam2Name()
						: (t2Dto != null ? t2Dto.getTeam_name() : "");
					String lLogo1 = (t1Dto != null && t1Dto.getTeam_logo() != null && !t1Dto.getTeam_logo().isBlank())
						? t1Dto.getTeam_logo().trim()
						: teamLogoMap.getOrDefault(lt1.trim().toLowerCase(), "");
					String lLogo2 = (t2Dto != null && t2Dto.getTeam_logo() != null && !t2Dto.getTeam_logo().isBlank())
						? t2Dto.getTeam_logo().trim()
						: teamLogoMap.getOrDefault(lt2.trim().toLowerCase(), "");
			%>
			<div class="live-box <%= isLiveSummary ? "is-live" : "" %>">
				<div class="live-sub">
					<span class="live-badge <%= isLiveSummary ? "" : "upcoming" %>"><%= isLiveSummary ? "LIVE" : "다음 경기" %></span>
					<span><%= summaryMatch.getMatchDate() != null ? viewFmt.format(summaryMatch.getMatchDate()) : "-" %> <%= summaryMatch.getRoundName() != null ? summaryMatch.getRoundName() : "" %> (Bo<%= summaryMatch.getBestOf() %>)</span>
				</div>
				<div class="scoreboard">
					<div class="team">
						<% if (!lLogo1.isEmpty()) { %>
						<img alt="<%= lt1 %>" src="<%= lLogo1 %>" class="team-logo" onerror="this.style.display='none'">
						<% } %>
						<span><%= lt1 %></span>
					</div>
					<div class="score">
						<% if (isLiveSummary) {
							int liveS1 = (liveResultDto != null) ? liveResultDto.getTeam1_score() : 0;
							int liveS2 = (liveResultDto != null) ? liveResultDto.getTeam2_score() : 0;
						%>
							<span><%= liveS1 %></span>
							<span>vs</span>
							<span><%= liveS2 %></span>
						<% } else { %>
							<span>vs</span>
						<% } %>
					</div>
					<div class="team">
						<span><%= lt2 %></span>
						<% if (!lLogo2.isEmpty()) { %>
						<img alt="<%= lt2 %>" src="<%= lLogo2 %>" class="team-logo" onerror="this.style.display='none'">
						<% } %>
					</div>
				</div>
				<div class="live-bottom">
					<div class="map-row">
						<ul class="map-list">
							<li><span>경기장</span><span><%= summaryMatch.getVenueName() != null ? summaryMatch.getVenueName() : "-" %></span></li>
						</ul>
					</div>
					<div class="live-footer">
						<span><%= summaryMatch.getGameName() != null ? summaryMatch.getGameName() : (isValGame ? "발로란트" : "리그 오브 레전드") %> Bo<%= summaryMatch.getBestOf() %></span>
					</div>
				</div>
			</div>
			<% } else { %>
			<div class="live-box">
				<div class="live-sub">
					<span class="live-badge empty">LIVE</span>
					<span>현재 진행 중이거나 예정된 다음 경기가 없습니다.</span>
				</div>
			</div>
			<% } %>
		</article>

		<!-- 본문 경기 목록 (tab=date / tab=all) -->
		<section class="schedule-block">
			<div class="card-head">
				<div class="card-tabs">
					<a href="<%= baseUrl %>?game=<%= activeGame %>&tab=date&date=<%= selDate.isBlank() ? todayStr : selDate %>"
					   class="<%= "date".equals(tab) ? "active" : "" %>"><%= displayDateLabel %></a>
					<a href="<%= baseUrl %>?game=<%= activeGame %>&tab=all"
					   class="<%= "all".equals(tab) ? "active" : "" %>">전체 일정</a>
				</div>
				<span><%= "all".equals(tab) ? "ALL MATCHES BY DATE" : "SELECTED DATE" %></span>
			</div>

			<% if ("all".equals(tab)) {
				if (!allByDateMap.isEmpty()) {
					for (Map.Entry<String, ArrayList<MatchDTO>> entry : allByDateMap.entrySet()) {
						String dateTitle = entry.getKey();
						ArrayList<MatchDTO> dayMatches = entry.getValue();
			%>
			<div class="date-group">
				<div class="date-group-title"><%= dateTitle %></div>
				<% for (int i = 0; i < dayMatches.size(); i++) {
					MatchDTO m = dayMatches.get(i);

					TeamDTO t1Dto = teamByIdxMap.get(m.getTeam1Idx());
					TeamDTO t2Dto = teamByIdxMap.get(m.getTeam2Idx());
					if (t1Dto == null && m.getTeam1Idx() > 0) {
						t1Dto = teamdao.selectTeamByIdx(m.getTeam1Idx());
						if (t1Dto != null) teamByIdxMap.put(m.getTeam1Idx(), t1Dto);
					}
					if (t2Dto == null && m.getTeam2Idx() > 0) {
						t2Dto = teamdao.selectTeamByIdx(m.getTeam2Idx());
						if (t2Dto != null) teamByIdxMap.put(m.getTeam2Idx(), t2Dto);
					}

					String t1 = (m.getTeam1Name() != null && !m.getTeam1Name().isBlank())
						? m.getTeam1Name()
						: (t1Dto != null ? t1Dto.getTeam_name() : "");
					String t2 = (m.getTeam2Name() != null && !m.getTeam2Name().isBlank())
						? m.getTeam2Name()
						: (t2Dto != null ? t2Dto.getTeam_name() : "");
					String logo1 = (t1Dto != null && t1Dto.getTeam_logo() != null && !t1Dto.getTeam_logo().isBlank())
						? t1Dto.getTeam_logo().trim()
						: teamLogoMap.getOrDefault(t1.trim().toLowerCase(), "");
					String logo2 = (t2Dto != null && t2Dto.getTeam_logo() != null && !t2Dto.getTeam_logo().isBlank())
						? t2Dto.getTeam_logo().trim()
						: teamLogoMap.getOrDefault(t2.trim().toLowerCase(), "");
					String round = (m.getRoundName() != null) ? m.getRoundName() : "";
					String st = (m.getStatus() != null) ? m.getStatus().trim() : "";
					String venue = (m.getVenueName() != null) ? m.getVenueName() : "-";
					boolean isDone = "종료".equals(st) || "COMPLETED".equalsIgnoreCase(st);
					boolean isLive = "진행중".equals(st) || "진행 중".equals(st) || "LIVE".equalsIgnoreCase(st);
					boolean showScore = isDone || isLive;

					MatchResultDTO matresultdto = null;
					if (showScore) {
						matresultdto = dao.GetMatchResult(m.getMatchIdx());
					}
				%>
				<div class="match-box">
					<div class="match-time">
						<%= m.getMatchDate() != null ? timeOnlyFmt.format(m.getMatchDate()) : "--:--" %>
					</div>
					<div class="match-content">
						<div class="match-row-top">
							<% if (showScore) { %>
							<div class="match-teams-done">
								<div class="team-side home">
									<% if (!logo1.isEmpty()) { %>
									<img alt="<%= t1 %>" src="<%= logo1 %>" class="team-logo" onerror="this.style.display='none'">
									<% } %>
									<strong><%= t1 %></strong>
								</div>
								<div class="match-score-center">
									<% if (matresultdto != null) { %>
										<%= matresultdto.getTeam1_score() %> : <%= matresultdto.getTeam2_score() %>
									<% } else { %>
										0 : 0
									<% } %>
								</div>
								<div class="team-side away">
									<strong><%= t2 %></strong>
									<% if (!logo2.isEmpty()) { %>
									<img alt="<%= t2 %>" src="<%= logo2 %>" class="team-logo" onerror="this.style.display='none'">
									<% } %>
								</div>
							</div>
							<div class="match-right-meta">
								<span class="match-status"><%= isDone ? "종료" : st %></span>
							</div>
							<% } else { %>
							<div class="match-teams-inline">
								<div class="team-side home">
									<% if (!logo1.isEmpty()) { %>
									<img alt="<%= t1 %>" src="<%= logo1 %>" class="team-logo" onerror="this.style.display='none'">
									<% } %>
									<strong><%= t1 %></strong>
								</div>
								<span class="match-vs">vs</span>
								<div class="team-side away">
									<strong><%= t2 %></strong>
									<% if (!logo2.isEmpty()) { %>
									<img alt="<%= t2 %>" src="<%= logo2 %>" class="team-logo" onerror="this.style.display='none'">
									<% } %>
								</div>
							</div>
							<div class="match-right-meta">
								<span class="match-status"><%= st %></span>
							</div>
							<% } %>
						</div>
						<div class="match-row-bottom">
							<span><%= round.isEmpty() ? ("Bo" + m.getBestOf()) : (round + " · Bo" + m.getBestOf()) %></span>
							<span class="match-venue"><%= venue %></span>
							<% if (isAdmin) { %>
							<a class="admin-edit-link" href="<%= ctxPath %>/admin/match/Match.jsp?idx=<%= m.getMatchIdx() %>">수정</a>
							<% } %>
						</div>
					</div>
				</div>
				<% } %>
			</div>
			<%  }
			   } else { %>
			<div class="match-box">
				<div class="match-time">안내</div>
				<div class="match-content">
					<div class="match-row-top">
						<div class="match-teams-inline">
							<div class="team-side home"></div>
							<span class="match-vs">등록된 경기 일정이 없습니다.</span>
							<div class="team-side away"></div>
						</div>
						<div class="match-right-meta"></div>
					</div>
				</div>
			</div>
			<% }
			} else {
				// tab=date: 날짜 그룹 헤더 없이 선택 날짜의 경기만 출력
				if (dateMatches.size() > 0) {
					for (int i = 0; i < dateMatches.size(); i++) {
						MatchDTO m = dateMatches.get(i);
						TeamDTO t1Dto = teamByIdxMap.get(m.getTeam1Idx());
						TeamDTO t2Dto = teamByIdxMap.get(m.getTeam2Idx());
						if (t1Dto == null && m.getTeam1Idx() > 0) {
							t1Dto = teamdao.selectTeamByIdx(m.getTeam1Idx());
							if (t1Dto != null) teamByIdxMap.put(m.getTeam1Idx(), t1Dto);
						}
						if (t2Dto == null && m.getTeam2Idx() > 0) {
							t2Dto = teamdao.selectTeamByIdx(m.getTeam2Idx());
							if (t2Dto != null) teamByIdxMap.put(m.getTeam2Idx(), t2Dto);
						}

						String t1 = (m.getTeam1Name() != null && !m.getTeam1Name().isBlank())
							? m.getTeam1Name()
							: (t1Dto != null ? t1Dto.getTeam_name() : "");
						String t2 = (m.getTeam2Name() != null && !m.getTeam2Name().isBlank())
							? m.getTeam2Name()
							: (t2Dto != null ? t2Dto.getTeam_name() : "");
						String logo1 = (t1Dto != null && t1Dto.getTeam_logo() != null && !t1Dto.getTeam_logo().isBlank())
							? t1Dto.getTeam_logo().trim()
							: teamLogoMap.getOrDefault(t1.trim().toLowerCase(), "");
						String logo2 = (t2Dto != null && t2Dto.getTeam_logo() != null && !t2Dto.getTeam_logo().isBlank())
							? t2Dto.getTeam_logo().trim()
							: teamLogoMap.getOrDefault(t2.trim().toLowerCase(), "");
						String round = (m.getRoundName() != null) ? m.getRoundName() : "";
						String st = (m.getStatus() != null) ? m.getStatus().trim() : "";
						String venue = (m.getVenueName() != null) ? m.getVenueName() : "-";
						boolean isDone = "종료".equals(st) || "COMPLETED".equalsIgnoreCase(st);
						boolean isLive = "진행중".equals(st) || "진행 중".equals(st) || "LIVE".equalsIgnoreCase(st);
						boolean showScore = isDone || isLive;

						MatchResultDTO matresultdto = null;
						if (showScore) {
							matresultdto = dao.GetMatchResult(m.getMatchIdx());
						}
			%>
			<div class="match-box">
				<div class="match-time">
					<%= m.getMatchDate() != null ? timeOnlyFmt.format(m.getMatchDate()) : "--:--" %>
				</div>
				<div class="match-content">
					<div class="match-row-top">
						<% if (showScore) { %>
						<div class="match-teams-done">
							<div class="team-side home">
								<% if (!logo1.isEmpty()) { %>
								<img alt="<%= t1 %>" src="<%= logo1 %>" class="team-logo" onerror="this.style.display='none'">
								<% } %>
								<strong><%= t1 %></strong>
							</div>
							<div class="match-score-center">
								<% if (matresultdto != null) { %>
									<%= matresultdto.getTeam1_score() %> : <%= matresultdto.getTeam2_score() %>
								<% } else { %>
									0 : 0
								<% } %>
							</div>
							<div class="team-side away">
								<strong><%= t2 %></strong>
								<% if (!logo2.isEmpty()) { %>
								<img alt="<%= t2 %>" src="<%= logo2 %>" class="team-logo" onerror="this.style.display='none'">
								<% } %>
							</div>
						</div>
						<div class="match-right-meta">
							<span class="match-status"><%= isDone ? "종료" : st %></span>
						</div>
						<% } else { %>
						<div class="match-teams-inline">
							<div class="team-side home">
								<% if (!logo1.isEmpty()) { %>
								<img alt="<%= t1 %>" src="<%= logo1 %>" class="team-logo" onerror="this.style.display='none'">
								<% } %>
								<strong><%= t1 %></strong>
							</div>
							<span class="match-vs">vs</span>
							<div class="team-side away">
								<strong><%= t2 %></strong>
								<% if (!logo2.isEmpty()) { %>
								<img alt="<%= t2 %>" src="<%= logo2 %>" class="team-logo" onerror="this.style.display='none'">
								<% } %>
							</div>
						</div>
						<div class="match-right-meta">
							<span class="match-status"><%= st %></span>
						</div>
						<% } %>
					</div>
					<div class="match-row-bottom">
						<span><%= round.isEmpty() ? ("Bo" + m.getBestOf()) : (round + " · Bo" + m.getBestOf()) %></span>
						<span class="match-venue"><%= venue %></span>
						<% if (isAdmin) { %>
						<a class="admin-edit-link" href="<%= ctxPath %>/admin/match/Match.jsp?idx=<%= m.getMatchIdx() %>">수정</a>
						<% } %>
					</div>
				</div>
			</div>
			<%  }
			   } else { %>
			<div class="match-box">
				<div class="match-time">안내</div>
				<div class="match-content">
					<div class="match-row-top">
						<div class="match-teams-inline">
							<div class="team-side home"></div>
							<span class="match-vs">선택한 날짜에 경기 일정이 없습니다.</span>
							<div class="team-side away"></div>
						</div>
						<div class="match-right-meta"></div>
					</div>
				</div>
			</div>
			<% }
			} %>
		</section>
	</div>
</section>

<!-- 월간 달력 모달 -->
<div class="modal-backdrop <%= "cal".equals(modalParam) ? "open" : "" %>" id="calModal">
	<div class="modal-card">
		<div class="modal-head">
			<div class="modal-nav">
				<a href="<%= baseUrl %>?game=<%= activeGame %>&tab=<%= tab %>&date=<%= selDate %>&year=<%= prevYear %>&month=<%= prevMonth %>&modal=cal">◀ 이전 달</a>
				<h3><%= currentYear %>년 <%= currentMonth %>월 경기 캘린더</h3>
				<a href="<%= baseUrl %>?game=<%= activeGame %>&tab=<%= tab %>&date=<%= selDate %>&year=<%= nextYear %>&month=<%= nextMonth %>&modal=cal">다음 달 ▶</a>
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
				   href="<%= baseUrl %>?game=<%= activeGame %>&tab=date&date=<%= dStr %>&year=<%= currentYear %>&month=<%= currentMonth %>">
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
