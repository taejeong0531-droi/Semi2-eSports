<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String joinError = (String) request.getAttribute("joinError");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Semi2 eSports - 회원가입</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/All.css">
<style>
    html, body {
        height: 100%;
        margin: 0;
    }
    body {
        min-height: 100vh;
        display: flex;
        flex-direction: column;
    }
    main.join-main {
        flex: 1 0 auto;
        width: calc(100% - 32px);
        max-width: 1200px;
        margin: 24px auto;
        padding: 36px 40px;
        box-sizing: border-box;
    }
    .join-card {
        width: 100%;
        max-width: 520px;
        margin: 0 auto;
        padding: 28px 32px;
        background-color: #111622;
        border: 1px solid #263044;
        border-radius: 12px;
        box-sizing: border-box;
    }
    .join-card .page-title {
        margin-top: 0;
    }
</style>
</head>
<body>

    <jsp:include page="/duoheader.jsp" />

    <main class="container join-main">
        <div class="join-card">
            <h1 class="page-title">회원가입</h1>

            <% if (joinError != null) { %>
                <div class="error-msg mb-20"><%= joinError %></div>
            <% } %>

            <form class="join-form" action="memberJoin_ok.jsp" method="post" onsubmit="return checkForm();" onreset="resetIdCheck();">
                <div class="form-group">
                    <label for="userId">아이디</label>
                    <div style="display: flex; gap: 8px;">
                        <input type="text" id="userId" name="userId" class="form-control" placeholder="아이디를 입력하세요" oninput="resetIdCheck();" required>
                        <button type="button" class="btn btn-secondary" style="white-space: nowrap;" onclick="checkDuplicateId();">중복확인</button>
                    </div>
                    <div id="idCheckMsg" style="font-size: 13px; margin-top: 6px;"></div>
                </div>

                <div class="form-group">
                    <label for="userPw">비밀번호</label>
                    <input type="password" id="userPw" name="userPw" class="form-control" placeholder="비밀번호를 입력하세요" required>
                </div>

                <div class="form-group">
                    <label for="userPwConfirm">비밀번호 확인</label>
                    <input type="password" id="userPwConfirm" name="userPwConfirm" class="form-control" placeholder="비밀번호를 다시 입력하세요" required>
                </div>

                <div class="form-group">
                    <label for="userName">닉네임 (이름)</label>
                    <input type="text" id="userName" name="userName" class="form-control" placeholder="사용할 닉네임을 입력하세요" required>
                </div>

                <div class="text-right mt-20">
                    <button type="reset" class="btn btn-secondary">취소</button>
                    <button type="submit" class="btn btn-primary">가입하기</button>
                </div>
            </form>
        </div>
    </main>

    <jsp:include page="/duofooter.jsp" />

    <script>
        var isIdChecked = false;

        function resetIdCheck() {
            isIdChecked = false;
            var msg = document.getElementById('idCheckMsg');
            msg.innerText = '';
        }

        function checkDuplicateId() {
            var userId = document.getElementById('userId').value.trim();
            var msg = document.getElementById('idCheckMsg');

            if (userId === '') {
                msg.style.color = '#ff6b6b';
                msg.innerText = '아이디를 먼저 입력하세요.';
                document.getElementById('userId').focus();
                return;
            }

            fetch('<%= request.getContextPath() %>/member/idCheck.jsp?userId=' + encodeURIComponent(userId))
                .then(function(response) {
                    return response.text();
                })
                .then(function(data) {
                    var result = data.trim();
                    if (result === 'OK') {
                        msg.style.color = '#4ade80';
                        msg.innerText = '사용 가능한 아이디입니다.';
                        isIdChecked = true;
                    } else if (result === 'DUP') {
                        msg.style.color = '#ff6b6b';
                        msg.innerText = '이미 사용 중인 아이디입니다.';
                        isIdChecked = false;
                    } else {
                        msg.style.color = '#ff6b6b';
                        msg.innerText = '중복확인 중 오류가 발생했습니다.';
                        isIdChecked = false;
                    }
                })
                .catch(function() {
                    msg.style.color = '#ff6b6b';
                    msg.innerText = '서버와 통신할 수 없습니다.';
                    isIdChecked = false;
                });
        }

        function checkForm() {
            if (!isIdChecked) {
                alert('아이디 중복확인을 해주세요.');
                document.getElementById('userId').focus();
                return false;
            }

            var pw = document.getElementById('userPw').value;
            var pwConfirm = document.getElementById('userPwConfirm').value;
            if (pw !== pwConfirm) {
                alert('비밀번호가 일치하지 않습니다.');
                document.getElementById('userPwConfirm').focus();
                return false;
            }

            return true;
        }
    </script>

</body>
</html>