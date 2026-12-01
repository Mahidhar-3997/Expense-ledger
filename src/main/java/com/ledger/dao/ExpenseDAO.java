package com.ledger.dao;

import java.util.List;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import com.ledger.entity.Expense;
import com.ledger.util.HibernateUtil;

public class ExpenseDAO {

    // 1. Save an expense along with all its cascaded ExpenseSplit records
    public boolean saveExpense(Expense expense) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.persist(expense);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // 2. Fetch all expenses for a specific group (newest first)
    public List<Expense> getExpensesByGroupId(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<Expense> query = session.createQuery(
                "FROM Expense e WHERE e.group.id = :groupId ORDER BY e.createdAt DESC, e.id DESC",
                Expense.class);
            query.setParameter("groupId", groupId);
            return query.list();
        }
    }
 // 3. Delete a single expense (cascades automatically to its ExpenseSplit rows)
    public boolean deleteExpense(Long expenseId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Expense expense = session.get(Expense.class, expenseId);
            if (expense != null) {
                session.remove(expense);
                tx.commit();
                return true;
            }
            return false;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }
}