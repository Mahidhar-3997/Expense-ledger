<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login"/>
</c:if>
<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">
    <title>Dashboard | ExpenseLedger</title>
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

<!-- Compute Dashboard KPI Metrics in JSTL -->
<c:set var="groupCount" value="${fn:length(groups)}" />
<c:set var="totalSeats" value="0" />
<c:forEach var="grp" items="${groups}">
    <c:set var="totalSeats" value="${totalSeats + fn:length(grp.members)}" />
</c:forEach>

<div class="dashboard-container">
    <!-- Executive Header -->
    <div class="dashboard-header">
        <div>
            <span class="brand-badge" style="margin-bottom: 6px;">Workspace Overview</span>
            <h1>Shared Expense Ledgers</h1>
        </div>
    </div>

    <!-- 3-Card KPI Overview Strip -->
    <div class="kpi-strip">
        <div class="kpi-card">
            <span class="kpi-label">Active Groups</span>
            <span class="kpi-value">${groupCount}</span>
            <span class="kpi-sub">Shared expense ledgers</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Total Memberships</span>
            <span class="kpi-value accent">${totalSeats}</span>
            <span class="kpi-sub">Across all active groups</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Precision Engine</span>
            <span class="kpi-value">INR &bull; 0.01</span>
            <span class="kpi-sub">Exact paise remainder splitting</span>
        </div>
    </div>

    <div class="grid-layout">
        <!-- Left Column: Create Group Form -->
        <div class="glass-card" style="max-width: 100%; padding: 28px;">
            <span class="brand-badge">New Group</span>
            <h2>Create Group</h2>
            <p class="subtitle">Start a shared ledger for trips, rent, or outings.</p>

            <form action="${pageContext.request.contextPath}/create-group" method="post">
                <div class="form-group">
                    <label>Group Name</label>
                    <input type="text" name="name" placeholder="e.g., Goa Trip, Flat 302" required>
                </div>
                <div class="form-group">
                    <label>Description (Optional)</label>
                    <input type="text" name="description" placeholder="Weekend expenses">
                </div>
                <button type="submit" class="btn-primary" style="width: 100%; text-align: center;">+ Create Ledger</button>
            </form>
        </div>

        <!-- Right Column: Active Groups -->
        <div>
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 16px;">
                <h2 style="margin-bottom: 0;">Your Groups</h2>
                <span style="font-size: 13px; color: var(--text-muted);">${groupCount} ${groupCount == 1 ? 'Ledger' : 'Ledgers'}</span>
            </div>

            <c:choose>
                <c:when test="${empty groups}">
                    <div class="empty-state-card">
                        <h3>No Active Ledgers Yet</h3>
                        <p class="subtitle" style="margin-bottom: 0;">Create your first shared group on the left to start splitting expenses.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="groups-grid">
                        <c:forEach var="g" items="${groups}">
                            <div class="group-card">
                                <div>
                                    <div class="group-card-header">
                                        <div class="group-title">${g.name}</div>
                                        <span class="member-count-tag">${fn:length(g.members)} ${fn:length(g.members) == 1 ? 'Member' : 'Members'}</span>
                                    </div>
                                    <div class="group-desc">${empty g.description ? 'Shared expense ledger' : g.description}</div>

                                    <div class="member-pills">
                                        <c:forEach var="m" items="${g.members}">
                                            <span class="pill">
                                                <span class="avatar-dot">${fn:substring(m.name, 0, 1)}</span>
                                                ${m.name}
                                            </span>
                                        </c:forEach>
                                    </div>
                                </div>

                                <div>
                                    <a href="${pageContext.request.contextPath}/group?id=${g.id}" class="btn-open-ledger">
                                        Open Ledger &rarr;
                                    </a>

                                    <div class="card-invite-footer">
                                        <form class="inline-form" style="margin-top: 0;" action="${pageContext.request.contextPath}/add-member" method="post">
                                            <input type="hidden" name="groupId" value="${g.id}">
                                            <input type="email" name="memberEmail" placeholder="Invite by registered email" required>
                                            <button type="submit" class="btn-sm">+ Add</button>
                                        </form>
                                    </div>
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
    <c:if test="${param.msg == 'group_created'}">
        <div class="toast">New group ledger created.</div>
    </c:if>
    <c:if test="${param.msg == 'member_added'}">
        <div class="toast">Member added to group.</div>
    </c:if>
    <c:if test="${param.msg == 'group_deleted'}">
        <div class="toast">Group ledger deleted.</div>
    </c:if>
    <c:if test="${param.error == 'user_not_found'}">
        <div class="toast toast-error">No registered user found with that email.</div>
    </c:if>
    <c:if test="${param.error == 'already_member'}">
        <div class="toast toast-error">That user is already in this group.</div>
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
    // Auto-dismiss floating toasts after 3.5 seconds
    setTimeout(() => {
        document.querySelectorAll('.toast').forEach(t => {
            t.style.opacity = '0';
            t.style.transform = 'translateY(10px)';
            setTimeout(() => t.remove(), 400);
        });
    }, 3500);
</script>
<script>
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
</script>
</body>
</html>