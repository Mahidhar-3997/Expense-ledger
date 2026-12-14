<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>${group.name} | ExpenseLedger</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <span>Hi, <strong>${sessionScope.loggedInUser.name}</strong></span>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn-logout">&larr; All Groups</a>
        <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<!-- Compute Ledger Totals in JSTL -->
<c:set var="totalSpend" value="0" />
<c:forEach var="e" items="${expenses}">
    <c:set var="totalSpend" value="${totalSpend + e.amount}" />
</c:forEach>
<c:set var="memberCount" value="${fn:length(group.members)}" />
<c:set var="perPersonAvg" value="${memberCount > 0 ? totalSpend / memberCount : 0}" />

<div class="dashboard-container">
    <!-- Group Header Card -->
    <div class="ledger-hero-card">
        <div>
            <span class="brand-badge">Group Ledger</span>
            <h1 style="font-size: 28px; font-weight: 800; margin-bottom: 6px;">${group.name}</h1>
            <p class="subtitle" style="margin-bottom: 14px;">${empty group.description ? 'Shared group expenses' : group.description}</p>
            <div class="member-pills" style="margin-bottom: 0;">
                <c:forEach var="m" items="${group.members}">
                    <span class="pill">
                        <span class="avatar-dot">${fn:substring(m.name, 0, 1)}</span>
                        ${m.name}
                    </span>
                </c:forEach>
            </div>
        </div>

        <c:if test="${group.createdBy.id == sessionScope.loggedInUser.id}">
            <form action="${pageContext.request.contextPath}/delete-group" method="post"
                  onsubmit="return confirm('Delete this entire group and all its expenses?');">
                <input type="hidden" name="groupId" value="${group.id}">
                <button type="submit" class="btn-danger-outline">Delete Group</button>
            </form>
        </c:if>
    </div>

    <!-- 3-Card Ledger Financial Summary Strip -->
    <div class="kpi-strip">
        <div class="kpi-card">
            <span class="kpi-label">Total Group Spend</span>
            <span class="kpi-value">&#8377;<fmt:formatNumber value="${totalSpend}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
            <span class="kpi-sub">Across ${fn:length(expenses)} recorded ${fn:length(expenses) == 1 ? 'bill' : 'bills'}</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Avg Share / Member</span>
            <span class="kpi-value">&#8377;<fmt:formatNumber value="${perPersonAvg}" type="number" minFractionDigits="2" maxFractionDigits="2"/></span>
            <span class="kpi-sub">Split across ${memberCount} ${memberCount == 1 ? 'member' : 'members'}</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Pending Transfers</span>
            <span class="kpi-value accent">${fn:length(debts)}</span>
            <span class="kpi-sub">${empty debts ? 'All balances cleared' : 'Simplified settlements ready'}</span>
        </div>
    </div>

    <!-- Who Owes Whom / Settle Up Card -->
    <div class="glass-card" style="max-width: 100%; margin-bottom: 28px; padding: 26px 28px;">
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; margin-bottom: 6px;">
            <div>
                <span class="brand-badge">Net Balances</span>
                <h2 style="margin-bottom: 0;">Who Owes Whom</h2>
            </div>
            <c:if test="${savedTransfers > 0}">
                <span class="expense-cat-tag" style="padding: 5px 12px; font-size: 11px;">
                    Simplified &bull; Saved ${savedTransfers} ${savedTransfers == 1 ? 'payment' : 'payments'}
                </span>
            </c:if>
        </div>
        <c:choose>
            <c:when test="${empty debts}">
                <div class="settled-banner">
                    <span>&#10003;</span>
                    <span>All settled up! Nobody owes anything in this group.</span>
                </div>
            </c:when>
            <c:otherwise>
                <div class="expense-list" style="margin-top: 16px;">
                    <c:forEach var="d" items="${debts}">
                        <div class="settlement-row">
                            <div class="settlement-flow">
                                <span class="pill">
                                    <span class="avatar-dot">${fn:substring(d.fromUser.name, 0, 1)}</span>
                                    <strong>${d.fromUser.name}</strong>
                                </span>
                                <span class="flow-arrow">pays &rarr;</span>
                                <span class="pill">
                                    <span class="avatar-dot">${fn:substring(d.toUser.name, 0, 1)}</span>
                                    <strong>${d.toUser.name}</strong>
                                </span>
                            </div>

                            <div style="display: flex; align-items: center; gap: 14px;">
                                <span class="settlement-amount">
                                    &#8377;<fmt:formatNumber value="${d.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                </span>
                                <form action="${pageContext.request.contextPath}/settle-up" method="post" style="margin: 0;">
                                    <input type="hidden" name="groupId" value="${group.id}">
                                    <input type="hidden" name="fromUserId" value="${d.fromUser.id}">
                                    <input type="hidden" name="toUserId" value="${d.toUser.id}">
                                    <input type="hidden" name="amount" value="${d.amount}">
                                    <button type="submit" class="btn-settle">Settle Up</button>
                                </form>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="grid-layout">
        <!-- Left Column: Log New Expense -->
        <div class="glass-card" style="max-width: 100%; padding: 28px;">
            <span class="brand-badge">Split Bill</span>
            <h2>Add Expense</h2>
            <p class="subtitle">Split equally across all ${memberCount} members.</p>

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

                <button type="submit" class="btn-primary" style="width: 100%; text-align: center;">Save &amp; Split Expense</button>
            </form>
        </div>

        <!-- Right Column: Expense History -->
        <div>
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
                <h2 style="margin-bottom: 0;">Expense History</h2>
                <span style="font-size: 13px; color: var(--text-muted);">${fn:length(expenses)} ${fn:length(expenses) == 1 ? 'Entry' : 'Entries'}</span>
            </div>

            <c:choose>
                <c:when test="${empty expenses}">
                    <div class="empty-state-card">
                        <h3>No Expenses Recorded Yet</h3>
                        <p class="subtitle" style="margin-bottom: 0;">Log your first shared bill on the left to calculate exact splits automatically.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="expense-list">
                        <c:forEach var="exp" items="${expenses}">
                            <c:set var="lowerTitle" value="${fn:toLowerCase(exp.title)}" />
                            <c:set var="catLabel" value="Bill" />
                            <c:if test="${fn:contains(lowerTitle, 'hotel') or fn:contains(lowerTitle, 'stay') or fn:contains(lowerTitle, 'rent')}">
                                <c:set var="catLabel" value="Stay" />
                            </c:if>
                            <c:if test="${fn:contains(lowerTitle, 'dinner') or fn:contains(lowerTitle, 'lunch') or fn:contains(lowerTitle, 'food') or fn:contains(lowerTitle, 'coffee')}">
                                <c:set var="catLabel" value="Food" />
                            </c:if>
                            <c:if test="${fn:contains(lowerTitle, 'cab') or fn:contains(lowerTitle, 'uber') or fn:contains(lowerTitle, 'flight') or fn:contains(lowerTitle, 'train') or fn:contains(lowerTitle, 'bus') or fn:contains(lowerTitle, 'fuel')}">
                                <c:set var="catLabel" value="Travel" />
                            </c:if>

                            <div class="expense-item">
                                <div>
                                    <div class="expense-title">
                                        <span class="expense-cat-tag">${catLabel}</span>${exp.title}
                                    </div>
                                    <div class="expense-meta">Paid by <strong>${exp.paidBy.name}</strong></div>
                                    <div class="split-tags">
                                        <c:forEach var="sp" items="${exp.splits}">
                                            <span class="split-tag">
                                                ${sp.user.name}: &#8377;<fmt:formatNumber value="${sp.shareAmount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                            </span>
                                        </c:forEach>
                                    </div>
                                </div>
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <div class="expense-amount">
                                        &#8377;<fmt:formatNumber value="${exp.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                    </div>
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

<!-- Floating Glass Toasts -->
<div class="toast-container" id="toastContainer">
    <c:if test="${param.msg == 'expense_added'}">
        <div class="toast">Expense added and split equally among members.</div>
    </c:if>
    <c:if test="${param.msg == 'settled'}">
        <div class="toast">Payment recorded and balance settled.</div>
    </c:if>
    <c:if test="${param.msg == 'expense_deleted'}">
        <div class="toast">Expense removed from ledger.</div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="toast toast-error">Please enter a valid title and positive amount.</div>
    </c:if>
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

<script>
    setTimeout(() => {
        document.querySelectorAll('.toast').forEach(t => {
            t.style.opacity = '0';
            t.style.transform = 'translateY(10px)';
            setTimeout(() => t.remove(), 400);
        });
    }, 3500);
</script>
</body>
</html>