<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login | Expense Ledger</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="auth-wrapper">
    <div class="glass-card">
        <span class="brand-badge">Expense Ledger</span>
        <h2>Welcome Back</h2>
        <p class="subtitle">Sign in to view your groups and ledgers.</p>

        <c:if test="${param.registered == 'true'}">
            <div class="alert alert-success">Account created! Please log in.</div>
        </c:if>
        <c:if test="${param.logout == 'true'}">
            <div class="alert alert-success">You have been logged out.</div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/login" method="post">
            <div class="form-group">
                <label>Email Address</label>
                <input type="email" name="email" placeholder="you@example.com" required>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="Enter your password" required>
            </div>
            <button type="submit" class="btn-primary">Sign In</button>
        </form>

        <div class="footer-link">
            New here? <a href="${pageContext.request.contextPath}/register">Create an account</a>
        </div>
    </div>
</div>
</body>
</html>