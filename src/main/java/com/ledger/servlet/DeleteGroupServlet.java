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

@WebServlet("/delete-group")
public class DeleteGroupServlet extends HttpServlet {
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

        Long groupId = Long.parseLong(request.getParameter("groupId"));
        ExpenseGroup group = groupDAO.findById(groupId);

        // Only the group creator can delete the entire group
        if (group != null && group.getCreatedBy().getId().equals(loggedInUser.getId())) {
            groupDAO.deleteGroup(groupId);
            response.sendRedirect(request.getContextPath() + "/dashboard?msg=group_deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=unauthorized");
        }
    }
}