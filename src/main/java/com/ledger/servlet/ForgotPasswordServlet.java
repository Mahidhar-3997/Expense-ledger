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
import com.ledger.entity.User;
import com.ledger.util.EmailUtil;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(true);
        if (session.getAttribute("resetStep") == null) {
            session.setAttribute("resetStep", "email");
        }
        request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(true);

        if ("send-otp".equals(action)) {
            String email = request.getParameter("email");
            if (email == null || email.trim().isEmpty()) {
                request.setAttribute("error", "Please enter your registered email address.");
                session.setAttribute("resetStep", "email");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }
            email = email.trim().toLowerCase();
            User user = userDAO.findByEmail(email);

            if (user == null) {
                request.setAttribute("error", "No account found with that email address.");
                session.setAttribute("resetStep", "email");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            if ("GOOGLE".equalsIgnoreCase(user.getAuthProvider())) {
                request.setAttribute("error", "This account uses Google Sign-In. You don't need a password.");
                session.setAttribute("resetStep", "email");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            String otp = String.format("%06d", SECURE_RANDOM.nextInt(1_000_000));
            long expiryTime = System.currentTimeMillis() + (5 * 60 * 1000L);

            try {
                EmailUtil.sendOtpEmail(email, user.getName(), otp);
            } catch (MessagingException e) {
                e.printStackTrace();
                request.setAttribute("error", "Could not send verification email. Please try again.");
                session.setAttribute("resetStep", "email");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            session.setAttribute("resetEmail", email);
            session.setAttribute("resetOtp", otp);
            session.setAttribute("resetOtpExpiry", expiryTime);
            session.setAttribute("resetStep", "otp");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }

        if ("verify-otp".equals(action)) {
            String enteredOtp = request.getParameter("otp");
            String storedOtp = (String) session.getAttribute("resetOtp");
            Long expiryTime = (Long) session.getAttribute("resetOtpExpiry");

            if (expiryTime == null || System.currentTimeMillis() > expiryTime) {
                clearResetSession(session);
                request.setAttribute("error", "Your verification code has expired. Please start again.");
                session.setAttribute("resetStep", "email");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            if (enteredOtp == null || !enteredOtp.trim().equals(storedOtp)) {
                request.setAttribute("error", "Invalid verification code. Please check your inbox and try again.");
                session.setAttribute("resetStep", "otp");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            session.setAttribute("resetStep", "reset");
            request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            return;
        }

        if ("reset-password".equals(action)) {
            String email = (String) session.getAttribute("resetEmail");
            String newPassword = request.getParameter("password");
            String confirmPassword = request.getParameter("confirmPassword");

            if (email == null) {
                response.sendRedirect(request.getContextPath() + "/forgot-password");
                return;
            }

            if (newPassword == null || !newPassword.equals(confirmPassword)) {
                request.setAttribute("error", "Passwords do not match.");
                session.setAttribute("resetStep", "reset");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            String passwordRegex = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[^A-Za-z\\d\\s])\\S{8,}$";
            if (!newPassword.matches(passwordRegex)) {
                request.setAttribute("error",
                    "Password must be at least 8 characters with uppercase, lowercase, a number, and a special character.");
                session.setAttribute("resetStep", "reset");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
                return;
            }

            if (userDAO.updatePasswordByEmail(email, newPassword)) {
                clearResetSession(session);
                response.sendRedirect(request.getContextPath() + "/login?reset=true");
            } else {
                request.setAttribute("error", "Failed to update password. Please try again.");
                session.setAttribute("resetStep", "reset");
                request.getRequestDispatcher("/forgot-password.jsp").forward(request, response);
            }
        }
    }

    private void clearResetSession(HttpSession session) {
        session.removeAttribute("resetEmail");
        session.removeAttribute("resetOtp");
        session.removeAttribute("resetOtpExpiry");
        session.removeAttribute("resetStep");
    }
}