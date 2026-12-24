package com.project2.servlet;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.LinkedHashSet;
import java.util.Set;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.project2.db.Project2DB;
import com.project2.member.memberDAO;

@WebServlet("/reservationCreate")
public class ReservationCreateServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final int MAX_SEATS = 2;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        Long memberIdx = resolveMemberIdx(request);
        if (memberIdx == null) {
            String matchParam = request.getParameter("matchId");
            String target = request.getContextPath() + "/seat/seatSelect"
                    + (matchParam != null && !matchParam.trim().isEmpty()
                            ? "?matchId=" + matchParam.trim()
                            : "");
            String loginUrl = request.getContextPath() + "/member/login.jsp?redirect="
                    + URLEncoder.encode(target, "UTF-8");
            response.sendRedirect(loginUrl);
            return;
        }

        int matchId;
        try {
            matchId = Integer.parseInt(request.getParameter("matchId"));
        } catch (Exception e) {
            redirectWithError(request, response, 1, "경기 정보가 올바르지 않습니다.");
            return;
        }

        String selectedSeatsParam = request.getParameter("selectedSeats");
        if (selectedSeatsParam == null || selectedSeatsParam.trim().isEmpty()) {
            redirectWithError(request, response, matchId, "예매할 좌석을 선택해 주세요.");
            return;
        }

        Set<String> seatCodes = new LinkedHashSet<>();
        for (String raw : selectedSeatsParam.split(",")) {
            String code = raw.trim();
            if (!code.isEmpty()) {
                seatCodes.add(code);
            }
        }

        if (seatCodes.isEmpty() || seatCodes.size() > MAX_SEATS) {
            redirectWithError(
                    request,
                    response,
                    matchId,
                    "좌석은 1석 이상 " + MAX_SEATS + "석 이하로 선택해 주세요."
            );
            return;
        }

        String selectSeatSql = "SELECT seat_idx, is_usable FROM seat WHERE seat_code = ?";
        String checkReservedSql =
                "SELECT COUNT(*) FROM reservation WHERE match_idx = ? AND seat_idx = ?";
        String insertReservationSql =
                "INSERT INTO reservation (res_idx, match_idx, seat_idx, member_idx, res_at) " +
                "VALUES (seq_reservation.NEXTVAL, ?, ?, ?, SYSDATE)";

        Connection conn = null;
        Boolean prevAutoCommit = null;

        try {
            conn = Project2DB.getConn();
            prevAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);

            for (String seatCode : seatCodes) {
                long seatIdx;
                String isUsable;

                try (PreparedStatement pstmt = conn.prepareStatement(selectSeatSql)) {
                    pstmt.setString(1, seatCode);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            redirectWithError(request, response, matchId, "존재하지 않는 좌석입니다: " + seatCode);
                            return;
                        }
                        seatIdx = rs.getLong("seat_idx");
                        isUsable = rs.getString("is_usable");
                    }
                }

                if (!"Y".equalsIgnoreCase(isUsable)) {
                    conn.rollback();
                    redirectWithError(request, response, matchId, seatCode + " 좌석은 예매할 수 없는 좌석입니다.");
                    return;
                }

                try (PreparedStatement pstmt = conn.prepareStatement(checkReservedSql)) {
                    pstmt.setInt(1, matchId);
                    pstmt.setLong(2, seatIdx);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        rs.next();
                        if (rs.getInt(1) > 0) {
                            conn.rollback();
                            redirectWithError(request, response, matchId, seatCode + " 좌석은 이미 예매된 좌석입니다.");
                            return;
                        }
                    }
                }

                try (PreparedStatement pstmt = conn.prepareStatement(insertReservationSql)) {
                    pstmt.setInt(1, matchId);
                    pstmt.setLong(2, seatIdx);
                    pstmt.setLong(3, memberIdx);
                    pstmt.executeUpdate();
                }
            }

            String gameName = "리그 오브 레전드";
            String matchTitle = "경기 #" + matchId;

            String matchSql =
                    "SELECT ms.GAME_IDX, ms.ROUND_NAME, ms.MATCH_DATE, " +
                    "       t1.TEAM_NAME AS TEAM1_NAME, t2.TEAM_NAME AS TEAM2_NAME " +
                    "FROM MATCH_SCHEDULE ms " +
                    "LEFT JOIN TEAM t1 ON ms.TEAM1_IDX = t1.TEAM_IDX " +
                    "LEFT JOIN TEAM t2 ON ms.TEAM2_IDX = t2.TEAM_IDX " +
                    "WHERE ms.MATCH_IDX = ?";

            try (PreparedStatement pstmt = conn.prepareStatement(matchSql)) {
                pstmt.setInt(1, matchId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int gameIdx = rs.getInt("GAME_IDX");
                        if (gameIdx == 2) {
                            gameName = "발로란트";
                        } else if (gameIdx == 3) {
                            gameName = "FC 온라인";
                        } else {
                            gameName = "리그 오브 레전드";
                        }

                        String roundName = rs.getString("ROUND_NAME");
                        String team1 = rs.getString("TEAM1_NAME");
                        String team2 = rs.getString("TEAM2_NAME");
                        Timestamp matchDate = rs.getTimestamp("MATCH_DATE");
                        String datePart = (matchDate != null)
                                ? new SimpleDateFormat("yyyy-MM-dd HH:mm").format(matchDate)
                                : "";

                        String teamsPart = (team1 != null && team2 != null) ? (team1 + " vs " + team2) : "";
                        StringBuilder sb = new StringBuilder();
                        if (roundName != null && !roundName.trim().isEmpty()) sb.append(roundName.trim());
                        if (!teamsPart.isEmpty()) sb.append(sb.length() > 0 ? " (" + teamsPart + ")" : teamsPart);
                        if (!datePart.isEmpty()) sb.append(" - ").append(datePart);
                        if (sb.length() > 0) matchTitle = sb.toString();
                    }
                }
            } catch (Exception matchEx) {
                matchEx.printStackTrace();
            }

            conn.commit();

            HttpSession session = request.getSession();
            session.setAttribute("lastGameName", gameName);
            session.setAttribute("lastMatchTitle", matchTitle);

            String seatsParam = URLEncoder.encode(String.join(", ", seatCodes), "UTF-8");
            String gameNameParam = URLEncoder.encode(gameName, "UTF-8");
            String matchTitleParam = URLEncoder.encode(matchTitle, "UTF-8");

            response.sendRedirect(
                    request.getContextPath()
                    + "/seat/seatSelect_ok.jsp"
                    + "?gameName=" + gameNameParam
                    + "&matchTitle=" + matchTitleParam
                    + "&seats=" + seatsParam
            );

        } catch (Exception e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            e.printStackTrace();
            redirectWithError(request, response, matchId, "예매 처리 중 오류가 발생했습니다.");
        } finally {
            if (conn != null) {
                try {
                    if (prevAutoCommit != null) {
                        conn.setAutoCommit(prevAutoCommit);
                    }
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private Long resolveMemberIdx(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }

        Object idxObj = session.getAttribute("memberIdx");
        if (idxObj instanceof Number) {
            return ((Number) idxObj).longValue();
        }
        if (idxObj != null) {
            try {
                return Long.parseLong(idxObj.toString().trim());
            } catch (NumberFormatException ignored) {
            }
        }

        Object idObj = session.getAttribute("memberId");
        if (idObj != null && !idObj.toString().trim().isEmpty()) {
            try {
                memberDAO memberDao = new memberDAO();
                Integer foundIdx = memberDao.getMemberIdxByUserId(idObj.toString().trim());
                if (foundIdx != null) {
                    session.setAttribute("memberIdx", foundIdx);
                    return foundIdx.longValue();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        return null;
    }

    private void redirectWithError(
            HttpServletRequest request,
            HttpServletResponse response,
            int matchId,
            String message
    ) throws IOException {
        String encoded = URLEncoder.encode(message, "UTF-8");
        response.sendRedirect(
                request.getContextPath() + "/seat/seatSelect?matchId=" + matchId + "&error=" + encoded
        );
    }
}