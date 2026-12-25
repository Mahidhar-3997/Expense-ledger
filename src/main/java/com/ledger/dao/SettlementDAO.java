package com.ledger.dao;

import java.util.List;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import com.ledger.entity.Settlement;
import com.ledger.util.HibernateUtil;

public class SettlementDAO {

    public boolean saveSettlement(Settlement settlement) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.persist(settlement);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    public List<Settlement> getSettlementsByGroupId(Long groupId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            Query<Settlement> query = session.createQuery(
                "FROM Settlement s WHERE s.group.id = :groupId ORDER BY s.settledAt DESC, s.id DESC",
                Settlement.class);
            query.setParameter("groupId", groupId);
            return query.list();
        }
    }

    public boolean confirmSettlement(Long settlementId, Long receiverUserId) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Settlement settlement = session.get(Settlement.class, settlementId);
            if (settlement == null || !settlement.getToUser().getId().equals(receiverUserId)) {
                return false;
            }
            settlement.setStatus("VERIFIED");
            session.merge(settlement);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }
}