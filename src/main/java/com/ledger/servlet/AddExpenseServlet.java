package com.ledger.servlet;

import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.ledger.dao.ExpenseDAO;
import com.ledger.dao.GroupDAO;
import com.ledger.entity.Expense;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.ExpenseSplit;
import com.ledger.entity.User;

@WebServlet("/add-expense")
public class AddExpenseServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final GroupDAO groupDAO = new GroupDAO();
    private final ExpenseDAO expenseDAO = new ExpenseDAO();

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
        String title = request.getParameter("title");
        String amountStr = request.getParameter("amount");
        Long paidById = Long.parseLong(request.getParameter("paidById"));
        String splitType = request.getParameter("splitType");
        if (splitType == null || splitType.trim().isEmpty()) {
            splitType = "EQUAL";
        } else {
            splitType = splitType.trim().toUpperCase();
        }

        if (title == null || title.trim().isEmpty() || amountStr == null || amountStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=invalid_input");
            return;
        }

        BigDecimal totalAmount;
        try {
            totalAmount = new BigDecimal(amountStr.trim()).setScale(2, RoundingMode.HALF_UP);
            if (totalAmount.compareTo(BigDecimal.ZERO) <= 0) {
                response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=invalid_amount");
                return;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=invalid_amount");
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

        List<User> members = new ArrayList<>(group.getMembers());
        User paidByUser = members.stream()
                .filter(m -> m.getId().equals(paidById))
                .findFirst()
                .orElse(loggedInUser);

        Expense expense = new Expense(title.trim(), totalAmount, paidByUser, group);

        if ("EXACT".equals(splitType)) {
            BigDecimal sumExact = BigDecimal.ZERO;
            Map<User, BigDecimal> exactMap = new LinkedHashMap<>();

            for (User member : members) {
                String param = request.getParameter("exact_" + member.getId());
                BigDecimal val = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
                if (param != null && !param.trim().isEmpty()) {
                    try {
                        val = new BigDecimal(param.trim()).setScale(2, RoundingMode.HALF_UP);
                    } catch (NumberFormatException e) {
                        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=split_mismatch");
                        return;
                    }
                }
                if (val.compareTo(BigDecimal.ZERO) < 0) {
                    response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=split_mismatch");
                    return;
                }
                sumExact = sumExact.add(val);
                exactMap.put(member, val);
            }

            if (sumExact.compareTo(totalAmount) != 0) {
                response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=split_mismatch");
                return;
            }

            for (Map.Entry<User, BigDecimal> entry : exactMap.entrySet()) {
                if (entry.getValue().compareTo(BigDecimal.ZERO) > 0) {
                    expense.addSplit(new ExpenseSplit(entry.getKey(), entry.getValue()));
                }
            }

        } else if ("PERCENT".equals(splitType)) {
            BigDecimal sumPercent = BigDecimal.ZERO;
            Map<User, BigDecimal> percentMap = new LinkedHashMap<>();

            for (User member : members) {
                String param = request.getParameter("percent_" + member.getId());
                BigDecimal pct = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
                if (param != null && !param.trim().isEmpty()) {
                    try {
                        pct = new BigDecimal(param.trim()).setScale(2, RoundingMode.HALF_UP);
                    } catch (NumberFormatException e) {
                        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=percent_mismatch");
                        return;
                    }
                }
                if (pct.compareTo(BigDecimal.ZERO) < 0) {
                    response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=percent_mismatch");
                    return;
                }
                sumPercent = sumPercent.add(pct);
                percentMap.put(member, pct);
            }

            if (sumPercent.compareTo(new BigDecimal("100.00")) != 0) {
                response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&error=percent_mismatch");
                return;
            }

            BigDecimal hundred = new BigDecimal("100");
            BigDecimal allocated = BigDecimal.ZERO;
            User lastActiveMember = null;
            Map<User, BigDecimal> computedShares = new LinkedHashMap<>();

            for (Map.Entry<User, BigDecimal> entry : percentMap.entrySet()) {
                if (entry.getValue().compareTo(BigDecimal.ZERO) > 0) {
                    BigDecimal share = totalAmount.multiply(entry.getValue())
                            .divide(hundred, 2, RoundingMode.DOWN);
                    computedShares.put(entry.getKey(), share);
                    allocated = allocated.add(share);
                    lastActiveMember = entry.getKey();
                }
            }

            // Assign any rounding remainder (e.g., 0.01) to the last active participant
            BigDecimal remainder = totalAmount.subtract(allocated);
            if (lastActiveMember != null && remainder.compareTo(BigDecimal.ZERO) != 0) {
                computedShares.put(lastActiveMember, computedShares.get(lastActiveMember).add(remainder));
            }

            for (Map.Entry<User, BigDecimal> entry : computedShares.entrySet()) {
                if (entry.getValue().compareTo(BigDecimal.ZERO) > 0) {
                    expense.addSplit(new ExpenseSplit(entry.getKey(), entry.getValue()));
                }
            }

        } else {
            // Default: EQUAL Split with Remainder Handling (e.g., 100.00 / 3 -> 33.34, 33.33, 33.33)
            int memberCount = members.size();
            BigDecimal countBD = BigDecimal.valueOf(memberCount);
            BigDecimal baseShare = totalAmount.divide(countBD, 2, RoundingMode.DOWN);
            BigDecimal remainder = totalAmount.subtract(baseShare.multiply(countBD));
            BigDecimal oneCent = new BigDecimal("0.01");

            for (User member : members) {
                BigDecimal share = baseShare;
                if (remainder.compareTo(BigDecimal.ZERO) > 0) {
                    share = share.add(oneCent);
                    remainder = remainder.subtract(oneCent);
                }
                expense.addSplit(new ExpenseSplit(member, share));
            }
        }

        expenseDAO.saveExpense(expense);
        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&msg=expense_added");
    }
}