<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>AddMatch</title>
</head>
<body>
	<section>
		<article>
		<form name="fm" action="addMatch_ok.jsp">
			<fieldset>
				<legend>AddMatch</legend>
				<table>
					<tr>
						<td>게임종목 선택 :</td>
						<td>
							<select name="game_idx">
								<option value="1">리그오브레전드</option>
								<option value="2">발로란트</option>
								<option value="3" hidden="hidden">FC 온라인</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기장 선택: </td>
						<td>
							<select name="vanue_idx">
								<option value="1">롤파크(Lol PARK)</option>
								<option value="2">잠실 비타500 콜로세움</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>1팀 :</td>
						<td>
							<select name="team1_idx">
								<option value="1">1팀</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>2팀 :</td>
						<td>
							<select name="team2_idx">
								<option value="1">2팀</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>경기 일자 :</td>
						
						<td>
							<input type="date" name="date">
							
						</td>
					</tr>
					<tr>
						<td>경기 시간 :</td>
						<td>
							<input type="time" name="time">
						</td>
					</tr>

					<tr>
						<td>라운드 선택 :</td>
						<td>
							<select name="round_name">
								<option>1라운드</option>
								<option>2라운드</option>
								<option>3라운드</option>
								<option>4라운드</option>
								<option>5라운드</option>
								<option>결승</option>
							</select>
						</td>
					</tr>
					<tr>
						<td>다전제 선택:</td>
						<td>
							<select name="best_of">
								<option>3</option>
								<option>5</option>
							</select>
						</td>
					</tr>
					<tr>
						<td colspan="2"><input type="submit" value="추가하기"></td>
					</tr>
					
				</table>
			</fieldset>
		</form>
		</article>
	</section>
</body>
</html>