<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.project2.match.MatchDAO" %>
<%@ page import="com.project2.match.MatchDTO" %>
<%@ page import="com.project2.team.TeamDAO" %>
<%@ page import="com.project2.team.TeamDTO" %>

<jsp:useBean id="matdao" class="com.project2.match.MatchDAO" />
<jsp:useBean id="teamdao" class="com.project2.team.TeamDAO" />

<%!
	private String resolveTeamLogo(String ctxPath, String teamName, String dbLogo) {
		if (teamName != null && !teamName.trim().isEmpty()) {
			String key = teamName.trim().toLowerCase().replaceAll("[\\s_-]", "");
			String file = null;
			if (key.contains("bnk")) file = "Bnk.png";
			else if (key.contains("brion")) file = "Brion.png";
			else if (key.contains("dnsoop") || key.contains("dns")) file = "DnSoop.png";
			else if (key.contains("dplus") || key.contains("kia") || key.contains("dk")) file = "DplusKia.png";
			else if (key.contains("gen")) file = "Geng.png";
			else if (key.contains("hanwa") || key.contains("hle")) file = "Hanwa.png";
			else if (key.contains("kiwoom") || key.contains("drx")) file = "Kiwoom.png";
			else if (key.contains("kt")) file = "Kt.png";
			else if (key.contains("nongshim") || key.contains("ns")) file = "NongShim.png";
			else if (key.contains("t1")) file = "T1.png";

			if (file != null) {
				return ctxPath + "/img/images/" + file;
			}
		}
		if (dbLogo != null && !dbLogo.trim().isEmpty()) {
			String raw = dbLogo.trim();
			if (raw.startsWith("../")) {
				return ctxPath + "/" + raw.substring(3);
			}
			if (raw.startsWith("/")) {
				return ctxPath + raw;
			}
			return ctxPath + "/img/images/" + raw;
		}
		return "";
	}
%>

