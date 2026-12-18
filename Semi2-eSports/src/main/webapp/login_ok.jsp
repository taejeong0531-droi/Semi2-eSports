<%@ page import="com.project2.db.Project2DB" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    String inputId = request.getParameter("userid");
    String inputPw = request.getParameter("userpwd");

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = Project2DB.getConn();

        String sql = "SELECT USER_ID, USER_NAME, ROLE FROM MEMBER WHERE USER_ID = ? AND USER_PW = ?";
        ps = conn.prepareStatement(sql);
        ps.setString(1, inputId);
        ps.setString(2, inputPw);
        rs = ps.executeQuery();

        if (rs.next()) {
            session.setAttribute("memberId", rs.getString("USER_ID"));
            session.setAttribute("nickname", rs.getString("USER_NAME"));
            session.setAttribute("role", rs.getString("ROLE"));
            response.sendRedirect("index.jsp");
            return;
        } else {
            response.sendRedirect("index.jsp?error=invalid");
            return;
        }
    } catch (Exception e) {
        session.setAttribute("loginErrorMsg", "DB 오류: " + e.getMessage());
        response.sendRedirect("index.jsp?error=db");
        return;
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception e) {}
        if (ps != null) try { ps.close(); } catch (Exception e) {}
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>