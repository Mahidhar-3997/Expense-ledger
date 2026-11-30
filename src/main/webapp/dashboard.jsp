<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty sessionScope.loggedInUser}">
    <c:redirect url="/login"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Dashboard | Expense Ledger</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<nav class="navbar">
    <div class="nav-logo">ExpenseLedger</div>
    <div class="nav-right">
        <span>Hi, <strong>${sessionScope.loggedInUser.name}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
    </div>
</nav>

<div class="dashboard-container">
    <div class="glass-card" style="max-width: 100%;">
        <span class="brand-badge">Phase 1 Complete</span>
        <h2>Welcome, ${sessionScope.loggedInUser.name}</h2>
        <p class="subtitle">Logged in as ${sessionScope.loggedInUser.email}. Ready to build Groups and Expense Splitting.</p>
    </div>
</div>
</body>
</html>