<%
	String ctxPath = request.getContextPath();

	ArrayList<MatchDTO> allList = matdao.MatchAllList();
	if (allList == null) allList = new ArrayList<MatchDTO>();

	Map<Integer, TeamDTO> teamByIdxMap = new HashMap<Integer, TeamDTO>();
	ArrayList<TeamDTO> teamList = teamdao.TeamNameList();
	if (teamList != null) {
		for (int t = 0; t < teamList.size(); t++) {
			TeamDTO td = teamList.get(t);
			teamByIdxMap.put(td.getTeam_idx(), td);
		}
	}

	SimpleDateFormat groupDateFmt = new SimpleDateFormat("E M월 d일", Locale.KOREAN);
	SimpleDateFormat timeOnlyFmt = new SimpleDateFormat("HH:mm");

	final long TWO_WEEKS_MS = 14L * 24L * 60L * 60L * 1000L;
	long nowMs = System.currentTimeMillis();
	long windowEndMs = nowMs + TWO_WEEKS_MS;

	Map<String, ArrayList<MatchDTO>> allByDateMap = new LinkedHashMap<String, ArrayList<MatchDTO>>();
	for (int i = 0; i < allList.size(); i++) {
		MatchDTO m = allList.get(i);
		Date mDate = m.getMatchDate();
		String dKey = (mDate != null) ? groupDateFmt.format(mDate) : "날짜 미정";
		ArrayList<MatchDTO> grp = allByDateMap.get(dKey);
		if (grp == null) {
			grp = new ArrayList<MatchDTO>();
			allByDateMap.put(dKey, grp);
		}
		grp.add(m);
	}
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>경기 선택 - 좌석 예매</title>
<link rel="stylesheet" href="<%= ctxPath %>/css/All.css">
<style>
	:root {
		--bg-page: #070c14;
		--bg-card: #101929;
		--bg-sub: #0b121e;
		--border: #24344d;
		--text: #eef2f7;
		--muted: #8fa3bd;
		--accent: #a3e635;
	}
	html, body {
		margin: 0;
		padding: 0;
		min-height: 100%;
	}
	body {
		min-height: 100vh;
		display: flex;
		flex-direction: column;
		background: var(--bg-page);
		color: var(--text);
		font-family: "Pretendard", "Malgun Gothic", sans-serif;
	}
	.select-shell {
		flex: 1 0 auto;
		width: calc(100% - 32px);
		max-width: 1200px;
		margin: 18px auto 36px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}
	.select-head {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		padding: 0 4px;
	}
	.select-head h1 { margin: 0; font-size: 24px; font-weight: 800; }
	.select-head span { font-size: 13px; color: var(--muted); }
	.date-group { display: flex; flex-direction: column; gap: 10px; }
	.date-group-title { font-size: 15px; font-weight: 800; padding: 2px 4px; }
	.match-link { display: block; color: inherit; text-decoration: none; }
	.match-box {
		display: flex;
		align-items: center;
		min-height: 86px;
		background: var(--bg-card);
		border: 1px solid var(--border);
		border-radius: 14px;
		overflow: hidden;
		transition: border-color 0.15s ease, transform 0.15s ease;
	}
	.match-link:hover .match-box {
		border-color: var(--accent);
		transform: translateY(-1px);
	}
	.match-box.is-disabled {
		opacity: 0.65;
		cursor: not-allowed;
	}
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
	}
	.match-content { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 6px; padding: 12px 20px; }
	.match-row-top { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
	.match-row-bottom { display: flex; justify-content: flex-end; align-items: center; gap: 12px; font-size: 12px; color: var(--muted); }
	.match-teams-inline {
		flex: 1;
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr);
		align-items: center;
		gap: 16px;
		font-size: 20px;
	}
	.team-side { display: flex; align-items: center; gap: 10px; min-width: 0; }
	.team-side.home { justify-content: flex-end; }
	.team-side.away { justify-content: flex-start; }
	.team-logo { width: 34px; height: 34px; object-fit: contain; flex-shrink: 0; }
	.match-vs { font-size: 14px; color: var(--muted); font-weight: 700; }
	.match-right-meta { width: 110px; flex-shrink: 0; display: flex; justify-content: flex-end; }
	.match-status { font-size: 13px; font-weight: 700; color: var(--accent); }
	.match-box.is-disabled .match-status { color: var(--muted); }
	
	html {
		-webkit-text-size-adjust: 100%;
		font-size: 16px;
	}
	
	.site-header,
	.site-footer,
	.duo-header,
	.duo-footer,
	header.site-header,
	footer.site-footer {
		width: calc(100% - 32px) !important;
		max-width: 1200px !important;
		margin-left: auto !important;
		margin-right: auto !important;
		box-sizing: border-box !important;
		font-size: 14px !important;
	}
	
	.site-header .header-inner,
	.duo-header .header-inner {
		width: 100% !important;
		max-width: none !important;
		box-sizing: border-box !important;
	}
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
</style>
</head>
<body>
	<jsp:include page="/duoheader.jsp" />

	<main class="select-shell">
		<div class="select-head">
			<h1>전체 경기 일정 선택</h1>
			<span>오늘 경기 시작 시각부터 +2주 이내 예매 가능</span>
		</div>

		<% if (allByDateMap.isEmpty()) { %>
			<div class="match-box is-disabled">
				<div class="match-time">안내</div>
				<div class="match-content">등록된 경기 일정이 없습니다.</div>
			</div>
		<% } else {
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

					String t1 = (m.getTeam1Name() != null && !m.getTeam1Name().isBlank())
						? m.getTeam1Name()
						: (t1Dto != null ? t1Dto.getTeam_name() : "");
					String t2 = (m.getTeam2Name() != null && !m.getTeam2Name().isBlank())
						? m.getTeam2Name()
						: (t2Dto != null ? t2Dto.getTeam_name() : "");
					String logo1 = resolveTeamLogo(ctxPath, t1, t1Dto != null ? t1Dto.getTeam_logo() : null);
					String logo2 = resolveTeamLogo(ctxPath, t2, t2Dto != null ? t2Dto.getTeam_logo() : null);

					Date mDate = m.getMatchDate();
					boolean canReserve = false;
					String statusLabel = "예매마감";

					if (mDate == null) {
						canReserve = false;
						statusLabel = "예매마감";
					} else {
						long mMs = mDate.getTime();
						if (mMs < nowMs) {
							canReserve = false;
							statusLabel = "예매마감";
						} else if (mMs > windowEndMs) {
							canReserve = false;
							statusLabel = "예매예정";
						} else {
							canReserve = true;
							statusLabel = "예매가능";
						}
					}

					String round = (m.getRoundName() != null) ? m.getRoundName() : "";
					String venue = (m.getVenueName() != null) ? m.getVenueName() : "-";
					String targetUrl = ctxPath + "/seat/seatSelect?matchId=" + m.getMatchIdx();
				%>
					<% if (canReserve) { %>
						<a class="match-link" href="<%= targetUrl %>">
					<% } %>
						<div class="match-box <%= canReserve ? "" : "is-disabled" %>">
							<div class="match-time">
								<%= mDate != null ? timeOnlyFmt.format(mDate) : "--:--" %>
							</div>
							<div class="match-content">
								<div class="match-row-top">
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
										<span class="match-status"><%= statusLabel %></span>
									</div>
								</div>
								<div class="match-row-bottom">
									<span><%= m.getGameName() != null ? m.getGameName() : "" %></span>
									<span><%= round.isEmpty() ? ("Bo" + m.getBestOf()) : (round + " · Bo" + m.getBestOf()) %></span>
									<span><%= venue %></span>
								</div>
							</div>
						</div>
					<% if (canReserve) { %>
						</a>
					<% } %>
				<% } %>
			</div>
		<%  }
		   } %>
	</main>

	<jsp:include page="/duofooter.jsp" />
</body>
</html>