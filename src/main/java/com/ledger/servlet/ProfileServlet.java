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

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User currentUser = (User) session.getAttribute("loggedInUser");
        String newName = request.getParameter("name");
        String upiId = request.getParameter("upiId");

        if (newName == null || newName.trim().isEmpty()) {
            request.setAttribute("error", "Display name cannot be empty.");
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            return;
        }

        newName = newName.trim();
        String cleanUpi = (upiId == null || upiId.trim().isEmpty()) ? null : upiId.trim();

        if (userDAO.updateProfile(currentUser.getId(), newName, cleanUpi)) {
            currentUser.setName(newName);
            currentUser.setUpiId(cleanUpi);
            session.setAttribute("loggedInUser", currentUser);
            request.setAttribute("success", "Profile updated successfully.");
        } else {
            request.setAttribute("error", "Failed to update profile. Please try again.");
        }

        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }
}