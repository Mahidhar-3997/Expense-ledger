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
</head>
<body>
<nav class="navbar">
    <div class="nav-logo">ExpenseLedger</div>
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
    <c:if test="${not empty param.error}">
        <div class="alert alert-error">Please enter a valid title and positive amount.</div>
    </c:if>

    <!-- Group Header -->
    <div class="glass-card" style="max-width: 100%; margin-bottom: 28px;">
        <span class="brand-badge">Group Ledger</span>
        <h2>${group.name}</h2>
        <p class="subtitle">${empty group.description ? 'Shared group expenses' : group.description}</p>
        <div class="member-pills" style="margin-bottom: 0;">
            <c:forEach var="m" items="${group.members}">
                <span class="pill">${m.name}</span>
            </c:forEach>
        </div>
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
                                <div class="expense-amount">&#8377;${exp.amount}</div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>
</body>
</html>