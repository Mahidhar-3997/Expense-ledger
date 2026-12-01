package com.ledger.dao;

import java.util.List;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import com.ledger.entity.ExpenseGroup;
import com.ledger.entity.User;
import com.ledger.util.HibernateUtil;

public class GroupDAO {

    // 1. Save a newly created group
    public boolean createGroup(ExpenseGroup group) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.persist(group);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // 2. Fetch all groups where the logged-in user is a member
    public List<ExpenseGroup> getGroupsForUser(Long userId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<ExpenseGroup> query = session.createQuery(
                "SELECT DISTINCT g FROM ExpenseGroup g JOIN g.members m WHERE m.id = :userId ORDER BY g.id DESC",
                ExpenseGroup.class);
            query.setParameter("userId", userId);
            return query.list();
        }
    }

    // 3. Find a group by ID
    public ExpenseGroup findById(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(ExpenseGroup.class, groupId);
        }
    }

    // 4. Add a registered user to an existing group
    public boolean addMemberToGroup(Long groupId, User newMember) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            ExpenseGroup group = session.get(ExpenseGroup.class, groupId);
            if (group != null) {
                group.getMembers().add(newMember);
                session.merge(group);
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
 // 5. Delete an entire group (cascades to expenses, splits, and group_members join rows)
    public boolean deleteGroup(Long groupId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            ExpenseGroup group = session.get(ExpenseGroup.class, groupId);
            if (group != null) {
                session.remove(group);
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