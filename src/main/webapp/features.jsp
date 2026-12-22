<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Features | ExpenseLedger</title>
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
            <a href="${pageContext.request.contextPath}/features.jsp" class="nav-link active">Features</a>
            <a href="${pageContext.request.contextPath}/workflow.jsp" class="nav-link">Workflow</a>
        </div>

        <a href="https://github.com/Mahidhar-3997/Expense-ledger" target="_blank" rel="noopener"
           class="nav-icon-link" title="View on GitHub" aria-label="GitHub Repository">
            <svg width="19" height="19" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.484 2 12.017c0 4.425 2.865 8.18 6.839 9.504.5.092.682-.217.682-.483 0-.237-.008-.868-.013-1.703-2.782.605-3.369-1.343-3.369-1.343-.454-1.158-1.11-1.466-1.11-1.466-.908-.62.069-.608.069-.608 1.003.07 1.53 1.032 1.53 1.032.892 1.53 2.341 1.088 2.91.832.092-.647.35-1.088.636-1.338-2.22-.253-4.555-1.113-4.555-4.951 0-1.093.39-1.988 1.029-2.688-.103-.253-.446-1.272.098-2.65 0 0 .84-.27 2.75 1.026A9.564 9.564 0 0112 6.844c.85.004 1.705.115 2.504.337 1.909-1.296 2.747-1.027 2.747-1.027.546 1.379.202 2.398.1 2.651.64.7 1.028 1.595 1.028 2.688 0 3.848-2.339 4.695-4.566 4.943.359.309.678.92.678 1.855 0 1.338-.012 2.419-.012 2.747 0 .268.18.58.688.482A10.019 10.019 0 0022 12.017C22 6.484 17.522 2 12 2z"/>
            </svg>
        </a>

        <c:choose>
            <c:when test="${not empty sessionScope.loggedInUser}">
                <a href="${pageContext.request.contextPath}/dashboard" class="btn-sm" style="text-decoration: none;">Dashboard</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login" class="btn-logout">Sign In</a>
                <a href="${pageContext.request.contextPath}/register" class="btn-sm" style="text-decoration: none;">Get Started</a>
            </c:otherwise>
        </c:choose>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<div class="hero-section" style="max-width: 1000px; margin-top: 52px;">
    <div class="liquid-aura"></div>
    <span class="brand-badge">Platform Features</span>
    <h1 class="hero-title mask-reveal delay-1" style="font-size: 38px;">Everything you need to manage group money cleanly.</h1>
    <p class="hero-subtitle mask-reveal delay-2">
        From multi-mode bill splitting to instant settlement logs and spreadsheet exports, every tool is built to keep group finances clear.
    </p>

    <div class="features-grid" style="margin-bottom: 36px;">
        <div class="group-card mask-reveal delay-1">
            <div class="group-title">1. Dedicated Group Ledgers</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Create separate spaces for trips, flatmates, or events. Invite members by email and keep each group's expenses completely isolated.
            </div>
        </div>
        <div class="group-card mask-reveal delay-2">
            <div class="group-title">2. Flexible Split Modes</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Split bills equally among selected participants, assign exact rupee amounts per person, or divide costs by custom percentages.
            </div>
        </div>
        <div class="group-card mask-reveal delay-3">
            <div class="group-title">3. Smart Debt Simplification</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Automatically nets out circular debts across the group so everyone settles up using the fewest possible peer-to-peer payments.
            </div>
        </div>
        <div class="group-card mask-reveal delay-2">
            <div class="group-title">4. Category &amp; Member Analytics</div>
            <div class="group-desc" style="margin-bottom: 0;">
                See where group money goes across Food, Travel, Stay, Utilities, and Shopping alongside each member's total spend contribution.
            </div>
        </div>
        <div class="group-card mask-reveal delay-3">
            <div class="group-title">5. Settlement Audit Trail</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Every time someone clicks Settle Up, a permanent timestamped payment receipt is logged in the group history so nothing is disputed later.
            </div>
        </div>
        <div class="group-card mask-reveal delay-4">
            <div class="group-title">6. One-Click CSV Export</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Download a complete CSV report containing every group expense, individual share breakdown, and cleared settlement record anytime.
            </div>
        </div>
    </div>

    <div class="hero-actions" style="margin-bottom: 20px;">
        <a href="${pageContext.request.contextPath}/workflow.jsp" class="btn-primary" style="padding: 13px 26px;">
            See How Workflow Works &rarr;
        </a>
        <a href="${pageContext.request.contextPath}/register" class="btn-secondary">
            Get Started Free
        </a>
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