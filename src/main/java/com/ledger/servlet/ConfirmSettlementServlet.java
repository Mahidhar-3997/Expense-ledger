package com.ledger.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.SettlementDAO;
import com.ledger.entity.User;

@WebServlet("/confirm-settlement")
public class ConfirmSettlementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final SettlementDAO settlementDAO = new SettlementDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User currentUser = (User) session.getAttribute("loggedInUser");
        Long groupId = Long.parseLong(request.getParameter("groupId"));
        Long settlementId = Long.parseLong(request.getParameter("settlementId"));

        settlementDAO.confirmSettlement(settlementId, currentUser.getId());
        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&msg=confirmed");
    }
}