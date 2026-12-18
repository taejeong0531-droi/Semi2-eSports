<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>MatchSchedule.jsp</title>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }

section{
border: 1px solid red;
}
aricle{
border: 1px solid blue;
}
div{
border: 1px solid black;
}
header{
	display: flex;
}
header div{
	display: flex;
	justify-content: space-between;
}
.hi-banner{
	display: flex;
	justify-content: space-between;
}
.cal{
	display: flex;
}
.cal-div{
	display: flex;
	
}
ul{
	list-style-type: none;
}
.left-side {
    width: 280px;
    flex-shrink: 0; /*창이 좁아져도 280 폭을 꽉 지키라는 뜻*/
    padding: 16px;
    border: 1px solid black; /* 영역 확인용 테두리 */
    display: flex;
    flex-direction: column; /*열로 정렬하겠다는뜻*/
    gap: 14px; /* 안쪽 덩어리들 세로 간격 */
}

.left-side-div {
    display: flex;
    align-items: center; /* 로고와 글자 세로 가운데 정렬 */
    gap: 8px;            /* 로고와 글자 사이 간격 */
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
		<ul>
			<li>월</li>
			<li>07</li>
			<li>경기없음</li>
		</ul>
		<ul>
			<li>화</li>
			<li>08</li>
			<li>경기없음</li>
		</ul>
		<ul>
			<li>수</li>
			<li>09</li>
			<li>경기없음</li>
		</ul>
		<ul>
			<li>목</li>
			<li>10</li>
			<li>경기없음</li>
		</ul>
		<ul>
			<li>금</li>
			<li>11</li>
			<li>경기없음</li>
		</ul>
		<ul>
			<li>토</li>
			<li>12</li>
			<li>결승 진출전</li>
		</ul>
		<ul>
			<li>일</li>
			<li>13</li>
			<li>최종 결승전</li>
		</ul>
	</div>

	<div>
		<button type="button">캘린더 보기</button>
	</div>
</section>

<!-- 본문 -->
<section>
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
	<div>
		<!-- 진행 중인 경기 -->
		<article>
			<div>
				<span>진행 중인 경기</span>
				<span>LIVE MATCH</span>
			</div>
			<div>
				<span>LIVE</span>
				<span>실시간 - 9월 13일 일 14:00 결승전 (Bo5)</span>
			</div>
			<div>
				<div>
					<img alt="GEN" src="">
					<span>GEN</span>
				</div>
				<div>
					<span>1</span>
					<span>vs</span>
					<span>1</span>
				</div>
				<div>
					<span>HLE</span>
					<img alt="HLE" src="">
				</div>
			</div>
			<div>
				<ul>
					<li>
						<span>Map 1</span>
						<span>GEN 승</span>
					</li>
					<li>
						<span>Map 2</span>
						<span>HLE 승</span>
					</li>
					<li>
						<span>Map 3</span>
						<span>ING</span>
					</li>
				</ul>
			</div>
			<div>
				<span>2026 LCK FINALS Bo5</span>
				<div>
					<button type="button">실시간 중계 시청</button>
					<div>100명 시청중</div>
				</div>
			</div>
		</article>

		<!-- 오늘 경기 일정 -->
		<article>
			<div>
				<div>
					<span>오늘 경기 일정</span>
					<a href="#">9월 13일(오늘)</a>
					<a href="#">9월 12일(종료)</a>
					<a href="#">전체 일정</a>
				</div>
				<span>토너먼트 진행</span>
			</div>
			<div>
				<div>14:00</div>
				<ul>
					<li>Gen.G vs 한화생명e스포츠</li>
					<li>결승전 Bo5 생중계 진행 중</li>
				</ul>
				<div>
					<button type="button">중계 화면</button>
				</div>
			</div>
		</article>

		<!-- 종료된 경기 -->
		<article>
			<div>
				<span>종료된 경기</span>
				<span>COMPLETED MATCHES</span>
			</div>
			<div>
				<div>9월 12일 토 14:00</div>
				<div>
					<div>한화생명e스포츠 vs T1</div>
					<div>결승 진출전 · Bo5</div>
				</div>
				<div>3 : 1</div>
				<div>
					<button type="button">하이라이트</button>
					<button type="button">VOD 보기</button>
				</div>
			</div>
		</article>
	</div>
</section>

</body>
</html>
