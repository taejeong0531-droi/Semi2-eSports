<%@ page language="java" contentType="text/css; charset=UTF-8" pageEncoding="UTF-8"%>

/* 1. 기본 초기화 & 공통 배경 */
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}


body {
    font-family: '맑은 고딕', 'Malgun Gothic', sans-serif;
    background-color: #0b0e14;
    color: #f0e6d2;
    line-height: 1.5;
}

a {
    text-decoration: none;
    color: #f0e6d2;
    transition: color 0.2s;
}

a:hover {
    color: #c8aa6e;
}

/* 2. 공통 컨테이너 (서브 페이지 중앙 정렬) */
.container {
    width: 1200px;
    margin: 30px auto;
    padding: 30px;
    background-color: #111622;
    border: 1px solid #333c4d;
    border-radius: 8px;
    min-height: 600px;
}

.page-title {
    font-size: 24px;
    font-weight: bold;
    color: #c8aa6e;
    padding-bottom: 12px;
    margin-bottom: 24px;
    border-bottom: 2px solid #c8aa6e;
}

.sub-title {
    font-size: 18px;
    font-weight: bold;
    color: #e2e8f0;
    margin: 20px 0 12px;
}

/* 3. 공통 상단 헤더 (서브 페이지용) */
.common-header {
    width: 100%;
    height: 64px;
    background-color: rgba(11, 14, 20, 0.95);
    border-bottom: 2px solid #c8aa6e;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 40px;
}

.common-header .logo {
    font-size: 20px;
    font-weight: bold;
    color: #c8aa6e;
}

.common-header .nav {
    display: flex;
    gap: 24px;
    font-size: 15px;
    font-weight: bold;
}

/* 4. 공통 버튼 */
.btn {
    display: inline-block;
    padding: 8px 18px;
    border-radius: 4px;
    font-size: 14px;
    font-weight: bold;
    cursor: pointer;
    border: 1px solid transparent;
    text-align: center;
    transition: background-color 0.2s, opacity 0.2s;
}

.btn-primary {
    background-color: #c8aa6e;
    color: #111;
}

.btn-primary:hover {
    background-color: #e0c385;
    color: #111;
}

.btn-blue {
    background-color: #1e88e5;
    color: #fff;
    border-color: #c8aa6e;
}

.btn-blue:hover {
    background-color: #1565c0;
    color: #fff;
}

.btn-danger {
    background-color: #e2012d;
    color: #fff;
}

.btn-danger:hover {
    background-color: #b80024;
    color: #fff;
}

.btn-secondary {
    background-color: #2a3242;
    color: #f0e6d2;
    border-color: #555;
}

.btn-secondary:hover {
    background-color: #3a455a;
    color: #fff;
}

.btn-sm {
    padding: 4px 10px;
    font-size: 12px;
}

/* 5. 공통 폼 요소 (회원가입, 글쓰기, 마이페이지, 로그인) */
.form-group {
    margin-bottom: 16px;
}

.form-group label {
    display: block;
    font-size: 14px;
    font-weight: bold;
    margin-bottom: 6px;
    color: #cbd5e1;
}

.form-control {
    width: 100%;
    padding: 10px 12px;
    background-color: #161a24;
    border: 1px solid #444d5e;
    border-radius: 4px;
    color: #fff;
    font-size: 14px;
}

.form-control:focus {
    outline: none;
    border-color: #c8aa6e;
}

textarea.form-control {
    resize: vertical;
    min-height: 150px;
}

/* 6. 공통 테이블 (경기일정, 순위표, 게시판, 관리자 목록) */
.table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 12px;
    font-size: 14px;
}

.table th,
.table td {
    padding: 12px 14px;
    border-bottom: 1px solid #2b3344;
    text-align: center;
}

.table thead th {
    background-color: #1a2233;
    color: #c8aa6e;
    border-top: 2px solid #c8aa6e;
    border-bottom: 1px solid #c8aa6e;
    font-weight: bold;
}

.table tbody tr:hover {
    background-color: rgba(200, 170, 110, 0.08);
}

.table td.text-left {
    text-align: left;
}

/* 7. 카드 박스 & 뱃지 */
.card {
    background-color: #161d2b;
    border: 1px solid #333c4d;
    border-radius: 6px;
    padding: 20px;
    margin-bottom: 16px;
}

.badge {
    display: inline-block;
    padding: 2px 8px;
    border-radius: 4px;
    font-size: 11px;
    font-weight: bold;
}

.badge-admin {
    background-color: #e2012d;
    color: #fff;
}

.badge-gold {
    background-color: #c8aa6e;
    color: #111;
}

.badge-blue {
    background-color: #1e88e5;
    color: #fff;
}

/* 8. 페이징 */
.pagination {
    display: flex;
    justify-content: center;
    gap: 8px;
    margin-top: 24px;
}

.pagination a {
    display: inline-block;
    padding: 6px 12px;
    background-color: #1a2233;
    border: 1px solid #444d5e;
    border-radius: 4px;
    font-size: 13px;
}

.pagination a:hover,
.pagination a.active {
    background-color: #c8aa6e;
    color: #111;
    border-color: #c8aa6e;
    font-weight: bold;
}

/* 9. 메시지 & 정렬 유틸 */
.error-msg {
    color: #ff6b6b;
    font-size: 13px;
    margin-top: 6px;
}

.success-msg {
    color: #4ade80;
    font-size: 13px;
    margin-top: 6px;
}

.text-center { text-align: center; }
.text-right  { text-align: right; }
.mt-10 { margin-top: 10px; }
.mt-20 { margin-top: 20px; }
.mb-10 { margin-bottom: 10px; }
.mb-20 { margin-bottom: 20px; }

/* 10. 공통 푸터 */
.common-footer {
    width: 100%;
    padding: 20px;
    text-align: center;
    font-size: 12px;
    color: #8892a4;
    border-top: 1px solid #222938;
    margin-top: 40px;
}