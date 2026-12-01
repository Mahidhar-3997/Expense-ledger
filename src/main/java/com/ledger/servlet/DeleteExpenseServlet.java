package com.ledger.servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.ExpenseDAO;

@WebServlet("/delete-expense")
public class DeleteExpenseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ExpenseDAO expenseDAO = new ExpenseDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long groupId = Long.parseLong(request.getParameter("groupId"));
        Long expenseId = Long.parseLong(request.getParameter("expenseId"));

        expenseDAO.deleteExpense(expenseId);
        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&msg=expense_deleted");
    }
}