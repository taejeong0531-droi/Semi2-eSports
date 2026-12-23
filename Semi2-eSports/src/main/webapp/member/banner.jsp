<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!-- 4. 오른쪽 배너 (3초마다 자동 변경) -->
<div class="ui-box banner-area">
    <img id="slideImg" src="<%= request.getContextPath() %>/img/banner1.jpg" alt="일정 배너">
    <div class="banner-label" id="slideText">2026 스프링 결승전 안내</div>
</div>

<script>
    var ctx = '<%= request.getContextPath() %>';
    var banners = [
        { img: ctx + '/img/banner1.jpg', text: '2026 스프링 결승전 안내' },
        { img: ctx + '/img/banner2.jpg', text: '4강 1경기 (T1 vs GEN)' },
        { img: ctx + '/img/banner3.jpg', text: '4강 2경기 (HLE vs DK)' },
        { img: ctx + '/img/banner4.jpg', text: 'T1 월드 챔피언십 우승 기념' }
    ];
    var idx = 0;

    setInterval(function() {
        idx = (idx + 1) % banners.length;
        document.getElementById('slideImg').src = banners[idx].img;
        document.getElementById('slideText').innerText = banners[idx].text;
    }, 3000);
</script>