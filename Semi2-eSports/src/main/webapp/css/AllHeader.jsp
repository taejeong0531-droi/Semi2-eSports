/* ===== 공통 ===== */
<%@ page language="java" contentType="text/css; charset=UTF-8" pageEncoding="UTF-8"%>
:root {
  --primary: #4f46e5;
  --primary-dark: #4338ca;
  --primary-soft: #eef2ff;
  --text: #1f2937;
  --muted: #6b7280;
  --line: #e5e7eb;
  --bg: #f9fafb;
  --radius: 10px;
}

*, *::before, *::after { box-sizing: border-box; }

body {
  margin: 0;
  background: var(--bg);
  color: var(--text);
  font-family: Pretendard, "Noto Sans KR", "Apple SD Gothic Neo", "Malgun Gothic", sans-serif;
  font-size: 15px;
  line-height: 1.6;
}

/* ===== 헤더 ===== */
.site-header {
  position: sticky;
  top: 0;
  z-index: 100;
  background: #fff;
  border-bottom: 1px solid var(--line);
  box-shadow: 0 2px 12px rgba(17, 24, 39, .04);
}

.site-header a { text-decoration: none; }

.header-inner {
  display: flex;
  align-items: center;
  gap: 32px;
  max-width: 1200px;
  height: 64px;
  margin: 0 auto;
  padding: 0 24px;
}

.logo {
  display: flex;
  align-items: center;
  gap: 8px;
  color: var(--text);
  font-size: 19px;
  font-weight: 800;
}

.logo-mark {
  width: 28px;
  height: 28px;
  border-radius: 8px;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
}

.gnb { display: flex; flex: 1; gap: 4px; }

.gnb a {
  padding: 8px 14px;
  border-radius: 8px;
  color: var(--muted);
  font-weight: 600;
  transition: background .15s, color .15s;
}

.gnb a:hover { background: var(--bg); color: var(--text); }
.gnb a.active { background: var(--primary-soft); color: var(--primary); }

.util { display: flex; gap: 8px; }

.menu-toggle {
  display: none;
  margin-left: auto;
  border: 0;
  background: none;
  color: var(--text);
  font-size: 24px;
  cursor: pointer;
}

/* ===== 버튼 ===== */
.btn {
  display: inline-block;
  padding: 7px 16px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: #fff;
  color: var(--text);
  font: inherit;
  font-size: 14px;
  font-weight: 600;
  cursor: pointer;
}

.btn:hover { background: var(--bg); }
.btn-primary { border-color: var(--primary); background: var(--primary); color: #fff; }
.btn-primary:hover { border-color: var(--primary-dark); background: var(--primary-dark); }

/* ===== 본문 요소 ===== */
.container { max-width: 1200px; margin: 32px auto; padding: 0 24px; }

.card {
  padding: 24px;
  border: 1px solid var(--line);
  border-radius: var(--radius);
  background: #fff;
}

table {
  width: 100%;
  border-collapse: collapse;
  background: #fff;
}

th, td { padding: 12px; border-bottom: 1px solid var(--line); text-align: left; }
th { background: var(--primary-soft); font-size: 14px; }

input[type="text"], input[type="password"], input[type="email"], select, textarea {
  padding: 9px 12px;
  border: 1px solid var(--line);
  border-radius: 8px;
  font: inherit;
}

input:focus, select:focus, textarea:focus {
  outline: 3px solid var(--primary-soft);
  border-color: var(--primary);
}

/* ===== 모바일 ===== */
@media (max-width: 768px) {
  .header-inner { flex-wrap: wrap; gap: 0; height: auto; min-height: 60px; padding: 0 16px; }
  .logo { height: 60px; }
  .menu-toggle { display: block; }
  .gnb, .util { display: none; width: 100%; }
  .site-header.open .gnb { display: flex; flex-direction: column; }
  .site-header.open .util { display: flex; padding: 12px 0 16px; }
  .container { padding: 0 16px; }
}