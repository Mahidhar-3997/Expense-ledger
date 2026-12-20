<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reset Password | ExpenseLedger</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=6">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body class="auth-page">
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <a href="${pageContext.request.contextPath}/login" class="btn-logout">&larr; Sign In</a>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<div class="auth-wrapper">
    <div class="glass-card">
        <span class="brand-badge">Password Recovery</span>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <!-- STEP 1: Enter Email -->
        <c:if test="${empty sessionScope.resetStep or sessionScope.resetStep eq 'email'}">
            <h2>Reset Password</h2>
            <p class="subtitle">Enter your registered email and we'll send a 6-digit verification code.</p>
            <form action="${pageContext.request.contextPath}/forgot-password" method="post">
                <input type="hidden" name="action" value="send-otp">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" placeholder="you@example.com" required autofocus>
                </div>
                <button type="submit" class="btn-primary">Send Verification Code</button>
            </form>
        </c:if>

        <!-- STEP 2: Enter 6-Digit OTP -->
        <c:if test="${sessionScope.resetStep eq 'otp'}">
            <h2>Verify Your Email</h2>
            <p class="subtitle">
                We sent a 6-digit code to <strong>${sessionScope.resetEmail}</strong>. It expires in 5 minutes.
            </p>
            <span style="display: block; font-size: 12px; color: var(--text-muted); margin-top: 6px; margin-bottom: 14px;">
                Didn't see it? Check your Spam or Junk folder.
            </span>
            <form id="otpForm" action="${pageContext.request.contextPath}/forgot-password" method="post">
                <input type="hidden" name="action" value="verify-otp">
                <input type="hidden" id="otpHidden" name="otp">
                <div class="form-group">
                    <label>6-Digit OTP</label>
                    <div class="otp-inputs">
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required autofocus>
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required>
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required>
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required>
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required>
                        <input type="text" class="otp-box" maxlength="1" inputmode="numeric" pattern="\d" required>
                    </div>
                </div>
                <button type="submit" class="btn-primary">Verify Code</button>
            </form>
        </c:if>

        <!-- STEP 3: New Password -->
        <c:if test="${sessionScope.resetStep eq 'reset'}">
            <h2>Create New Password</h2>
            <p class="subtitle">Set a strong password for <strong>${sessionScope.resetEmail}</strong>.</p>
            <form action="${pageContext.request.contextPath}/forgot-password" method="post">
                <input type="hidden" name="action" value="reset-password">
                <div class="form-group">
                    <label for="password">New Password</label>
                    <input type="password" id="password" name="password" placeholder="Min 8 chars, upper, lower, digit, symbol" required autofocus>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm New Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Re-enter new password" required>
                </div>
                <button type="submit" class="btn-primary">Update Password</button>
            </form>
        </c:if>
    </div>
</div>

<script>
    const boxes = document.querySelectorAll('.otp-box');
    const hiddenOtp = document.getElementById('otpHidden');
    const form = document.getElementById('otpForm');

    if (boxes.length && hiddenOtp && form) {
        boxes.forEach((box, idx) => {
            box.addEventListener('input', () => {
                box.value = box.value.replace(/\D/g, '').slice(0, 1);
                if (box.value && idx < boxes.length - 1) boxes[idx + 1].focus();
            });
            box.addEventListener('keydown', (e) => {
                if (e.key === 'Backspace' && !box.value && idx > 0) boxes[idx - 1].focus();
            });
            box.addEventListener('paste', (e) => {
                e.preventDefault();
                const pasted = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g, '').slice(0, 6);
                pasted.split('').forEach((char, i) => { if (boxes[i]) boxes[i].value = char; });
                boxes[Math.min(pasted.length, boxes.length - 1)].focus();
            });
        });
        form.addEventListener('submit', () => {
            hiddenOtp.value = Array.from(boxes).map(b => b.value).join('');
        });
    }
</script>
</body>
</html>