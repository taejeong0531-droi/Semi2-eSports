<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<section>
	<article>
		<form name="fmd" action="MatchDel_ok.jsp" method="post"
		      onsubmit="return confirm('해당 경기 일정을 정말 삭제하시겠습니까?');">
			<fieldset>
				<legend>MatchDel</legend>
				<label for="delMatchIdx">매치IDX :</label>
				<input id="delMatchIdx" type="text" name="matchIdx" required>
				<input type="submit" value="일정삭제">
			</fieldset>
		</form>
	</article>
</section>
