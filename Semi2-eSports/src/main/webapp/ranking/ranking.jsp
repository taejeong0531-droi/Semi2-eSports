<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import = "java.util.*" %>
<%@ page import = "com.project2.team.*" %>
<%@ page import = "com.project2.matchresult.*" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>

<link rel="stylesheet" href="<%= request.getContextPath() %>/css/Allcss.jsp">
</head>
<style>
    body {
        background-color: #111317;
        color: white;
        font-family: sans-serif;
        max-width: 500px;
        margin: 0 auto; /* 가운데 정렬 */
        padding: 20px;
    }
    .banner {
        background-color: #1c221d;
        padding: 20px;
        border-radius: 10px;
        margin-bottom: 25px;
    }
    .lime { color: #d4f82e; }
    
    table {
        width: 100%;
        border-collapse: collapse; /* 테두리 한 줄로 합치기 */
        background-color: #1a1d24;
        margin-bottom: 30px;
    }
    th, td {
        padding: 12px;
        border-bottom: 1px solid #2c313c;
        text-align: center;
    }
    .team-name {
        text-align: left;
    }
    a {
        color: white;
        text-decoration: none; /* 링크 밑줄 제거 */
        font-weight: bold;
    }
    a:hover {
        color: #d4f82e;
    }
</style>
<body>
<%@include file="../duoheader.jsp" %>
    <h2>1팀 / KR</h2>
    <div class="banner">
        <p class="lime">KOREA ESPORTS Ranking</p>
        <h1>POWER RANKINGS</h1>
        <hr>
    </div>

    <!-- 01 / 리그오브레전드 -->
    <h3>01 / LCK - 리그 오브 레전드</h3>
    <table>
        <tr>
            <th>순위</th>
            <th class="team-name">팀</th>
            <th>점수</th>
            <th>변동</th>
        </tr>
        <tr>
            <td>01</td>
            <td class="team-name">
                <img src="../img/images/Geng.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=2">Gen.G(젠지)</a>
            </td>
            <td>96<!-- 점수띠 --></td>
            <td class="lime">+1</td>
        </tr>
        <tr>
            <td>02</td>
            <td class="team-name">
                <img src="../img/images/T1.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=1">T1 (티원)</a>
            </td>
            <td>93</td>
            <td style="color: red;">-1</td>
        </tr>
        <tr>
            <td>03</td>
            <td class="team-name">
                <img src="../img/images/Hanwa.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=3">Hanwha Life Esports (한화생명)</a>
            </td>
            <td>89</td>
            <td>-</td>
        </tr>
        <tr>
            <td>04</td>
            <td class="team-name">
                <img src="../img/images/DplusKia.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=6">Dplus Kia (디플러스기아)</a>
            </td>
            <td>89</td>
            <td>-</td>
        </tr>
        <tr>
            <td>05</td>
            <td class="team-name">
               <img src="../img/images/Kt.png" width="28" height="26" style="vertical-align: middle;">&nbsp; <a href="../team/team_detail.jsp?team_idx=9">kt Rolster (케이티롤스터)</a>
            </td>
            <td>89</td>
            <td>-</td>
        </tr>
        <tr>
            <td>06</td>
            <td class="team-name">
                <img src="../img/images/Brion.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=7">Hanjin Brion (한진브리온)</a>
            </td>
            <td>89</td>
            <td>-</td>
        </tr>
        <tr>
            <td>07</td>
            <td class="team-name">
                <img src="../img/images/NongShim.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../teamDetail.jsp?team_idx=10">Nongshim redforce (농심레드포스)</a>
            </td>
            <td>96<!-- 점수띠 --></td>
            <td class="lime">+1</td>
        </tr>
        <tr>
            <td>08</td>
            <td class="team-name">
                <img src="../img/images/Bnk.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=4">BNK FEARX  (BNK피어엑스)</a>
            </td>
            <td>96<!-- 점수띠 --></td>
            <td class="lime">+1</td>
        </tr>
        <tr>
            <td>09</td>
            <td class="team-name">
                <img src="../img/images/Kiwoom.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=9">KIWOOM DRX (키움디알엑스)</a>
            </td>
            <td>96<!-- 점수띠 --></td>
            <td class="lime">+1</td>
        </tr>
        <tr>
            <td>10</td>
            <td class="team-name">
                <img src="../img/images/DnSoop.png" width="28" height="26" style="vertical-align: middle;">&nbsp;<a href="../team/team_detail.jsp?team_idx=5">DN Soopers (디엔수퍼스)</a>
            </td>
            <td>96<!-- 점수띠 --></td>
            <td class="lime">+1</td>
        </tr>
    </table>

    <!-- 02 / 발로란트 -->
    <h3>02 / 발로란트</h3>
    <table>
        <tr>
            <th>순위</th>
            <th class="team-name">팀</th>
            <th>점수</th>
            <th>변동</th>
        </tr>
        <tr>
            <td>01</td>
            <td class="team-name">
                <a href="teamDetail.jsp?id=t1-val">T1 (티원)</a>
            </td>
            <td>95</td>
            <td class="lime">+1</td>
        </tr>
        <tr>
            <td>02</td>
            <td class="team-name">
                <a href="teamDetail.jsp?id=drx-val">DRX (디알엑스)</a>
            </td>
            <td>91</td>
            <td style="color: red;">-1</td>
        </tr>
        <tr>
            <td>03</td>
            <td class="team-name">
                <a href="teamDetail.jsp?id=geng-val">Gen.G (젠지)</a>
            </td>
            <td>88</td>
            <td>-</td>
        </tr>
    </table>
</body>
</html>