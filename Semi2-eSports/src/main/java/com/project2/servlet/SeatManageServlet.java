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
}