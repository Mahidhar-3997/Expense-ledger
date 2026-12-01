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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <div class="nav-logo">ExpenseLedger</div>
    <div class="nav-right">
        <a href="${pageContext.request.contextPath}/login" class="btn-logout">Sign In</a>
        <a href="${pageContext.request.contextPath}/register" class="btn-sm" style="text-decoration: none;">Get Started</a>
    </div>
</nav>

<div class="hero-section">
    <span class="brand-badge">Shared Expense Tracker</span>
    <h1 class="hero-title">Split group bills without the spreadsheet headache.</h1>
    <p class="hero-subtitle">
        Track trip expenses, split every bill down to exact paise using precision decimal math,
        and settle up with minimal transfers.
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
        <div class="group-card">
            <div class="group-title">1. Shared Groups</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Create dedicated ledgers for trips, flatmates, or outings and add members by email.
            </div>
        </div>
        <div class="group-card">
            <div class="group-title">2. Exact Splitting</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Every expense splits cleanly with remainder handling so no rupee or paisa is ever lost.
            </div>
        </div>
        <div class="group-card">
            <div class="group-title">3. Smart Settle Up</div>
            <div class="group-desc" style="margin-bottom: 0;">
                Net balances automatically simplify overlapping debts into a one-click settlement.
            </div>
        </div>
    </div>
</div>
</body>
</html>