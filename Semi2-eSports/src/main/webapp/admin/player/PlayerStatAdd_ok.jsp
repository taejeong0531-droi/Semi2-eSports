<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.project2.match.*, com.project2.player.*" %>
<%
  String msg = "입력값을 확인해주세요. 한 선수의 네 칸은 모두 채워야 합니다.";
  String next = null;

  try {
    int matchIdx = Integer.parseInt(request.getParameter("match_idx"));
    int setNo = Integer.parseInt(request.getParameter("set_no"));
    MatchDTO m = new MatchDAO().MatchList(matchIdx);

    if (setNo < 1 || setNo > m.getBestOf()) {
      msg = "이 경기에 없는 세트입니다.";
    } else {
      List<int[]> rows = new ArrayList<int[]>();
      String[] keys = { "k_", "d_", "a_", "cs_" };
      boolean valid = true;

      for (int teamIdx : new int[] { m.getTeam1Idx(), m.getTeam2Idx() }) {
        for (PlayerDTO p : new PlayerDAO().getPlayersByTeam(teamIdx)) {
          int[] row = { p.getPlayer_idx(), teamIdx, 0, 0, 0, 0 };
          int filled = 0;
          for (int i = 0; i < 4; i++) {
            String v = request.getParameter(keys[i] + p.getPlayer_idx());
            if (v != null && !v.trim().isEmpty()) {
              row[2 + i] = Integer.parseInt(v.trim());
              if (row[2 + i] < 0) valid = false;
              filled++;
            }
          }
          if (filled == 4) rows.add(row);
          else if (filled > 0) valid = false;
        }
      }

      if (valid && !rows.isEmpty()) {
        if (new PlayerDAO().saveSetStats(matchIdx, setNo, rows)) {
          msg = rows.size() + "명의 기록을 저장했습니다.";
          next = "PlayerStatAdd.jsp?match_idx=" + matchIdx + "&set_no=" + setNo;
        } else {
          msg = "저장에 실패했습니다. 콘솔을 확인해주세요.";
        }
      }
    }
  } catch (NumberFormatException ignored) {}
%>
<script>
  alert("<%= msg %>");
  <% if (next != null) { %>location.href = "<%= next %>";<% } else { %>history.back();<% } %>
</script>
