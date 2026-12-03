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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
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
                Every expense splits cleanly with remainder handling so no rupee or paisa is ever lost.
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
                <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                <a href="https://mail.google.com/mail/?view=cm&to=maddasanimahidhar@gmail.com&su=ExpenseLedger%20Support" target="_blank" rel="noopener">Support</a>
            </div>
        </div>
    </footer>
</body>
</html>