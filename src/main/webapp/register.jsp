<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.ledger.util.OAuthConfig" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Register | Expense Ledger</title>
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
        <div class="oauth-divider"><span>OR</span></div>

		<div id="g_id_onload"
		     data-client_id="<%= OAuthConfig.getGoogleClientId() %>"
		     data-context="signup"
		     data-ux_mode="popup"
		     data-login_uri="http://localhost:8081${pageContext.request.contextPath}/google-auth"
		     data-auto_prompt="false">
		</div>
		
		<div class="google-btn-wrapper">
		    <div class="g_id_signin"
		         data-type="standard"
		         data-shape="rectangular"
		         data-theme="filled_black"
		         data-text="signup_with"
		         data-size="large"
		         data-logo_alignment="left"
		         data-width="358">
		    </div>
		</div>

        <div class="footer-link">
            Already have an account? <a href="${pageContext.request.contextPath}/login">Log in</a>
        </div>
    </div>
</div>
</body>
</html>