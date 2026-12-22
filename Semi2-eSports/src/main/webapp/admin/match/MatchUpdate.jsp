<%@page import="java.util.ArrayList"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.project2.team.TeamDTO" %>
<jsp:useBean id="teamdao" class="com.project2.team.TeamDAO"></jsp:useBean>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>MatchUpdate.jsp</title>
<script>
function check() {
	var fm = document.fm;
	var matchIdx = fm.matchIdx.value.trim();
	var date = fm.date.value.trim();
	var time = fm.time.value.trim();
	var roundName = fm.roundName ? fm.roundName.value.trim() : "";
	var sameTeamConfirmed = fm.sameTeamConfirmed;
	sameTeamConfirmed.value = "N";

	if (!matchIdx) {
		alert("매치IDX를 입력해 주세요.");
		fm.matchIdx.focus();
		return false;
	}
	if (!fm.gameIdx.value) {
		alert("게임을 선택해 주세요.");
		fm.gameIdx.focus();
		return false;
	}
	if (!fm.venueIdx.value) {
		alert("경기장을 선택해 주세요.");
		fm.venueIdx.focus();
		return false;
	}
	if (!roundName) {
		alert("라운드를 입력해 주세요.");
		fm.roundName.focus();
		return false;
	}
	if (!date) {
		alert("경기 일자를 선택해 주세요.");
		fm.date.focus();
		return false;
	}
	if (!time) {
		alert("경기 시간을 선택해 주세요.");
		fm.time.focus();
		return false;
	}

	if (fm.team1Idx.value === fm.team2Idx.value) {
		var firstOk = confirm("1팀과 2팀이 동일합니다. 정말 같은 팀 경기로 등록하시겠습니까?");
		if (!firstOk) {
			fm.team2Idx.focus();
			return false;
		}

		var secondOk = confirm("2차 확인: 이벤트/내전 매치가 맞습니까? 계속 진행하려면 확인을 눌러주세요.");
		if (!secondOk) {
			fm.team2Idx.focus();
			return false;
		}

		sameTeamConfirmed.value = "Y";
	}
	return true;
}
</script>
</head>
<body>
	<section>
		<article>
		<form name="fm" action="MatchUpdate_ok.jsp" method="post" onsubmit="return check()">
		<input type="hidden" name="sameTeamConfirmed" value="N">
			<fieldset>
				<legend>MatchUpdate</legend>
				<table>
					<tr>
						<td>매치IDX :</td>
						<td><input type="text" name="matchIdx" size="4"></td>
						<td><input type="submit" name="search"value="정보불러오기" ></td>
					</tr>
					<tr>
						<td>게임종목 선택 :</td>
						<td>
							<select name="gameIdx">
								<option value="1">리그오브레전드</option>
								<option value="2">발로란트</option>
								<option value="3" hidden="hidden">FC 온라인</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기장 선택 :</td>
						<td>
							<select name="venueIdx">
								<option value="1">롤파크(LoL PARK)</option>
								<option value="2">잠실 비타500 콜로세움</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>1팀 :</td>
						<td>
							<select name="team1Idx">
							<%
								ArrayList<TeamDTO> arr = teamdao.TeamNameList();
								if (arr != null) {
									for (int i = 0; i < arr.size(); i++) {
							%>
										<option value="<%= arr.get(i).getTeam_idx() %>"><%= arr.get(i).getTeam_name() %></option>
							<%
									}
								}
							%>
							</select>
						</td>
					</tr>
					<tr>
						<td>2팀 :</td>
						<td>
							<select name="team2Idx">
							<%
								if (arr != null) {
									for (int i = 0; i < arr.size(); i++) {
							%>
										<option value="<%= arr.get(i).getTeam_idx() %>"><%= arr.get(i).getTeam_name() %></option>
							<%
									}
								}
							%>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기 일자 :</td>
						<td><input type="date" name="date"></td>
					</tr>
					<tr>
						<td>경기 시간 :</td>
						<td><input type="time" name="time" step="300"></td>
					</tr>
					<tr>
						<td>라운드 선택 :</td>
						<td>
							<select name="roundName">
								<option value="1라운드">1라운드</option>
								<option value="2라운드">2라운드</option>
								<option value="3라운드">3라운드</option>
								<option value="4라운드">4라운드</option>
								<option value="5라운드">5라운드</option>
								<option value="결승">결승</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>다전제 선택 :</td>
						<td>
							<select name="bestOf">
								<option value="1">1</option>
								<option value="3" selected="selected">3</option>
								<option value="5">5</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>상태 :</td>
						<td>
							<select name="status">
								<option value="예정">예정</option>
								<option value="진행중">진행중</option>
								<option value="종료">종료</option>
							</select>
						</td>
					</tr>
					<tr>
						<td colspan="2"><input type="submit" value="업데이트 하기"></td>
					</tr>
				</table>
			</fieldset>
			
		</form>
		</article>
	</section>
</body>
</html>
