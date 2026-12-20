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

@WebServlet("/verify-otp")
public class VerifyOtpServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("pendingEmail") == null) {
            response.sendRedirect(request.getContextPath() + "/register");
            return;
        }
        request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("pendingEmail") == null) {
            response.sendRedirect(request.getContextPath() + "/register");
            return;
        }

        String enteredOtp = request.getParameter("otp");
        String storedOtp = (String) session.getAttribute("pendingOtp");
        Long expiryTime = (Long) session.getAttribute("pendingOtpExpiry");

        if (enteredOtp == null || enteredOtp.trim().isEmpty()) {
            request.setAttribute("error", "Please enter the 6-digit verification code.");
            request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
            return;
        }

        if (expiryTime == null || System.currentTimeMillis() > expiryTime) {
            clearPendingSession(session);
            request.setAttribute("error", "Your verification code has expired. Please register again.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        if (!enteredOtp.trim().equals(storedOtp)) {
            request.setAttribute("error", "Invalid verification code. Please check your inbox and try again.");
            request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
            return;
        }

        String name = (String) session.getAttribute("pendingName");
        String email = (String) session.getAttribute("pendingEmail");
        String password = (String) session.getAttribute("pendingPassword");

        // Final duplicate guard before inserting
        if (userDAO.findByEmail(email) != null) {
            clearPendingSession(session);
            response.sendRedirect(request.getContextPath() + "/login?registered=true");
            return;
        }

        User newUser = new User(name, email, password);
        if (userDAO.saveUser(newUser)) {
            clearPendingSession(session);
            response.sendRedirect(request.getContextPath() + "/login?registered=true");
        } else {
            request.setAttribute("error", "Account creation failed. Please try again.");
            request.getRequestDispatcher("/verify-otp.jsp").forward(request, response);
        }
    }

    private void clearPendingSession(HttpSession session) {
        session.removeAttribute("pendingName");
        session.removeAttribute("pendingEmail");
        session.removeAttribute("pendingPassword");
        session.removeAttribute("pendingOtp");
        session.removeAttribute("pendingOtpExpiry");
    }
}