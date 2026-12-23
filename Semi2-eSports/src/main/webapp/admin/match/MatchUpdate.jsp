<%@page import="com.project2.match.MatchDTO"%>
<%@page import="com.project2.team.TeamDTO"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.sql.Timestamp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<jsp:useBean id="teamdao" class="com.project2.team.TeamDAO"></jsp:useBean>
<jsp:useBean id="matdao" class="com.project2.match.MatchDAO"></jsp:useBean>
<%
	String idxStr = request.getParameter("idx");
	MatchDTO dto = null;
	String dateVal = "";
	String timeVal = "";
	String loadMsg = "";

	int gameIdx = -1;
	int venueIdx = -1;
	int team1Idx = -1;
	int team2Idx = -1;
	int bestOf = 3;
	String roundName = "";
	String status = "예정";

	if (idxStr != null && !idxStr.trim().equals("")) {
		try {
			int idx = Integer.parseInt(idxStr.trim());
			dto = matdao.MatchList(idx); // MATCH_SCHEDULE 단건 조회 메서드
			if (dto != null) {
				gameIdx = dto.getGameIdx();
				venueIdx = dto.getVenueIdx();
				team1Idx = dto.getTeam1Idx();
				team2Idx = dto.getTeam2Idx();
				bestOf = dto.getBestOf();
				roundName = (dto.getRoundName() != null) ? dto.getRoundName() : "";
				status = (dto.getStatus() != null) ? dto.getStatus() : "예정";

				Timestamp matchDate = dto.getMatchDate();
				if (matchDate != null) {
					dateVal = new SimpleDateFormat("yyyy-MM-dd").format(matchDate);
					timeVal = new SimpleDateFormat("HH:mm").format(matchDate);
				}
			} else {
				loadMsg = "해당 매치IDX(" + idx + ") 정보가 없습니다.";
			}
		} catch (NumberFormatException e) {
			loadMsg = "매치IDX는 숫자만 입력해 주세요.";
		} catch (Exception e) {
			loadMsg = "정보를 불러오는 중 오류가 발생했습니다.";
		}
	}
%>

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

function loadData() {
	var idx = document.fm.matchIdx.value.trim();
	if (!idx) {
		alert("매치IDX를 입력해 주세요.");
		document.fm.matchIdx.focus();
		return;
	}
	location.href = "MatchUpdate.jsp?idx=" + encodeURIComponent(idx);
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
				<% if (!loadMsg.equals("")) { %>
					<p style="color: #c00;"><%= loadMsg %></p>
				<% } %>
				<table>
					<tr>
						<td>매치IDX :</td>
						<td><input type="text" name="matchIdx" size="4" value="<%= idxStr != null ? idxStr : "" %>"></td>
						<td><input type="button" name="search" value="정보불러오기" onclick="loadData()"></td>
					</tr>
					<tr>
						<td>게임종목 선택 :</td>
						<td>
							<select name="gameIdx">
								<option value="1" <%= gameIdx == 1 ? "selected" : "" %>>리그오브레전드</option>
								<option value="2" <%= gameIdx == 2 ? "selected" : "" %>>발로란트</option>
								<option value="3" hidden="hidden" <%= gameIdx == 3 ? "selected" : "" %>>FC 온라인</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기장 선택 :</td>
						<td>
							<select name="venueIdx">
								<option value="1" <%= venueIdx == 1 ? "selected" : "" %>>롤파크(LoL PARK)</option>
								<option value="2" <%= venueIdx == 2 ? "selected" : "" %>>잠실 비타500 콜로세움</option>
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
										int tIdx = arr.get(i).getTeam_idx();
										String tName = arr.get(i).getTeam_name();
							%>
										<option value="<%= tIdx %>" <%= tIdx == team1Idx ? "selected" : "" %>><%= tName %></option>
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
										int tIdx = arr.get(i).getTeam_idx();
										String tName = arr.get(i).getTeam_name();
							%>
										<option value="<%= tIdx %>" <%= tIdx == team2Idx ? "selected" : "" %>><%= tName %></option>
							<%
									}
								}
							%>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기 일자 :</td>
						<td><input type="date" name="date" value="<%= dateVal %>"></td>
					</tr>
					<tr>
						<td>경기 시간 :</td>
						<td><input type="time" name="time" step="300" value="<%= timeVal %>"></td>
					</tr>
					<tr>
						<td>라운드 선택 :</td>
						<td>
							<select name="roundName">
								<option value="1라운드" <%= "1라운드".equals(roundName) ? "selected" : "" %>>1라운드</option>
								<option value="2라운드" <%= "2라운드".equals(roundName) ? "selected" : "" %>>2라운드</option>
								<option value="3라운드" <%= "3라운드".equals(roundName) ? "selected" : "" %>>3라운드</option>
								<option value="4라운드" <%= "4라운드".equals(roundName) ? "selected" : "" %>>4라운드</option>
								<option value="5라운드" <%= "5라운드".equals(roundName) ? "selected" : "" %>>5라운드</option>
								<option value="결승" <%= "결승".equals(roundName) ? "selected" : "" %>>결승</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>다전제 선택 :</td>
						<td>
							<select name="bestOf">
								<option value="1" <%= bestOf == 1 ? "selected" : "" %>>1</option>
								<option value="3" <%= bestOf == 3 ? "selected" : "" %>>3</option>
								<option value="5" <%= bestOf == 5 ? "selected" : "" %>>5</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>상태 :</td>
						<td>
							<select name="status">
								<option value="예정" <%= "예정".equals(status) ? "selected" : "" %>>예정</option>
								<option value="진행중" <%= "진행중".equals(status) ? "selected" : "" %>>진행중</option>
								<option value="종료" <%= "종료".equals(status) ? "selected" : "" %>>종료</option>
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
