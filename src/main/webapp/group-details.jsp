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
        <div class="user-menu-wrapper">
            <button type="button" class="user-avatar-btn" id="userMenuBtn" aria-expanded="false">
                <span class="user-avatar-circle">${sessionScope.loggedInUser.name.substring(0, 1)}</span>
                <span>${sessionScope.loggedInUser.name}</span>
            </button>

            <div class="user-dropdown" id="userDropdown">
                <div class="dropdown-header">
                    <div class="dropdown-name">${sessionScope.loggedInUser.name}</div>
                    <div class="dropdown-email">${sessionScope.loggedInUser.email}</div>
                </div>
                <a href="${pageContext.request.contextPath}/profile" class="dropdown-item">My Profile</a>
                <a href="${pageContext.request.contextPath}/forgot-password" class="dropdown-item">Reset Password</a>
                <div class="dropdown-divider"></div>
                <a href="${pageContext.request.contextPath}/logout" class="dropdown-item">Logout</a>
                <form action="${pageContext.request.contextPath}/delete-account" method="post"
                      onsubmit="return confirm('Are you sure you want to permanently delete your account? This cannot be undone.');">
                    <button type="submit" class="dropdown-item danger">Delete Account</button>
                </form>
            </div>
        </div>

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

        <div style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
            <a href="${pageContext.request.contextPath}/export-ledger?id=${group.id}"
               class="btn-sm"
               style="text-decoration: none; display: inline-flex; align-items: center; gap: 6px;">
                &#11015; Export CSV
            </a>

            <c:if test="${group.createdBy.id == sessionScope.loggedInUser.id}">
                <form action="${pageContext.request.contextPath}/delete-group" method="post"
                      style="margin: 0;"
                      onsubmit="return confirm('Delete this entire group and all its expenses?');">
                    <input type="hidden" name="groupId" value="${group.id}">
                    <button type="submit" class="btn-danger-outline">Delete Group</button>
                </form>
            </c:if>
        </div>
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

    <!-- Spending Analytics Strip (Category Breakdown + Member Contributions) -->
    <c:if test="${not empty expenses}">
        <div class="grid-layout" style="margin-bottom: 28px;">
            <!-- Left: Spend by Category -->
            <div class="glass-card" style="max-width: 100%; padding: 24px 26px;">
                <span class="brand-badge">Analytics</span>
                <h2 style="margin-bottom: 16px;">Spend by Category</h2>

                <c:forEach var="cat" items="${categoryStats}">
                    <div style="margin-bottom: 14px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; font-size: 13px; margin-bottom: 6px;">
                            <span style="font-weight: 600;">${cat.category}</span>
                            <span style="color: var(--text-muted);">
                                &#8377;<fmt:formatNumber value="${cat.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                <strong style="color: var(--text-main); margin-left: 6px;">(${cat.percentage}%)</strong>
                            </span>
                        </div>
                        <div style="width: 100%; height: 8px; border-radius: 999px; background: rgba(255,255,255,0.08); overflow: hidden;">
                            <div style="width: ${cat.percentage}%; height: 100%; border-radius: 999px; background: var(--accent, #dc2626); transition: width 0.5s ease;"></div>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <!-- Right: Contributions Paid by Member -->
            <div class="glass-card" style="max-width: 100%; padding: 24px 26px;">
                <span class="brand-badge">Top Payers</span>
                <h2 style="margin-bottom: 16px;">Paid by Member</h2>

                <c:forEach var="ms" items="${memberStats}">
                    <div style="margin-bottom: 14px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; font-size: 13px; margin-bottom: 6px;">
                            <span style="display: flex; align-items: center; gap: 8px; font-weight: 600;">
                                <span class="avatar-dot" style="width: 22px; height: 22px; font-size: 11px;">${fn:substring(ms.user.name, 0, 1)}</span>
                                ${ms.user.name}
                            </span>
                            <span style="color: var(--text-muted);">
                                &#8377;<fmt:formatNumber value="${ms.totalPaid}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                <strong style="color: var(--text-main); margin-left: 6px;">(${ms.percentage}%)</strong>
                            </span>
                        </div>
                        <div style="width: 100%; height: 8px; border-radius: 999px; background: rgba(255,255,255,0.08); overflow: hidden;">
                            <div style="width: ${ms.percentage}%; height: 100%; border-radius: 999px; background: #22c55e; transition: width 0.5s ease;"></div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <div class="grid-layout">
        <!-- Left Column: Log New Expense -->
        <div class="glass-card" style="max-width: 100%; padding: 28px;">
            <span class="brand-badge">Split Bill</span>
            <h2>Add Expense</h2>
            <p class="subtitle" id="splitSubtitle">Split equally across all ${memberCount} members.</p>

            <div style="margin-bottom: 14px; padding: 12px 14px; border: 1px dashed var(--surface-subtle-border); border-radius: 10px; background: var(--surface-subtle);">
                <div style="display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap;">
                    <span style="font-size: 13px; color: var(--text-muted);">Have a bill or UPI screenshot? Auto-fill this form:</span>
                    <label for="receiptInput" class="btn-secondary" style="padding: 8px 14px; font-size: 13px; cursor: pointer;">
                        Scan Receipt
                    </label>
                    <input type="file" id="receiptInput" accept="image/*" capture="environment" style="display: none;">
                </div>
                <div id="scanStatus" style="font-size: 12.5px; margin-top: 8px; display: none;"></div>
            </div>

            <form action="${pageContext.request.contextPath}/add-expense" method="post" id="addExpenseForm">
                <input type="hidden" name="groupId" value="${group.id}">
                <input type="hidden" name="splitType" id="splitTypeInput" value="EQUAL">

                <div class="form-group">
                    <label>Description</label>
                    <input type="text" name="title" id="expenseTitleInput" placeholder="e.g., Hotel Stay, Dinner, Cab" required>
                </div>

                <div class="form-group">
                    <label>Amount (&#8377;)</label>
                    <input type="number" name="amount" id="expenseTotalInput" step="0.01" min="0.01" placeholder="0.00" oninput="recalcSplitStatus()" required>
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

                <!-- Split Mode Selector -->
                <div class="form-group">
                    <label>Split Mode</label>
                    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px;">
                        <button type="button" class="split-mode-btn btn-sm" data-mode="EQUAL" onclick="setSplitMode('EQUAL')">Equal (=)</button>
                        <button type="button" class="split-mode-btn btn-logout" data-mode="EXACT" onclick="setSplitMode('EXACT')">Exact (&#8377;)</button>
                        <button type="button" class="split-mode-btn btn-logout" data-mode="PERCENT" onclick="setSplitMode('PERCENT')">Percent (%)</button>
                    </div>
                </div>

                <!-- Exact Amount Inputs -->
                <div id="exactSplitBox" style="display: none; margin-bottom: 16px; padding: 14px; border-radius: 12px; border: 1px solid var(--border-subtle); background: rgba(255,255,255,0.02);">
                    <div style="display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 10px;">
                        <span style="color: var(--text-muted);">Enter exact share per member</span>
                        <span id="exactRemainingBadge" style="font-weight: 700; color: var(--accent);">Left: &#8377;0.00</span>
                    </div>
                    <c:forEach var="m" items="${group.members}">
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 8px;">
                            <span style="font-size: 13px;">${m.name}</span>
                            <input type="number" name="exact_${m.id}" class="exact-input" step="0.01" min="0" placeholder="0.00"
                                   style="width: 115px; padding: 7px 10px; text-align: right;" oninput="recalcSplitStatus()">
                        </div>
                    </c:forEach>
                </div>

                <!-- Percentage Inputs -->
                <div id="percentSplitBox" style="display: none; margin-bottom: 16px; padding: 14px; border-radius: 12px; border: 1px solid var(--border-subtle); background: rgba(255,255,255,0.02);">
                    <div style="display: flex; justify-content: space-between; font-size: 12px; margin-bottom: 10px;">
                        <span style="color: var(--text-muted);">Enter percentage (must total 100%)</span>
                        <span id="percentRemainingBadge" style="font-weight: 700; color: var(--accent);">Left: 100.00%</span>
                    </div>
                    <c:forEach var="m" items="${group.members}">
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 8px;">
                            <span style="font-size: 13px;">${m.name}</span>
                            <div style="display: flex; align-items: center; gap: 6px;">
                                <input type="number" name="percent_${m.id}" class="percent-input" step="0.01" min="0" max="100" placeholder="0"
                                       style="width: 95px; padding: 7px 10px; text-align: right;" oninput="recalcSplitStatus()">
                                <span style="font-size: 12px; color: var(--text-muted);">%</span>
                            </div>
                        </div>
                    </c:forEach>
                </div>

                <button type="submit" id="saveExpenseBtn" class="btn-primary" style="width: 100%; text-align: center;">Save &amp; Split Expense</button>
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

    <!-- Settlement History / Audit Log -->
    <div class="glass-card" style="max-width: 100%; margin-top: 28px; padding: 26px 28px;">
        <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; margin-bottom: 14px;">
            <div>
                <span class="brand-badge">Audit Trail</span>
                <h2 style="margin-bottom: 0;">Settlement History</h2>
            </div>
            <span style="font-size: 13px; color: var(--text-muted);">
                ${fn:length(settlements)} ${fn:length(settlements) == 1 ? 'Payment Recorded' : 'Payments Recorded'}
            </span>
        </div>

        <c:choose>
            <c:when test="${empty settlements}">
                <p class="subtitle" style="margin-bottom: 0;">No settlements recorded yet. Click <strong>Settle Up</strong> on any pending balance above to log a verified payment.</p>
            </c:when>
            <c:otherwise>
                <div class="expense-list">
                    <c:forEach var="st" items="${settlements}">
                        <div class="settlement-row">
                            <div class="settlement-flow" style="flex-wrap: wrap;">
                                <span class="pill">
                                    <span class="avatar-dot">${fn:substring(st.fromUser.name, 0, 1)}</span>
                                    <strong>${st.fromUser.name}</strong>
                                </span>
                                <span class="flow-arrow">paid &rarr;</span>
                                <span class="pill">
                                    <span class="avatar-dot">${fn:substring(st.toUser.name, 0, 1)}</span>
                                    <strong>${st.toUser.name}</strong>
                                </span>
                                <span style="font-size: 12px; color: var(--text-muted); margin-left: 6px;">
                                    on ${fn:replace(fn:substring(st.settledAt, 0, 16), 'T', ' ')}
                                </span>
                            </div>

                            <div style="display: flex; align-items: center; gap: 10px;">
                                <span class="expense-cat-tag" style="background: rgba(34, 197, 94, 0.14); color: #22c55e; border-color: rgba(34, 197, 94, 0.3);">
                                    &#10003; Cleared
                                </span>
                                <span class="settlement-amount" style="color: #22c55e;">
                                    &#8377;<fmt:formatNumber value="${st.amount}" type="number" minFractionDigits="2" maxFractionDigits="2"/>
                                </span>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<!-- Floating Glass Toasts -->
<div class="toast-container" id="toastContainer">
    <c:if test="${param.msg == 'expense_added'}">
        <div class="toast">Expense added and split across selected shares.</div>
    </c:if>
    <c:if test="${param.msg == 'settled'}">
        <div class="toast">Payment recorded and balance settled.</div>
    </c:if>
    <c:if test="${param.msg == 'expense_deleted'}">
        <div class="toast">Expense removed from ledger.</div>
    </c:if>
    <c:if test="${param.error == 'split_mismatch'}">
        <div class="toast toast-error">Exact member amounts must equal the total bill amount.</div>
    </c:if>
    <c:if test="${param.error == 'percent_mismatch'}">
        <div class="toast toast-error">Member percentages must add up to exactly 100%.</div>
    </c:if>
    <c:if test="${not empty param.error and param.error != 'split_mismatch' and param.error != 'percent_mismatch'}">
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
    // Auto-dismiss toasts
    setTimeout(() => {
        document.querySelectorAll('.toast').forEach(t => {
            t.style.opacity = '0';
            t.style.transform = 'translateY(10px)';
            setTimeout(() => t.remove(), 400);
        });
    }, 3500);

    // Split mode switcher
    function setSplitMode(mode) {
        document.getElementById('splitTypeInput').value = mode;
        document.getElementById('exactSplitBox').style.display = (mode === 'EXACT') ? 'block' : 'none';
        document.getElementById('percentSplitBox').style.display = (mode === 'PERCENT') ? 'block' : 'none';

        const sub = document.getElementById('splitSubtitle');
        if (mode === 'EXACT') sub.textContent = 'Assign exact rupee amounts to each member.';
        else if (mode === 'PERCENT') sub.textContent = 'Split by custom percentage shares totaling 100%.';
        else sub.textContent = 'Split equally across all ${memberCount} members.';

        document.querySelectorAll('.split-mode-btn').forEach(btn => {
            if (btn.dataset.mode === mode) {
                btn.classList.remove('btn-logout');
                btn.classList.add('btn-sm');
            } else {
                btn.classList.remove('btn-sm');
                btn.classList.add('btn-logout');
            }
        });
        recalcSplitStatus();
    }

    function recalcSplitStatus() {
        const mode = document.getElementById('splitTypeInput').value;
        const total = parseFloat(document.getElementById('expenseTotalInput').value) || 0;

        if (mode === 'EXACT') {
            let sum = 0;
            document.querySelectorAll('.exact-input').forEach(inp => sum += (parseFloat(inp.value) || 0));
            const diff = +(total - sum).toFixed(2);
            const badge = document.getElementById('exactRemainingBadge');
            if (total <= 0) {
                badge.textContent = 'Enter bill amount first';
                badge.style.color = 'var(--text-muted)';
            } else {
                badge.textContent = diff === 0 ? 'Matched ✓' : (diff > 0 ? 'Left: ₹' + diff.toFixed(2) : 'Over by: ₹' + Math.abs(diff).toFixed(2));
                badge.style.color = diff === 0 ? '#22c55e' : 'var(--accent)';
            }
        } else if (mode === 'PERCENT') {
            let sum = 0;
            document.querySelectorAll('.percent-input').forEach(inp => sum += (parseFloat(inp.value) || 0));
            const diff = +(100 - sum).toFixed(2);
            const badge = document.getElementById('percentRemainingBadge');
            badge.textContent = diff === 0 ? 'Matched (100%) ✓' : (diff > 0 ? 'Left: ' + diff.toFixed(2) + '%' : 'Over by: ' + Math.abs(diff).toFixed(2) + '%');
            badge.style.color = diff === 0 ? '#22c55e' : 'var(--accent)';
        }
    }

    // User avatar dropdown
    const menuBtn = document.getElementById('userMenuBtn');
    const dropdown = document.getElementById('userDropdown');
    if (menuBtn && dropdown) {
        menuBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            const isOpen = dropdown.classList.toggle('open');
            menuBtn.setAttribute('aria-expanded', isOpen);
        });
        document.addEventListener('click', () => dropdown.classList.remove('open'));
    }

    // Receipt scanner auto-fill (strictly scoped to #addExpenseForm)
    const receiptInput = document.getElementById('receiptInput');
    const scanStatus = document.getElementById('scanStatus');
    const expenseTitleInput = document.getElementById('expenseTitleInput');
    const expenseTotalInput = document.getElementById('expenseTotalInput');

    if (receiptInput) {
        receiptInput.addEventListener('change', async () => {
            const file = receiptInput.files[0];
            if (!file) return;

            scanStatus.style.display = 'block';
            scanStatus.style.color = 'var(--text-muted)';
            scanStatus.textContent = 'Scanning receipt...';

            const formData = new FormData();
            formData.append('receipt', file);

            try {
                const res = await fetch('${pageContext.request.contextPath}/scan-receipt', {
                    method: 'POST',
                    body: formData
                });
                const data = await res.json();

                if (!res.ok || data.error) {
                    scanStatus.style.color = '#ef4444';
                    scanStatus.textContent = data.error || 'Could not scan receipt.';
                    return;
                }

                if (expenseTitleInput && data.title) {
                    expenseTitleInput.value = data.title;
                }

                if (expenseTotalInput && data.amount != null) {
                    const num = parseFloat(String(data.amount).replace(/[^\d.]/g, ''));
                    if (!isNaN(num) && num > 0) {
                        expenseTotalInput.value = num.toFixed(2);
                        recalcSplitStatus();
                    }
                }

                scanStatus.style.color = '#10B981';
                scanStatus.textContent = data.paidBy
                    ? 'Details extracted! Detected payer: ' + data.paidBy + '. Please review and save.'
                    : 'Details extracted! Select who paid below, review, and save.';
            } catch (err) {
                scanStatus.style.color = '#ef4444';
                scanStatus.textContent = 'Network error while scanning receipt.';
            } finally {
                receiptInput.value = '';
            }
        });
    }
</script>
</body>
</html>