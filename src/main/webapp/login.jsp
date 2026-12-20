<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.ledger.util.OAuthConfig" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login | Expense Ledger</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://accounts.google.com/gsi/client" async defer></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body class="auth-page">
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
            <div style="text-align: right; margin: -6px 0 14px;">
			    <a href="${pageContext.request.contextPath}/forgot-password" style="font-size: 13px; color: var(--accent);">Forgot password?</a>
			</div>
            <button type="submit" class="btn-primary">Sign In</button>
        </form>
        <div class="oauth-divider"><span>OR</span></div>

		<div id="g_id_onload"
		     data-client_id="<%= OAuthConfig.getGoogleClientId() %>"
		     data-context="signin"
		     data-ux_mode="popup"
		     data-login_uri="http://localhost:8081${pageContext.request.contextPath}/google-auth"
		     data-auto_prompt="false">
		</div>
		
		<div class="google-btn-wrapper">
		    <div class="g_id_signin"
		         data-type="standard"
		         data-shape="rectangular"
		         data-theme="filled_black"
		         data-text="continue_with"
		         data-size="large"
		         data-logo_alignment="left"
		         data-width="358">
		    </div>
		</div>

        <div class="footer-link">
            New here? <a href="${pageContext.request.contextPath}/register">Create an account</a>
        </div>
    </div>
</div>
</body>
</html>