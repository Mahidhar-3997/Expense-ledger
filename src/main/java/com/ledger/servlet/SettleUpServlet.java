package com.ledger.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.ExpenseDAO;
import com.ledger.dao.GroupDAO;
import com.ledger.dao.SettlementDAO;
import com.ledger.entity.Expense;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.ExpenseSplit;
import com.ledger.entity.Settlement;
import com.ledger.entity.User;

@WebServlet("/settle-up")
public class SettleUpServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();
    private final SettlementDAO settlementDAO = new SettlementDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        Long groupId = Long.parseLong(request.getParameter("groupId"));
        Long fromUserId = Long.parseLong(request.getParameter("fromUserId"));
        Long toUserId = Long.parseLong(request.getParameter("toUserId"));
        BigDecimal amount = new BigDecimal(request.getParameter("amount")).setScale(2, RoundingMode.HALF_UP);

        ExpenseGroup group = groupDAO.findById(groupId);
        if (group == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        User fromUser = group.getMembers().stream()
                .filter(m -> m.getId().equals(fromUserId)).findFirst().orElse(null);
        User toUser = group.getMembers().stream()
                .filter(m -> m.getId().equals(toUserId)).findFirst().orElse(null);

        if (fromUser != null && toUser != null) {
            // 1. Record ledger offset so BalanceService reduces remaining debt
            Expense ledgerOffset = new Expense(
                "Settlement: " + fromUser.getName() + " \u2192 " + toUser.getName(),
                amount,
                fromUser,
                group
            );
            ledgerOffset.addSplit(new ExpenseSplit(toUser, amount));
            expenseDAO.saveExpense(ledgerOffset);

            // 2. Record immutable audit trail entry in settlements table
            Settlement auditRecord = new Settlement(group, fromUser, toUser, amount);
            settlementDAO.saveSettlement(auditRecord);
        }

        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&msg=settled");
    }
}