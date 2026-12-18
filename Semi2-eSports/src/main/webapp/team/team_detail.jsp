<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String idxParam = request.getParameter("team_idx");
    int teamIdx = 0;
    try {
        teamIdx = Integer.parseInt(idxParam);
    } catch (Exception e) {
        teamIdx = 0;
    }

    // TODO: 나중엔 TeamDAO로 teamIdx 기준 조회해서 아래 값 채우기
    // TeamDAO dao = new TeamDAO();
    // TeamDTO team = dao.selectTeamByIdx(teamIdx);

    String league = "LCK";
    String rankText = "POWER RANK / 01";
    String logo = "images/Geng.png";
    String nameEn = "Gen.G";
    String nameKo = "젠지";
    String game = "LEAGUE OF LEGENDS";
    int score = 96;

    if (teamIdx == 2) {
        rankText = "POWER RANK / 02";
        logo = "images/t1.png";
        nameEn = "T1";
        nameKo = "티원";
        score = 93;
    } else if (teamIdx == 3) {
        rankText = "POWER RANK / 03";
        logo = "images/hle.png";
        nameEn = "Hanwha Life Esports";
        nameKo = "한화생명e스포츠";
        score = 89;
    }

    // 예시 데이터 (DB 연동 시 match / player 리스트로 교체)
    String[][] recentMatches = {
        {"07.22", "KT Rolster", "2 : 0", "W"},
        {"07.20", "Dplus KIA", "2 : 1", "W"}
    };
    String[][] schedules = {
        {"07.26", "Nongshim RedForce", "17:00 KST"},
        {"07.29", "BNK FEARX", "19:00 KST"}
    };
    String[][] roster = {
        {"1", "01", "Kiin", "TOP"},
        {"2", "02", "Canyon", "JGL"},
        {"3", "03", "Chovy", "MID"},
        {"4", "04", "Ruler", "ADC"},
        {"5", "05", "Duro", "SUP"}
    };
%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title><%= nameEn %> - TEAM PROFILE</title>
<style>

</style>
</head>
<body>

    <!-- 상단 바 -->
    <div class="top-bar">
        <table style="border:none;">
            <tr>
                <td style="border:none; padding:0;"><a href="../index.jsp">&larr; 랭킹</a></td>
                <td style="border:none; padding:0; text-align:center;" class="muted">TEAM PROFILE</td>
                <td style="border:none; padding:0; text-align:right;"><span class="badge"><%= league %></span></td>
            </tr>
        </table>
    </div>

    <!-- 팀 프로필 카드 -->
    <div class="card profile-card">
        <div class="muted"><%= rankText %></div>
        <table style="margin-top:10px;">
            <tr>
                <td style="border:none; width:82px; padding:0;">
                    <img src="<%= logo %>" width="70" height="70" style="background:#fff; border-radius:10px; padding:4px;">
                </td>
                <td style="border:none; padding:0;">
                    <h2 style="margin:0;"><%= nameEn %></h2>
                    <div class="muted"><%= nameKo %></div>
                </td>
                <td style="border:none; padding:0; text-align:right; vertical-align:bottom;">
                    <div class="muted">SCORE</div>
                    <div style="font-size:28px; font-weight:bold; color:#c4b5fd;"><%= score %></div>
                </td>
            </tr>
        </table>
        <div style="margin-top:14px;">
            <span class="badge">KOR</span>
            <span class="badge"><%= game %></span>
        </div>
    </div>

    <!-- 최근 전적 -->
    <h3 class="section-title">최근 전적</h3>
    <div class="card">
        <div class="form-box">
            최근 5경기 · 4승 1패
            <span style="float:right;">
                <span class="form-chip chip-w">W</span>
                <span class="form-chip chip-w">W</span>
                <span class="form-chip chip-l">L</span>
                <span class="form-chip chip-w">W</span>
                <span class="form-chip chip-w">W</span>
            </span>
        </div>
        <table>
            <% for (String[] m : recentMatches) { %>
            <tr>
                <td class="muted" style="width:60px;"><%= m[0] %></td>
                <td><%= m[1] %></td>
                <td class="right"><%= m[2] %></td>
                <td class="right <%= "W".equals(m[3]) ? "win" : "loss" %>" style="width:32px;"><%= m[3] %></td>
            </tr>
            <% } %>
        </table>
    </div>

    <!-- 경기 일정 -->
    <h3 class="section-title">경기 일정</h3>
    <div class="card">
        <table>
            <% for (String[] s : schedules) { %>
            <tr>
                <td class="muted" style="width:60px;"><%= s[0] %></td>
                <td><%= s[1] %></td>
                <td class="right" style="color:#c4b5fd;"><%= s[2] %></td>
            </tr>
            <% } %>
        </table>
    </div>

    <!-- 선수 명단 -->
    <h3 class="section-title">선수 명단</h3>
    <div class="card" style="padding:6px 14px;">
        <table>
            <% for (String[] p : roster) { %>
            <tr class="roster-row">
                <td class="muted" style="width:36px;"><%= p[1] %></td>
                <td>
                    <a href="playerDetail.jsp?player_idx=<%= p[0] %>" style="display:block;">
                        <strong><%= p[2] %></strong>
                    </a>
                </td>
                <td class="right" style="width:70px;">
                    <span class="badge"><%= p[3] %></span>
                </td>
                <td class="right muted" style="width:20px;">&rsaquo;</td>
            </tr>
            <% } %>
        </table>
    </div>

    <p class="muted" style="border-top:1px solid #252734; padding-top:12px;">
        전적과 일정은 화면 설명을 위한 예시 데이터입니다.
    </p>

</body>
</html>