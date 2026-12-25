<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Profile | ExpenseLedger</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=6">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body class="auth-page">
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/dashboard" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <a href="${pageContext.request.contextPath}/dashboard" class="btn-logout">&larr; Dashboard</a>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<div class="auth-wrapper">
    <div class="glass-card">
        <span class="brand-badge">Account Settings</span>
        <h2>My Profile</h2>
        <p class="subtitle">Manage your display name, UPI ID, and account preferences.</p>

        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/profile" method="post">
            <div class="form-group">
                <label for="name">Display Name</label>
                <input type="text" id="name" name="name" value="${sessionScope.loggedInUser.name}" required>
            </div>
            <div class="form-group">
                <label for="upiId">UPI ID (Optional — for receiving settlements)</label>
                <input type="text" id="upiId" name="upiId"
                       value="${sessionScope.loggedInUser.upiId}"
                       placeholder="e.g., mahidhar@okhdfcbank">
            </div>
            <div class="form-group">
                <label>Email Address</label>
                <input type="email" value="${sessionScope.loggedInUser.email}" disabled style="opacity: 0.7; cursor: not-allowed;">
            </div>
            <div class="form-group">
                <label>Sign-In Method</label>
                <input type="text" value="${sessionScope.loggedInUser.authProvider}" disabled style="opacity: 0.7; cursor: not-allowed;">
            </div>
            <button type="submit" class="btn-primary">Save Changes</button>
        </form>

        <div style="margin-top: 24px; padding-top: 18px; border-top: 1px solid var(--surface-subtle-border);">
            <p style="font-size: 13px; font-weight: 700; color: #ef4444; margin-bottom: 6px;">Danger Zone</p>
            <p style="font-size: 12.5px; color: var(--text-muted); margin-bottom: 12px;">
                Permanently remove your account from ExpenseLedger. This action cannot be undone.
            </p>
            <form action="${pageContext.request.contextPath}/delete-account" method="post"
                  onsubmit="return confirm('Are you sure you want to permanently delete your account? This cannot be undone.');">
                <button type="submit" class="btn-primary" style="background: #b91c1c;">Delete My Account</button>
            </form>
        </div>
    </div>
</div>
</body>
</html>