<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>taejeong</title>
<style type="text/css">
/* 헤더 레이아웃 */
header, .header-left, .header-right, header nav {
	display: flex;
	align-items: center;
}
header { justify-content: space-between; }
.header-left { gap: 20px; }
.header-right { gap: 20px; }
header nav { gap: 16px; }

/* 드롭다운 */
.nav-dropdown { position: relative; }
.nav-link,
.dropdown-menu a { white-space: nowrap; }

.dropdown-menu {
	display: none;
	position: absolute;
	top: 100%;
	left: 0;
	min-width: 140px;
	margin-top: 4px;
	padding: 6px 0;
	background: #141e30;
	border: 1px solid #2b3a55;
	border-radius: 8px;
}
.nav-dropdown:hover .dropdown-menu { display: block; }
.dropdown-menu a {
	display: block;
	padding: 8px 14px;
}


</style>
</head>
<body>
<!-- 헤더 -->
<header>
	<div>
		<nav>
			<a href="../index.jsp">taejeong</a>
			<div class="nav-dropdown">
				    <a href="/Semi2-eSports/game/MatchSchedule.jsp" class="nav-link">경기일정 ▾</a>
				<ul class="dropdown-menu">
			        <li><a href="/Semi2-eSports/game/MatchSchedule.jsp?game=lol">LoL</a></li>
			        <li><a href="/Semi2-eSports/game/MatchSchedule.jsp?game=val">발로란트</a></li>
			        <li><a href="/Semi2-eSports/game/MatchSchedule.jsp?game=ow">오버워치</a></li>
			    </ul>

			</div>
			<a href="/Semi2-eSports/ranking/ranking.jsp">랭킹</a>
			<a href="#">리그</a>
			<a href="#">팀/선수</a>
			<a href="/Semi2-eSports/game/MatchSchedule.jsp">예매하기</a>
		</nav>
	</div>
	<div>
		<span>LEAGUE OF LEGENDS / LCK</span>
		<span>KST / 한국 시간</span>
	</div>
</header>
	
</body>
</html>