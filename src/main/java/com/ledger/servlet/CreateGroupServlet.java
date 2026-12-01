package com.ledger.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.GroupDAO;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.User;

@WebServlet("/create-group")
public class CreateGroupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (loggedInUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String name = request.getParameter("name");
        String description = request.getParameter("description");

        if (name == null || name.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=empty_name");
            return;
        }

        ExpenseGroup group = new ExpenseGroup(
            name.trim(),
            (description != null) ? description.trim() : "",
            loggedInUser
        );

        if (groupDAO.createGroup(group)) {
            response.sendRedirect(request.getContextPath() + "/dashboard?msg=group_created");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=create_failed");
        }
    }
}