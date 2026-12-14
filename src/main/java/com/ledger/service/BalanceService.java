package com.ledger.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;

import com.ledger.entity.Expense;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.ExpenseSplit;
import com.ledger.entity.User;

public class BalanceService {

    // DTO representing one simplified payment: "fromUser owes toUser amount"
    public static class Debt {
        private final User fromUser;
        private final User toUser;
        private final BigDecimal amount;

        public Debt(User fromUser, User toUser, BigDecimal amount) {
            this.fromUser = fromUser;
            this.toUser = toUser;
            this.amount = amount;
        }

        public User getFromUser() { return fromUser; }
        public User getToUser() { return toUser; }
        public BigDecimal getAmount() { return amount; }
    }

    private static class BalanceNode {
        final User user;
        BigDecimal amount;

        BalanceNode(User user, BigDecimal amount) {
            this.user = user;
            this.amount = amount;
        }
    }

    /**
     * Counts raw unsimplified pairwise IOUs across all expenses
     * (excluding self-splits where payer == split user) so the UI can show
     * how many redundant payments were eliminated.
     */
    public int countRawObligations(List<Expense> expenses) {
        if (expenses == null) return 0;
        int rawCount = 0;
        for (Expense exp : expenses) {
            if (exp.getSplits() == null || exp.getPaidBy() == null) continue;
            Long payerId = exp.getPaidBy().getId();
            for (ExpenseSplit split : exp.getSplits()) {
                if (!split.getUser().getId().equals(payerId)
                        && split.getShareAmount().compareTo(BigDecimal.ZERO) > 0) {
                    rawCount++;
                }
            }
        }
        return rawCount;
    }

    /**
     * Computes minimum-transfer settlement plan using:
     * 1. Net ledger aggregation per member
     * 2. Exact-amount pairing pass (eliminates 2-step chains immediately)
     * 3. Max-Heap PriorityQueue greedy matching (largest debtor -> largest creditor)
     */
    public List<Debt> calculateSimplifiedDebts(ExpenseGroup group, List<Expense> expenses) {
        Map<Long, BigDecimal> netMap = new HashMap<>();
        Map<Long, User> userMap = new HashMap<>();

        for (User member : group.getMembers()) {
            netMap.put(member.getId(), BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP));
            userMap.put(member.getId(), member);
        }

        for (Expense exp : expenses) {
            Long payerId = exp.getPaidBy().getId();
            userMap.putIfAbsent(payerId, exp.getPaidBy());
            netMap.put(payerId, netMap.getOrDefault(payerId, BigDecimal.ZERO).add(exp.getAmount()));

            for (ExpenseSplit split : exp.getSplits()) {
                Long debtorId = split.getUser().getId();
                userMap.putIfAbsent(debtorId, split.getUser());
                netMap.put(debtorId, netMap.getOrDefault(debtorId, BigDecimal.ZERO).subtract(split.getShareAmount()));
            }
        }

        List<BalanceNode> debtors = new ArrayList<>();
        List<BalanceNode> creditors = new ArrayList<>();

        for (Map.Entry<Long, BigDecimal> entry : netMap.entrySet()) {
            BigDecimal net = entry.getValue().setScale(2, RoundingMode.HALF_UP);
            int cmp = net.compareTo(BigDecimal.ZERO);
            if (cmp < 0) {
                debtors.add(new BalanceNode(userMap.get(entry.getKey()), net.abs()));
            } else if (cmp > 0) {
                creditors.add(new BalanceNode(userMap.get(entry.getKey()), net));
            }
        }

        List<Debt> simplifiedDebts = new ArrayList<>();

        // Pass 1: Exact-Match Cancellation (if Debtor owes ₹500 and Creditor is owed ₹500, pair directly)
        Iterator<BalanceNode> dIt = debtors.iterator();
        while (dIt.hasNext()) {
            BalanceNode debtor = dIt.next();
            Iterator<BalanceNode> cIt = creditors.iterator();
            while (cIt.hasNext()) {
                BalanceNode creditor = cIt.next();
                if (debtor.amount.compareTo(creditor.amount) == 0) {
                    simplifiedDebts.add(new Debt(debtor.user, creditor.user, debtor.amount));
                    dIt.remove();
                    cIt.remove();
                    break;
                }
            }
        }

        // Pass 2: Max-Heap Greedy Matching (largest remaining debtor -> largest remaining creditor)
        PriorityQueue<BalanceNode> maxDebtors = new PriorityQueue<>(
                (a, b) -> b.amount.compareTo(a.amount));
        PriorityQueue<BalanceNode> maxCreditors = new PriorityQueue<>(
                (a, b) -> b.amount.compareTo(a.amount));

        maxDebtors.addAll(debtors);
        maxCreditors.addAll(creditors);

        while (!maxDebtors.isEmpty() && !maxCreditors.isEmpty()) {
            BalanceNode topDebtor = maxDebtors.poll();
            BalanceNode topCreditor = maxCreditors.poll();

            BigDecimal settleAmount = topDebtor.amount.min(topCreditor.amount);
            if (settleAmount.compareTo(BigDecimal.ZERO) > 0) {
                simplifiedDebts.add(new Debt(topDebtor.user, topCreditor.user, settleAmount));
            }

            BigDecimal remDebt = topDebtor.amount.subtract(settleAmount);
            BigDecimal remCredit = topCreditor.amount.subtract(settleAmount);

            if (remDebt.compareTo(BigDecimal.ZERO) > 0) {
                topDebtor.amount = remDebt;
                maxDebtors.offer(topDebtor);
            }
            if (remCredit.compareTo(BigDecimal.ZERO) > 0) {
                topCreditor.amount = remCredit;
                maxCreditors.offer(topCreditor);
            }
        }

        return simplifiedDebts;
    }
}