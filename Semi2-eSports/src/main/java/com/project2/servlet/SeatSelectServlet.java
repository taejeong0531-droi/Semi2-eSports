package com.project2.servlet;

import java.io.IOException;
import java.sql.*;
import java.util.*;


import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/seatSelect")
public class SeatSelectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String matchIdParam = request.getParameter("matchId");
        int matchId = 1; // 기본값 또는 필수 파라미터 검증
        try {
            if (matchIdParam != null && !matchIdParam.trim().isEmpty()) {
                matchId = Integer.parseInt(matchIdParam.trim());
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 경기 번호입니다.");
            return;
        }

        Set<String> reservedSeats = new HashSet<>();
        Set<String> blockedSeats = new HashSet<>();

        // 1) 운영/구조상 예매 불가 좌석 (is_usable = 'N')
        String blockedSql = "SELECT seat_code FROM seats WHERE is_usable = 'N'";

        // 2) 해당 경기에서 이미 예매된 좌석 (status = 'RESERVED')
        String reservedSql =
                "SELECT s.seat_code " +
                "FROM reservations r " +
                "JOIN seats s ON r.seat_id = s.seat_id " +
                "WHERE r.match_id = ? AND r.status = 'RESERVED'";

        try (Connection conn = getConnection()) {
            try (PreparedStatement pstmt = conn.prepareStatement(blockedSql);
                 ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    blockedSeats.add(rs.getString("seat_code"));
                }
            }

            try (PreparedStatement pstmt = conn.prepareStatement(reservedSql)) {
                pstmt.setInt(1, matchId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        reservedSeats.add(rs.getString("seat_code"));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "좌석 정보를 불러오는 중 오류가 발생했습니다.");
        }

        request.setAttribute("matchId", matchId);
        request.setAttribute("reservedSeats", reservedSeats);
        request.setAttribute("blockedSeats", blockedSeats);

        RequestDispatcher rd = request.getRequestDispatcher("/seatSelect.jsp");
        rd.forward(request, response);
    }

    // 실제 프로젝트의 DB 커넥션 유틸로 교체하세요.
    private Connection getConnection() throws SQLException {
        throw new SQLException("DB 연결 메서드를 프로젝트 설정에 맞게 구현하세요.");
    }
}