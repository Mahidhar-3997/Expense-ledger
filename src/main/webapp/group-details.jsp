<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${group.name} | Expense Ledger</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <a href="${pageContext.request.contextPath}/dashboard" class="btn-logout">&larr; All Groups</a>
        <span>Hi, <strong>${sessionScope.loggedInUser.name}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
    </div>
</nav>

<div class="dashboard-container">
    <c:if test="${param.msg == 'expense_added'}">
        <div class="alert alert-success">Expense added and split equally among members!</div>
    </c:if>
    <c:if test="${param.msg == 'settled'}">
        <div class="alert alert-success">Payment recorded and balance settled!</div>
    </c:if>
    <c:if test="${param.msg == 'expense_deleted'}">
        <div class="alert alert-success">Expense removed from ledger.</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="alert alert-error">Please enter a valid title and positive amount.</div>
    </c:if>

    <!-- Group Header -->
    <div class="glass-card" style="max-width: 100%; margin-bottom: 28px; display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 16px;">
        <div>
            <span class="brand-badge">Group Ledger</span>
            <h2>${group.name}</h2>
            <p class="subtitle">${empty group.description ? 'Shared group expenses' : group.description}</p>
            <div class="member-pills" style="margin-bottom: 0;">
                <c:forEach var="m" items="${group.members}">
                    <span class="pill">${m.name}</span>
                </c:forEach>
            </div>
        </div>

        <c:if test="${group.createdBy.id == sessionScope.loggedInUser.id}">
            <form action="${pageContext.request.contextPath}/delete-group" method="post"
                  onsubmit="return confirm('Delete this entire group and all its expenses?');">
                <input type="hidden" name="groupId" value="${group.id}">
                <button type="submit" class="btn-logout" style="border-color: #ef4444; color: #fca5a5;">
                    Delete Group
                </button>
            </form>
        </c:if>
    </div>

    <!-- Who Owes Whom / Settle Up Card -->
    <div class="glass-card" style="max-width: 100%; margin-bottom: 28px;">
        <span class="brand-badge">Net Balances</span>
        <h2>Who Owes Whom</h2>
        <c:choose>
            <c:when test="${empty debts}">
                <p class="subtitle" style="margin-bottom: 0; color: #6ee7b7;">All settled up! Nobody owes anything in this group.</p>
            </c:when>
            <c:otherwise>
                <div class="expense-list" style="margin-top: 14px;">
                    <c:forEach var="d" items="${debts}">
                        <div class="expense-item" style="padding: 14px 18px;">
                            <div>
                                <strong>${d.fromUser.name}</strong> owes <strong>${d.toUser.name}</strong>
                                <span style="color: var(--accent); font-weight: 700; margin-left: 8px;">&#8377;${d.amount}</span>
                            </div>
                            <form action="${pageContext.request.contextPath}/settle-up" method="post" style="margin: 0;">
                                <input type="hidden" name="groupId" value="${group.id}">
                                <input type="hidden" name="fromUserId" value="${d.fromUser.id}">
                                <input type="hidden" name="toUserId" value="${d.toUser.id}">
                                <input type="hidden" name="amount" value="${d.amount}">
                                <button type="submit" class="btn-sm">Settle Up</button>
                            </form>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="grid-layout">
        <!-- Left Column: Log New Expense -->
        <div class="glass-card" style="max-width: 100%;">
            <span class="brand-badge">Split Bill</span>
            <h2>Add Expense</h2>
            <p class="subtitle">Split equally across all ${group.members.size()} members.</p>

            <form action="${pageContext.request.contextPath}/add-expense" method="post">
                <input type="hidden" name="groupId" value="${group.id}">

                <div class="form-group">
                    <label>Description</label>
                    <input type="text" name="title" placeholder="e.g., Hotel Stay, Dinner, Cab" required>
                </div>

                <div class="form-group">
                    <label>Amount (&#8377;)</label>
                    <input type="number" name="amount" step="0.01" min="0.01" placeholder="0.00" required>
                </div>

                <div class="form-group">
                    <label>Paid By</label>
                    <select name="paidById">
                        <c:forEach var="m" items="${group.members}">
                            <option value="${m.id}" ${m.id == sessionScope.loggedInUser.id ? 'selected' : ''}>
                                ${m.name}
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <button type="submit" class="btn-primary">Save &amp; Split Expense</button>
            </form>
        </div>

        <!-- Right Column: Expense History -->
        <div>
            <h2 style="margin-bottom: 16px;">Expense History</h2>
            <c:choose>
                <c:when test="${empty expenses}">
                    <div class="glass-card" style="max-width: 100%;">
                        <p class="subtitle" style="margin-bottom: 0;">No expenses logged yet. Add your first bill on the left!</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="expense-list">
                        <c:forEach var="exp" items="${expenses}">
                            <div class="expense-item">
                                <div>
                                    <div class="expense-title">${exp.title}</div>
                                    <div class="expense-meta">Paid by <strong>${exp.paidBy.name}</strong></div>
                                    <div class="split-tags">
                                        <c:forEach var="sp" items="${exp.splits}">
                                            <span class="split-tag">${sp.user.name}: &#8377;${sp.shareAmount}</span>
                                        </c:forEach>
                                    </div>
                                </div>
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <div class="expense-amount">&#8377;${exp.amount}</div>
                                    <form action="${pageContext.request.contextPath}/delete-expense" method="post" style="margin: 0;"
                                          onsubmit="return confirm('Delete this expense?');">
                                        <input type="hidden" name="groupId" value="${group.id}">
                                        <input type="hidden" name="expenseId" value="${exp.id}">
                                        <button type="submit" class="btn-logout" style="padding: 6px 10px; font-size: 12px;" title="Delete Expense">
                                            &times;
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>
<footer class="site-footer">
        <div class="footer-inner">
            <div class="footer-left">
                <span class="footer-logo">Expense<span>Ledger</span></span>
                <span class="footer-sep">&bull;</span>
                <span>&copy; 2026 ExpenseLedger. All rights reserved.</span>
            </div>
            <div class="footer-links">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                <a href="https://mail.google.com/mail/?view=cm&to=maddasanimahidhar@gmail.com&su=ExpenseLedger%20Support" target="_blank" rel="noopener">Support</a>
            </div>
        </div>
    </footer>
</body>
</html>