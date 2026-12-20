package com.ledger.servlet;

import java.io.IOException;
import java.security.SecureRandom;
import jakarta.mail.MessagingException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.UserDAO;
import com.ledger.util.EmailUtil;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // 1. Null / Empty check
        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.isEmpty()) {
            request.setAttribute("error", "All fields are required.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        name = name.trim();
        email = email.trim().toLowerCase();

        // 2. Password Strength Regex: min 8 chars, 1 upper, 1 lower, 1 digit, 1 special char
        String passwordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$";
        if (!password.matches(passwordRegex)) {
            request.setAttribute("error",
                "Password must be at least 8 characters and include uppercase, lowercase, a number, and a special character (@$!%*?&).");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        // 3. Duplicate Email check
        if (userDAO.findByEmail(email) != null) {
            request.setAttribute("error", "Email is already registered. Please log in.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        // 4. Generate 6-digit OTP and store pending registration in session (5-minute expiry)
        String otp = String.format("%06d", SECURE_RANDOM.nextInt(1_000_000));
        long expiryTime = System.currentTimeMillis() + (5 * 60 * 1000L);

        try {
            EmailUtil.sendOtpEmail(email, name, otp);
        } catch (MessagingException e) {
            e.printStackTrace();
            request.setAttribute("error",
                "Could not send verification email. Please double-check your email address and try again.");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("pendingName", name);
        session.setAttribute("pendingEmail", email);
        session.setAttribute("pendingPassword", password);
        session.setAttribute("pendingOtp", otp);
        session.setAttribute("pendingOtpExpiry", expiryTime);

        response.sendRedirect(request.getContextPath() + "/verify-otp");
    }
}