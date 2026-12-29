<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>Match.jsp</title>
<link rel="stylesheet" type="text/css" href="../../css/admin.css">
<style>
.match-wrap {
    width: 100%;
    margin: 0 auto;
    box-sizing: border-box;
}
.match-wrap > .header,
.match-wrap > .box,
.match-wrap > section,
.match-wrap > section > article,
.match-wrap > section > article > fieldset,
.match-wrap > .crud-grid {
    width: 100% !important;
    max-width: 100% !important;
    min-width: 0 !important;
    margin-left: 0 !important;
    margin-right: 0 !important;
    box-sizing: border-box;
    margin-top: 10px;
}
.match-wrap .list-table {
    width: 100%;
    table-layout: fixed;
}

	.match-wrap fieldset {
		border: 1px solid #26343d;
		border-radius: 10px;
		padding: 12px 14px;
		background: #0e161d;
		margin: 0;
		width: 100%;
		min-width: 0;
		overflow: hidden;
	}
	.match-wrap legend {
		padding: 0 6px;
		font-weight: 700;
		color: #b6ff2c;
	}
	.table-wrap {
		width: 100%;
		overflow-x: auto;
	}
	.list-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 13px;
	}
	.list-table th,
	.list-table td {
		border: 1px solid #26343d;
		padding: 7px 8px;
		white-space: nowrap;
		text-align: center;
		vertical-align: middle;
	}
	.list-table th {
		background: #142029;
		color: #b6ff2c;
	}
	.list-table td.date-cell {
		white-space: normal;
		line-height: 1.3;
	}
	.pagination-bar {
		display: flex;
		gap: 8px;
		align-items: center;
		justify-content: center;
		margin-top: 12px;
		flex-wrap: wrap;
	}
	.crud-grid {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 14px;
		margin-top: 14px;
		align-items: stretch;
	}
	.crud-grid > section,
	.crud-grid > section > article,
	.crud-grid form,
	.crud-grid fieldset {
		width: 100%;
		min-width: 0;
		height: 100%;
	}
	@media (max-width: 1024px) {
		.crud-grid { grid-template-columns: 1fr; }
	}
	.crud-grid table {
		width: 100%;
		border-collapse: collapse;
	}
	.crud-grid td {
		padding: 4px 2px;
		vertical-align: middle;
		border: none;
		text-align: left;
	}
	input, select, button {
		background: #121c24;
		color: #eef3f0;
		border: 1px solid #354854;
		border-radius: 6px;
		padding: 5px 8px;
		max-width: 100%;
	}
	input[type="submit"], input[type="button"] {
		background: #1b2b1e;
		border-color: #b6ff2c;
		color: #d9ff7a;
		font-weight: 700;
		cursor: pointer;
	}
	a { color: #9ec5ff; }
</style>
</head>
<body>
<div class="match-wrap">
    <%@include file="../adminheader.jsp" %>
    <jsp:include page="MatchList.jsp" />
    <div class="crud-grid">
        <jsp:include page="MatchAdd.jsp" />
        <jsp:include page="MatchUpdate.jsp" />
        <jsp:include page="MatchDel.jsp" />
    </div>
</div>

</body>
</html>
