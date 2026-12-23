package com.project2.servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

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
                request.setAttribute("errorMsg", "경기 목록을 불러오는 중 오류가 발생했습니다.");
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

        try {
            blockedSeats = dao.getBlockedSeatCodes();
            reservedSeats = dao.getReservedSeatCodes(matchId);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "좌석 정보를 불러오는 중 오류가 발생했습니다.");
        }

        request.setAttribute("game", gameParam);
        request.setAttribute("matchList", matchList);
        request.setAttribute("matchId", matchId);
        request.setAttribute("blockedSeats", blockedSeats);
        request.setAttribute("reservedSeats", reservedSeats);

        RequestDispatcher rd = request.getRequestDispatcher("/seat/seatManage.jsp");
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
                String updateSql = "UPDATE seat SET is_usable = ? WHERE seat_code = ?";

                java.util.regex.Matcher m = java.util.regex.Pattern
                        .compile("\"seatCode\"\\s*:\\s*\"([^\"]+)\"[^}]*\"toUsable\"\\s*:\\s*\"([YN])\"")
                        .matcher(changesJson);

                try (java.sql.Connection conn = com.project2.db.Project2DB.getConn();
                     java.sql.PreparedStatement pstmt = conn.prepareStatement(updateSql)) {

                    conn.setAutoCommit(false);
                    int count = 0;
                    while (m.find()) {
                        pstmt.setString(1, m.group(2));
                        pstmt.setString(2, m.group(1));
                        pstmt.addBatch();
                        count++;
                    }
                    if (count > 0) {
                        pstmt.executeBatch();
                    }
                    conn.commit();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
            
			response.sendRedirect(request.getContextPath() + "/seatManage?game=" + gameParam + "&matchId=" + matchId);
            return;
        }
        
        if ("cancel".equals(action) && seatCode != null && !seatCode.trim().isEmpty()) {
            String deleteSql =
                    "DELETE FROM reservation " +
                    "WHERE match_idx = ? " +
                    "AND seat_idx = (SELECT seat_idx FROM seat WHERE seat_code = ?)";

            try (java.sql.Connection conn = com.project2.db.Project2DB.getConn();
                 java.sql.PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {

                pstmt.setInt(1, matchId);
                pstmt.setString(2, seatCode.trim());
                pstmt.executeUpdate();

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        
        if ("cancelBatch".equals(action)) {
            String seatCodesParam = request.getParameter("seatCodes");
            if (seatCodesParam != null && !seatCodesParam.trim().isEmpty()) {
                String deleteSql =
                        "DELETE FROM reservation " +
                        "WHERE match_idx = ? " +
                        "AND seat_idx = (SELECT seat_idx FROM seat WHERE seat_code = ?)";

                java.sql.Connection conn = null;
                Boolean prevAutoCommit = null;
                try {
                    conn = com.project2.db.Project2DB.getConn();
                    prevAutoCommit = conn.getAutoCommit();
                    conn.setAutoCommit(false);

                    int deletedTotal = 0;
                    try (java.sql.PreparedStatement pstmt = conn.prepareStatement(deleteSql)) {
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
                        try { conn.rollback(); } catch (java.sql.SQLException ex) { ex.printStackTrace(); }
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
                        } catch (java.sql.SQLException e) { e.printStackTrace(); }
                    }
                }
            }
        }

        // 취소 끝나면 다시 원래 관리자 화면으로 돌아가기
        response.sendRedirect(request.getContextPath() + "/seatManage?matchId=" + matchId);
    }
}