package com.ledger.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.GroupDAO;
import com.ledger.dao.UserDAO;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.User;

@WebServlet("/add-member")
public class AddMemberServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long groupId = Long.parseLong(request.getParameter("groupId"));
        String memberEmail = request.getParameter("memberEmail").trim().toLowerCase();

        User userToAdd = userDAO.findByEmail(memberEmail);
        if (userToAdd == null) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=user_not_found");
            return;
        }

        ExpenseGroup group = groupDAO.findById(groupId);
        boolean alreadyMember = group.getMembers().stream()
                .anyMatch(m -> m.getId().equals(userToAdd.getId()));

        if (alreadyMember) {
            response.sendRedirect(request.getContextPath() + "/dashboard?error=already_member");
            return;
        }

        groupDAO.addMemberToGroup(groupId, userToAdd);
        response.sendRedirect(request.getContextPath() + "/dashboard?msg=member_added");
    }
}