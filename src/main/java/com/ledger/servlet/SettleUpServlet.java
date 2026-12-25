package com.ledger.servlet;

import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.file.Paths;
import java.util.UUID;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import com.ledger.dao.ExpenseDAO;
import com.ledger.dao.GroupDAO;
import com.ledger.dao.SettlementDAO;
import com.ledger.entity.Expense;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.ExpenseSplit;
import com.ledger.entity.Settlement;
import com.ledger.entity.User;

@WebServlet("/settle-up")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize = 5 * 1024 * 1024,        // 5 MB
    maxRequestSize = 10 * 1024 * 1024     // 10 MB
)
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
        String upiRefId = request.getParameter("upiRefId");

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
            // Handle optional payment proof screenshot upload
            String proofPath = null;
            Part proofPart = request.getPart("proofImage");
            if (proofPart != null && proofPart.getSize() > 0) {
                String submitted = Paths.get(proofPart.getSubmittedFileName()).getFileName().toString();
                String ext = "";
                int dot = submitted.lastIndexOf('.');
                if (dot >= 0) {
                    ext = submitted.substring(dot);
                }
                String fileName = "proof_" + groupId + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

                String uploadDir = getServletContext().getRealPath("") + File.separator + "uploads" + File.separator + "proofs";
                File dir = new File(uploadDir);
                if (!dir.exists()) {
                    dir.mkdirs();
                }

                proofPart.write(uploadDir + File.separator + fileName);
                proofPath = "uploads/proofs/" + fileName;
            }

            // 1. Record ledger offset so BalanceService reduces remaining debt
            Expense ledgerOffset = new Expense(
                "Settlement: " + fromUser.getName() + " \u2192 " + toUser.getName(),
                amount,
                fromUser,
                group
            );
            ledgerOffset.addSplit(new ExpenseSplit(toUser, amount));
            expenseDAO.saveExpense(ledgerOffset);

            // 2. Record audit trail entry with proof + PENDING_CONFIRM status
            String cleanRef = (upiRefId == null || upiRefId.isBlank()) ? null : upiRefId.trim();
            Settlement auditRecord = new Settlement(
                group,
                fromUser,
                toUser,
                amount,
                proofPath,
                cleanRef,
                "PENDING_CONFIRM"
            );
            settlementDAO.saveSettlement(auditRecord);
        }

        response.sendRedirect(request.getContextPath() + "/group?id=" + groupId + "&msg=settled");
    }
}