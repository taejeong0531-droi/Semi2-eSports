package com.project2.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.project2.db.Project2DB;
import com.project2.match.MatchDTO;
import com.project2.seat.seatDAO;

@WebServlet("/seatManage")
public class SeatManageServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String gameParam = request.getParameter("game");
        Integer gameIdx = null;
        if ("1".equals(gameParam) || "2".equals(gameParam)) {
            gameIdx = Integer.parseInt(gameParam);
        }

        seatDAO dao = new seatDAO();
        List<MatchDTO> matchList = new ArrayList<>();

        if (gameIdx != null) {
            try {
                matchList = dao.getMatchesByGame(gameIdx);
            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("errorMsg", "경기 일정을 불러오는 중 오류가 발생했습니다.");
            }
        }

        int matchId = 1;
        String matchIdParam = request.getParameter("matchId");
        if (matchIdParam != null && !matchIdParam.trim().isEmpty()) {
            try {
                matchId = Integer.parseInt(matchIdParam.trim());
            } catch (NumberFormatException ignored) {
                matchId = 1;
            }
        } else if (!matchList.isEmpty()) {
            matchId = matchList.get(0).getMatchIdx();
        }

        Set<String> blockedSeats = new HashSet<>();
        Set<String> reservedSeats = new HashSet<>();
        Map<String, String> reserverMap = new HashMap<>();

        try {
            blockedSeats = dao.getBlockedSeatCodes(matchId);
            reservedSeats = dao.getReservedSeatCodes(matchId);
            reserverMap = dao.getReserverMap(matchId);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "좌석 정보를 불러오는 중 오류가 발생했습니다.");
        }

        request.setAttribute("game", gameParam);
        request.setAttribute("matchList", matchList);
        request.setAttribute("matchId", matchId);
        request.setAttribute("blockedSeats", blockedSeats);
        request.setAttribute("reservedSeats", reservedSeats);
        request.setAttribute("reserverMap", reserverMap);

        RequestDispatcher rd = request.getRequestDispatcher("/admin/seat/seatManage.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        String matchIdParam = request.getParameter("matchId");
        String seatCode = request.getParameter("seatCode");
        String gameParam = request.getParameter("game");
        String safeGame = (gameParam != null && !"null".equalsIgnoreCase(gameParam.trim()))
                ? gameParam.trim()
                : "";

        int matchId = 1;
        try {
            if (matchIdParam != null && !matchIdParam.trim().isEmpty()) {
                matchId = Integer.parseInt(matchIdParam.trim());
            }
        } catch (NumberFormatException ignored) {
            matchId = 1;
        }

        if ("apply".equals(action)) {
            String changesJson = request.getParameter("changesJson");
            if (changesJson != null && !changesJson.trim().isEmpty()) {
                String insertSql =
                        "INSERT INTO match_seat_block (match_idx, seat_idx) " +
                        "SELECT ?, s.seat_idx FROM seat s WHERE s.seat_code = ? " +
                        "AND NOT EXISTS (SELECT 1 FROM match_seat_block b WHERE b.match_idx = ? AND b.seat_idx = s.seat_idx)";
                String deleteSql =
                        "DELETE FROM match_seat_block " +
                        "WHERE match_idx = ? " +
                        "AND seat_idx = (SELECT seat_idx FROM seat WHERE seat_code = ?)";

                Matcher m = Pattern
                        .compile("\"seatCode\"\\s*:\\s*\"([^\"]+)\"[^}]*\"toUsable\"\\s*:\\s*\"([YN])\"")
                        .matcher(changesJson);

                Connection conn = null;
                Boolean prevAutoCommit = null;
                try {
                    conn = Project2DB.getConn();
                    prevAutoCommit = conn.getAutoCommit();
                    conn.setAutoCommit(false);

                    int insertCount = 0;
                    int deleteCount = 0;
                    try (PreparedStatement insertPs = conn.prepareStatement(insertSql);
                         PreparedStatement deletePs = conn.prepareStatement(deleteSql)) {

                        while (m.find()) {
                            String code = m.group(1).trim();
                            String toUsable = m.group(2);
                            if ("N".equals(toUsable)) {
                                insertPs.setInt(1, matchId);
                                insertPs.setString(2, code);
                                insertPs.setInt(3, matchId);
                                insertPs.addBatch();
                                insertCount++;
                            } else {
                                deletePs.setInt(1, matchId);
                                deletePs.setString(2, code);
                                deletePs.addBatch();
                                deleteCount++;
                            }
                        }
                        if (insertCount > 0) insertPs.executeBatch();
                        if (deleteCount > 0) deletePs.executeBatch();
                    }
                    conn.commit();
                } catch (Exception e) {
                    if (conn != null) {
                        try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
                    }
                    e.printStackTrace();
                } finally {
                    if (conn != null) {
                        try {
                            if (prevAutoCommit != null) conn.setAutoCommit(prevAutoCommit);
                            conn.close();
                        } catch (SQLException e) { e.printStackTrace(); }
                    }
                }
            }

            response.sendRedirect(request.getContextPath() + "/seatManage?game=" + safeGame + "&matchId=" + matchId);
            return;
        }

        if ("cancel".equals(action) && seatCode != null && !seatCode.trim().isEmpty()) {
            String deleteSql =
                    "DELETE FROM reservation " +
                    "WHERE match_idx = ? " +
                    "AND seat_idx = (SELECT seat_idx FROM seat WHERE seat_code = ?)";

            try (Connection conn = Project2DB.getConn();
                 PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {

                pstmt.setInt(1, matchId);
                pstmt.setString(2, seatCode.trim());
                pstmt.executeUpdate();

            } catch (Exception e) {
                e.printStackTrace();
            }

            response.sendRedirect(request.getContextPath() + "/seatManage?game=" + safeGame + "&matchId=" + matchId);
            return;
        }

        if ("cancelBatch".equals(action)) {
            String seatCodesParam = request.getParameter("seatCodes");
            if (seatCodesParam != null && !seatCodesParam.trim().isEmpty()) {
                String deleteSql =
                        "DELETE FROM reservation " +
                        "WHERE match_idx = ? " +
                        "AND seat_idx = (SELECT seat_idx FROM seat WHERE seat_code = ?)";

                Connection conn = null;
                Boolean prevAutoCommit = null;
                try {
                    conn = Project2DB.getConn();
                    prevAutoCommit = conn.getAutoCommit();
                    conn.setAutoCommit(false);

                    int deletedTotal = 0;
                    try (PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {
                        for (String raw : seatCodesParam.split(",")) {
                            String code = raw.trim();
                            if (code.isEmpty()) continue;
                            pstmt.setInt(1, matchId);
                            pstmt.setString(2, code);
                            deletedTotal += pstmt.executeUpdate();
                        }
                    }
                    conn.commit();

                    response.sendRedirect(
                            request.getContextPath() + "/seatManage?game=" + safeGame + "&matchId=" + matchId
                    );
                    return;
                } catch (Exception e) {
                    if (conn != null) {
                        try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
                    }
                    e.printStackTrace();
                    String err = java.net.URLEncoder.encode("일괄 취소 중 오류가 발생했습니다.", "UTF-8");
                    response.sendRedirect(
                            request.getContextPath() + "/seatManage?game=" + safeGame + "&matchId=" + matchId + "&err=" + err
                    );
                    return;
                } finally {
                    if (conn != null) {
                        try {
                            if (prevAutoCommit != null) conn.setAutoCommit(prevAutoCommit);
                            conn.close();
                        } catch (SQLException e) { e.printStackTrace(); }
                    }
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/seatManage?game=" + safeGame + "&matchId=" + matchId);
    }
}