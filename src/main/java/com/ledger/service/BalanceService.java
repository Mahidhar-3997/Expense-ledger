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
    public static class CategoryStat {
        private final String category;
        private final BigDecimal amount;
        private final int percentage;

        public CategoryStat(String category, BigDecimal amount, int percentage) {
            this.category = category;
            this.amount = amount;
            this.percentage = percentage;
        }

        public String getCategory() { return category; }
        public BigDecimal getAmount() { return amount; }
        public int getPercentage() { return percentage; }
    }

    public static class MemberSpendStat {
        private final User user;
        private final BigDecimal totalPaid;
        private final int percentage;

        public MemberSpendStat(User user, BigDecimal totalPaid, int percentage) {
            this.user = user;
            this.totalPaid = totalPaid;
            this.percentage = percentage;
        }

        public User getUser() { return user; }
        public BigDecimal getTotalPaid() { return totalPaid; }
        public int getPercentage() { return percentage; }
    }

    public List<CategoryStat> calculateCategoryBreakdown(List<Expense> expenses) {
        Map<String, BigDecimal> catTotals = new LinkedHashMap<>();
        catTotals.put("Food", BigDecimal.ZERO);
        catTotals.put("Stay", BigDecimal.ZERO);
        catTotals.put("Travel", BigDecimal.ZERO);
        catTotals.put("Bill", BigDecimal.ZERO);

        BigDecimal grandTotal = BigDecimal.ZERO;
        if (expenses != null) {
            for (Expense exp : expenses) {
                String t = exp.getTitle() == null ? "" : exp.getTitle().toLowerCase();
                String cat = "Bill";
                if (t.contains("hotel") || t.contains("stay") || t.contains("rent")) {
                    cat = "Stay";
                } else if (t.contains("dinner") || t.contains("lunch") || t.contains("food") || t.contains("coffee")) {
                    cat = "Food";
                } else if (t.contains("cab") || t.contains("uber") || t.contains("flight") || t.contains("train") || t.contains("bus") || t.contains("fuel")) {
                    cat = "Travel";
                }
                catTotals.put(cat, catTotals.get(cat).add(exp.getAmount()));
                grandTotal = grandTotal.add(exp.getAmount());
            }
        }

        List<CategoryStat> stats = new ArrayList<>();
        for (Map.Entry<String, BigDecimal> entry : catTotals.entrySet()) {
            int pct = 0;
            if (grandTotal.compareTo(BigDecimal.ZERO) > 0) {
                pct = entry.getValue()
                        .multiply(BigDecimal.valueOf(100))
                        .divide(grandTotal, 0, RoundingMode.HALF_UP)
                        .intValue();
            }
            stats.add(new CategoryStat(entry.getKey(), entry.getValue(), pct));
        }
        return stats;
    }

    public List<MemberSpendStat> calculateMemberContributions(ExpenseGroup group, List<Expense> expenses) {
        Map<Long, BigDecimal> paidMap = new LinkedHashMap<>();
        for (User m : group.getMembers()) {
            paidMap.put(m.getId(), BigDecimal.ZERO);
        }

        BigDecimal grandTotal = BigDecimal.ZERO;
        if (expenses != null) {
            for (Expense exp : expenses) {
                Long pid = exp.getPaidBy().getId();
                paidMap.put(pid, paidMap.getOrDefault(pid, BigDecimal.ZERO).add(exp.getAmount()));
                grandTotal = grandTotal.add(exp.getAmount());
            }
        }

        List<MemberSpendStat> list = new ArrayList<>();
        for (User m : group.getMembers()) {
            BigDecimal paid = paidMap.getOrDefault(m.getId(), BigDecimal.ZERO);
            int pct = 0;
            if (grandTotal.compareTo(BigDecimal.ZERO) > 0) {
                pct = paid.multiply(BigDecimal.valueOf(100))
                        .divide(grandTotal, 0, RoundingMode.HALF_UP)
                        .intValue();
            }
            list.add(new MemberSpendStat(m, paid, pct));
        }
        list.sort((a, b) -> b.getTotalPaid().compareTo(a.getTotalPaid()));
        return list;
    }
}