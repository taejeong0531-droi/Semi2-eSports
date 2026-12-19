package com.project2.servlet;

import java.io.IOException;
import java.sql.*;
import java.util.LinkedHashSet;
import java.util.Set;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/reservationCreate")
public class ReservationCreateServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final int MAX_SEATS_PER_BOOKING = 4; // 필요에 따라 조정

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // 1. 로그인 여부 확인
        HttpSession session = request.getSession(false);
        Object loginUserIdObj = (session != null) ? session.getAttribute("userId") : null;
        if (loginUserIdObj == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?redirect=seatSelect");
            return;
        }
        long userId = Long.parseLong(String.valueOf(loginUserIdObj));

        // 2. 파라미터 수신 및 검증
        String matchIdParam = request.getParameter("matchId");
        String selectedSeatsParam = request.getParameter("selectedSeats");

        int matchId;
        try {
            matchId = Integer.parseInt(matchIdParam);
        } catch (Exception e) {
            redirectWithError(request, response, 1, "경기 정보가 올바르지 않습니다.");
            return;
        }

        if (selectedSeatsParam == null || selectedSeatsParam.trim().isEmpty()) {
            redirectWithError(request, response, matchId, "예매할 좌석을 선택해 주세요.");
            return;
        }

        // 중복 코드 제거를 위해 Set 사용
        Set<String> seatCodes = new LinkedHashSet<>();
        for (String raw : selectedSeatsParam.split(",")) {
            String code = raw.trim();
            if (!code.isEmpty()) {
                seatCodes.add(code);
            }
        }

        if (seatCodes.isEmpty()) {
            redirectWithError(request, response, matchId, "예매할 좌석을 선택해 주세요.");
            return;
        }

        if (seatCodes.size() > MAX_SEATS_PER_BOOKING) {
            redirectWithError(request, response, matchId,
                    "한 번에 최대 " + MAX_SEATS_PER_BOOKING + "석까지만 예매할 수 있습니다.");
            return;
        }

        // 3. 트랜잭션 기반 중복 체크 및 예매 INSERT
        String findSeatSql =
                "SELECT seat_id, is_usable FROM seats WHERE seat_code = ?";
        String checkReservedSql =
                "SELECT COUNT(*) FROM reservations WHERE match_id = ? AND seat_id = ? AND status = 'RESERVED'";
        String insertResSql =
                "INSERT INTO reservations (match_id, seat_id, user_id, status, reserved_at) " +
                "VALUES (?, ?, ?, 'RESERVED', CURRENT_TIMESTAMP)";

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            for (String seatCode : seatCodes) {
                long seatId;
                String isUsable;

                try (PreparedStatement pstmt = conn.prepareStatement(findSeatSql)) {
                    pstmt.setString(1, seatCode);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            redirectWithError(request, response, matchId,
                                    "존재하지 않는 좌석(" + seatCode + ")이 포함되어 있습니다.");
                            return;
                        }
                        seatId = rs.getLong("seat_id");
                        isUsable = rs.getString("is_usable");
                    }
                }

                if (!"Y".equalsIgnoreCase(isUsable)) {
                    conn.rollback();
                    redirectWithError(request, response, matchId,
                            seatCode + " 좌석은 예매할 수 없는 좌석입니다.");
                    return;
                }

                try (PreparedStatement pstmt = conn.prepareStatement(checkReservedSql)) {
                    pstmt.setInt(1, matchId);
                    pstmt.setLong(2, seatId);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        rs.next();
                        if (rs.getInt(1) > 0) {
                            conn.rollback();
                            redirectWithError(request, response, matchId,
                                    seatCode + " 좌석은 이미 다른 사용자가 예매했습니다.");
                            return;
                        }
                    }
                }

                try (PreparedStatement pstmt = conn.prepareStatement(insertResSql)) {
                    pstmt.setInt(1, matchId);
                    pstmt.setLong(2, seatId);
                    pstmt.setLong(3, userId);
                    pstmt.executeUpdate();
                }
            }

            conn.commit();

            // 예매 성공 후 내 예매 내역 또는 완료 페이지로 이동 (PRG 패턴)
            response.sendRedirect(request.getContextPath() + "/myReservations?booked=success");

        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            redirectWithError(request, response, matchId,
                    "예매 처리 중 오류가 발생했습니다. 다시 시도해 주세요.");
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private void redirectWithError(HttpServletRequest request, HttpServletResponse response,
                                   int matchId, String msg) throws IOException {
        String encodedMsg = java.net.URLEncoder.encode(msg, "UTF-8");
        response.sendRedirect(request.getContextPath() + "/seatSelect?matchId=" + matchId + "&error=" + encodedMsg);
    }

    // 실제 프로젝트의 DB 커넥션 유틸로 교체하세요.
    private Connection getConnection() throws SQLException {
        throw new SQLException("DB 연결 메서드를 프로젝트 설정에 맞게 구현하세요.");
    }
}