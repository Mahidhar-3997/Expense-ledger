<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Register | Expense Ledger</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="auth-wrapper">
    <div class="glass-card">
        <span class="brand-badge">Expense Ledger</span>
        <h2>Create Account</h2>
        <p class="subtitle">Track shared expenses and settle balances cleanly.</p>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-group">
                <label>Full Name</label>
                <input type="text" name="name" placeholder="Enter your name" required>
            </div>
            <div class="form-group">
                <label>Email Address</label>
                <input type="email" name="email" placeholder="you@example.com" required>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Create a password" required>
                <small style="color: var(--text-muted); font-size: 12px; display: block; margin-top: 5px;">
				    Min 8 chars: 1 uppercase, 1 lowercase, 1 number &amp; 1 special symbol (@$!%*?&amp;)
				</small>
            </div>
            <button type="submit" class="btn-primary">Create Account</button>
        </form>

        <div class="footer-link">
            Already have an account? <a href="${pageContext.request.contextPath}/login">Log in</a>
        </div>
    </div>
</div>
</body>
</html>