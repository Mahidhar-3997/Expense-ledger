package com.ledger.servlet;

import java.io.IOException;
import java.util.List;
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
import com.ledger.entity.Settlement;
import com.ledger.entity.User;
import com.ledger.service.BalanceService;

@WebServlet("/group")
public class GroupDetailsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();
    private final SettlementDAO settlementDAO = new SettlementDAO();
    private final BalanceService balanceService = new BalanceService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (loggedInUser == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        Long groupId = Long.parseLong(idParam);
        ExpenseGroup group = groupDAO.findById(groupId);

        if (group == null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        // Security check: ensure logged-in user belongs to this group
        boolean isMember = group.getMembers().stream()
                .anyMatch(m -> m.getId().equals(loggedInUser.getId()));
        if (!isMember) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        List<Expense> expenses = expenseDAO.getExpensesByGroupId(groupId);
        List<Settlement> settlements = settlementDAO.getSettlementsByGroupId(groupId);
        List<BalanceService.Debt> debts = balanceService.calculateSimplifiedDebts(group, expenses);
        int rawObligations = balanceService.countRawObligations(expenses);
        int savedTransfers = Math.max(0, rawObligations - debts.size());
        List<BalanceService.CategoryStat> categoryStats = balanceService.calculateCategoryBreakdown(expenses);
        List<BalanceService.MemberSpendStat> memberStats = balanceService.calculateMemberContributions(group, expenses);

        request.setAttribute("group", group);
        request.setAttribute("expenses", expenses);
        request.setAttribute("settlements", settlements);
        request.setAttribute("debts", debts);
        request.setAttribute("savedTransfers", savedTransfers);
        request.setAttribute("categoryStats", categoryStats);
        request.setAttribute("memberStats", memberStats);
        request.getRequestDispatcher("/group-details.jsp").forward(request, response);
    }
}