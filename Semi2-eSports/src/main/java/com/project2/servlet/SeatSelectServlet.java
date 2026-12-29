package com.project2.servlet;

import java.io.IOException;
import java.util.HashSet;
import java.util.Set;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.project2.seat.seatDAO;

@WebServlet("/seat/seatSelect")
public class SeatSelectServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int matchId = 1;
        String matchIdParam = request.getParameter("matchId");
        try {
            if (matchIdParam != null && !matchIdParam.trim().isEmpty()) {
                matchId = Integer.parseInt(matchIdParam.trim());
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "�߸��� ��� ��ȣ�Դϴ�.");
            return;
        }

        seatDAO dao = new seatDAO();
        Set<String> blockedSeats = new HashSet<>();
        Set<String> reservedSeats = new HashSet<>();

        try {
        	blockedSeats = dao.getBlockedSeatCodes(matchId);
            reservedSeats = dao.getReservedSeatCodes(matchId);
            System.out.println("[SeatSelect] matchId=" + matchId
                    + ", blocked=" + blockedSeats.size()
                    + ", reserved=" + reservedSeats.size());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "�¼� ������ �ҷ����� �� ������ �߻��߽��ϴ�.");
        }

        request.setAttribute("matchId", matchId);
        request.setAttribute("blockedSeats", blockedSeats);
        request.setAttribute("reservedSeats", reservedSeats);

        RequestDispatcher rd = request.getRequestDispatcher("/seat/seatSelect.jsp");
        rd.forward(request, response);
    }
}