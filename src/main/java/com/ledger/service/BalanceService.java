package com.ledger.service;

import java.math.BigDecimal;
import java.util.*;

import com.ledger.entity.Expense;
import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.ExpenseSplit;
import com.ledger.entity.User;

public class BalanceService {

    // Simple DTO representing one simplified payment: "fromUser owes toUser amount"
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

    public List<Debt> calculateSimplifiedDebts(ExpenseGroup group, List<Expense> expenses) {
        // 1. Track net balance per userId: positive = gets money back, negative = owes money
        Map<Long, BigDecimal> netMap = new HashMap<>();
        Map<Long, User> userMap = new HashMap<>();

        for (User member : group.getMembers()) {
            netMap.put(member.getId(), BigDecimal.ZERO);
            userMap.put(member.getId(), member);
        }

        for (Expense exp : expenses) {
            Long payerId = exp.getPaidBy().getId();
            netMap.put(payerId, netMap.getOrDefault(payerId, BigDecimal.ZERO).add(exp.getAmount()));

            for (ExpenseSplit split : exp.getSplits()) {
                Long debtorId = split.getUser().getId();
                netMap.put(debtorId, netMap.getOrDefault(debtorId, BigDecimal.ZERO).subtract(split.getShareAmount()));
            }
        }

        // 2. Separate into debtors (< 0) and creditors (> 0)
        List<Map.Entry<Long, BigDecimal>> debtors = new ArrayList<>();
        List<Map.Entry<Long, BigDecimal>> creditors = new ArrayList<>();

        for (Map.Entry<Long, BigDecimal> entry : netMap.entrySet()) {
            int cmp = entry.getValue().compareTo(BigDecimal.ZERO);
            if (cmp < 0) {
                // Store owed amount as positive for easier subtraction
                debtors.add(new AbstractMap.SimpleEntry<>(entry.getKey(), entry.getValue().abs()));
            } else if (cmp > 0) {
                creditors.add(new AbstractMap.SimpleEntry<>(entry.getKey(), entry.getValue()));
            }
        }

        // 3. Greedy matching to minimize total number of transactions
        List<Debt> debts = new ArrayList<>();
        int i = 0, j = 0;
        while (i < debtors.size() && j < creditors.size()) {
            Map.Entry<Long, BigDecimal> debtor = debtors.get(i);
            Map.Entry<Long, BigDecimal> creditor = creditors.get(j);

            BigDecimal settleAmount = debtor.getValue().min(creditor.getValue());
            if (settleAmount.compareTo(BigDecimal.ZERO) > 0) {
                debts.add(new Debt(
                    userMap.get(debtor.getKey()),
                    userMap.get(creditor.getKey()),
                    settleAmount
                ));
            }

            debtor.setValue(debtor.getValue().subtract(settleAmount));
            creditor.setValue(creditor.getValue().subtract(settleAmount));

            if (debtor.getValue().compareTo(BigDecimal.ZERO) == 0) i++;
            if (creditor.getValue().compareTo(BigDecimal.ZERO) == 0) j++;
        }

        return debts;
    }
}