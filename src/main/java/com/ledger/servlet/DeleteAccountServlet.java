package com.ledger.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.UserDAO;
import com.ledger.entity.User;

@WebServlet("/delete-account")
public class DeleteAccountServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User currentUser = (User) session.getAttribute("loggedInUser");

        if (userDAO.deleteUserAccount(currentUser.getId())) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/?deleted=true");
        } else {
            request.setAttribute("error",
                "Could not delete account. Please settle or delete any groups/expenses linked to your account first.");
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
        }
    }
}