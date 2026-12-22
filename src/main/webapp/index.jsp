<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${not empty sessionScope.loggedInUser}">
    <c:redirect url="/dashboard"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>ExpenseLedger | Split Group Bills Cleanly</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=7">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>

    <div class="nav-right">
        <div class="nav-links">
            <a href="${pageContext.request.contextPath}/about.jsp" class="nav-link">About</a>
            <a href="${pageContext.request.contextPath}/features.jsp" class="nav-link">Features</a>
            <a href="${pageContext.request.contextPath}/workflow.jsp" class="nav-link">Workflow</a>
        </div>

        <a href="https://github.com/Mahidhar-3997/Expense-ledger" target="_blank" rel="noopener"
           class="nav-icon-link" title="View on GitHub" aria-label="GitHub Repository">
            <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.019 10.019 0 0022 12.017C22 6.484 17.522 2 12 2z"/>
            </svg>
        </a>

        <a href="${pageContext.request.contextPath}/login" class="btn-logout">Sign In</a>
        <a href="${pageContext.request.contextPath}/register" class="btn-sm" style="text-decoration: none;">Get Started</a>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<div class="hero-section">
    <div class="liquid-aura"></div>
    <span class="brand-badge">Shared Expense Tracker</span>
    <h1 class="hero-title mask-reveal delay-1">Track group expenses and settle with ease.</h1>
    <p class="hero-subtitle mask-reveal delay-2">
        Built for trips, flatmates, and shared budgets—log expenses in seconds and eliminate messy back-and-forth settlements.
    </p>

    <div class="hero-actions">
        <a href="${pageContext.request.contextPath}/register" class="btn-primary" style="width: auto; padding: 13px 28px; text-decoration: none;">
            Create Free Account
        </a>
        <a href="${pageContext.request.contextPath}/login" class="btn-secondary">
            Sign In to Dashboard
        </a>
    </div>

    <div class="features-grid">
        <div class="group-card mask-reveal delay-2">
            <div class="group-title">1. Shared Groups</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Create dedicated ledgers for trips, flatmates, or outings and add members by email.
            </div>
        </div>
        <div class="group-card mask-reveal delay-3">
            <div class="group-title">2. Exact Splitting</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Every expense splits cleanly down to the paisa so no rupee is ever lost or miscalculated.
            </div>
        </div>
        <div class="group-card mask-reveal delay-4">
            <div class="group-title">3. Smart Settle Up</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Net balances automatically simplify overlapping debts into a one-click settlement.
            </div>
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
            <a href="${pageContext.request.contextPath}/about.jsp">About</a>
            <a href="${pageContext.request.contextPath}/features.jsp">Features</a>
            <a href="${pageContext.request.contextPath}/workflow.jsp">Workflow</a>
            <a href="https://mail.google.com/mail/?view=cm&to=maddasanimahidhar@gmail.com&su=ExpenseLedger%20Support" target="_blank" rel="noopener">Support</a>
        </div>
    </div>
</footer>
</body>
</html>