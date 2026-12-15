package com.ledger.servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;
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

@WebServlet("/export-ledger")
public class ExportLedgerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();
    private final SettlementDAO settlementDAO = new SettlementDAO();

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
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        Long groupId;
        try {
            groupId = Long.parseLong(idParam.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        ExpenseGroup group = groupDAO.findById(groupId);
        if (group == null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        boolean isMember = group.getMembers().stream()
                .anyMatch(m -> m.getId().equals(loggedInUser.getId()));
        if (!isMember) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        List<Expense> expenses = expenseDAO.getExpensesByGroupId(groupId);
        List<Settlement> settlements = settlementDAO.getSettlementsByGroupId(groupId);

        String safeGroupName = group.getName().replaceAll("[^a-zA-Z0-9_-]", "_");
        String fileName = safeGroupName + "_ledger_" + LocalDate.now() + ".csv";

        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        try (PrintWriter out = response.getWriter()) {
            // Section 1: Expenses & Split Breakdown
            out.println("SECTION,DATE,DESCRIPTION,PAID BY,AMOUNT (INR),SPLIT BREAKDOWN");

            BigDecimal totalGroupSpend = BigDecimal.ZERO;
            for (Expense exp : expenses) {
                String title = exp.getTitle() != null ? exp.getTitle() : "";
                boolean isSettlementOffset = title.startsWith("Settlement:");
                if (!isSettlementOffset) {
                    totalGroupSpend = totalGroupSpend.add(exp.getAmount());
                }

                String dateStr = exp.getCreatedAt() != null
                        ? exp.getCreatedAt().toString().replace('T', ' ').substring(0, Math.min(16, exp.getCreatedAt().toString().length()))
                        : "";

                String splitSummary = exp.getSplits().stream()
                        .map(s -> s.getUser().getName() + ": " + s.getShareAmount().toPlainString())
                        .collect(Collectors.joining(" | "));

                out.printf("%s,%s,%s,%s,%s,%s%n",
                        isSettlementOffset ? "SETTLEMENT_OFFSET" : "EXPENSE",
                        escapeCsv(dateStr),
                        escapeCsv(title),
                        escapeCsv(exp.getPaidBy().getName()),
                        exp.getAmount().toPlainString(),
                        escapeCsv(splitSummary));
            }

            out.println();
            out.printf("TOTAL_GROUP_SPEND,,,,%s,%n", totalGroupSpend.toPlainString());
            out.println();

            // Section 2: Immutable Settlement Audit Trail
            out.println("AUDIT_SECTION,SETTLED_AT,FROM_USER,TO_USER,AMOUNT_CLEARED (INR),STATUS");
            for (Settlement st : settlements) {
                String settledAt = st.getSettledAt() != null
                        ? st.getSettledAt().toString().replace('T', ' ').substring(0, Math.min(16, st.getSettledAt().toString().length()))
                        : "";
                out.printf("SETTLEMENT,%s,%s,%s,%s,CLEARED%n",
                        escapeCsv(settledAt),
                        escapeCsv(st.getFromUser().getName()),
                        escapeCsv(st.getToUser().getName()),
                        st.getAmount().toPlainString());
            }
        }
    }

    private String escapeCsv(String value) {
        if (value == null) return "";
        String cleaned = value;
        if (cleaned.startsWith("=") || cleaned.startsWith("+") || cleaned.startsWith("-") || cleaned.startsWith("@")) {
            cleaned = "'" + cleaned;
        }
        if (cleaned.contains(",") || cleaned.contains("\"") || cleaned.contains("\n")) {
            cleaned = "\"" + cleaned.replace("\"", "\"\"") + "\"";
        }
        return cleaned;
    }
}