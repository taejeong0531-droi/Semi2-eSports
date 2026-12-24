<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 관리자 페이지</title>
<link rel="stylesheet" type="text/css" href="../css/admin.css">

</head>
<body>
<%@include file="adminheader.jsp" %>


    <div class="box">
        <h2>회원 목록 (임시 데이터)</h2>
        <table>
            <tr>
                <th>아이디</th>
                <th>이름</th>
                <th>닉네임</th>
                <th>권한</th>
            </tr>
            <tr>
                <td>admin</td>
                <td>관리자</td>
                <td>운영자</td>
                <td>ADMIN</td>
            </tr>
            <tr>
                <td>user1</td>
                <td>홍길동</td>
                <td>유저1</td>
                <td>USER</td>
            </tr>
        </table>
    </div>

</body>
</html>