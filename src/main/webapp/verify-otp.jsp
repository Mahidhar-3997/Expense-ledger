<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${empty sessionScope.pendingEmail}">
    <c:redirect url="/register"/>
</c:if>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Verify Email | ExpenseLedger</title>
    <script>
        document.documentElement.setAttribute('data-theme', localStorage.getItem('el-theme') || 'dark');
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=5">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body class="auth-page">
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <a href="${pageContext.request.contextPath}/register" class="btn-logout">&larr; Back</a>
        <button type="button" id="themeToggleBtn" class="theme-dial-btn" title="Switch Theme" aria-label="Switch Theme">
            <span class="eclipse-core"></span>
        </button>
    </div>
</nav>

<div class="auth-wrapper">
    <div class="glass-card">
        <span class="brand-badge">Email Verification</span>
        <h2>Enter Verification Code</h2>
        <p class="subtitle">
            We sent a 6-digit code to <strong>${sessionScope.pendingEmail}</strong>. It expires in 5 minutes.
        </p>
	<span style="display: block; font-size: 12px; color: var(--text-muted); margin-top: 6px; margin-bottom: 14px;">
	    Didn't see it? Check your Spam or Junk folder.
	</span>
        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form id="otpForm" action="${pageContext.request.contextPath}/verify-otp" method="post">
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
            <button type="submit" class="btn-primary">Verify &amp; Create Account</button>
        </form>

        <div class="footer-link">
            Entered the wrong email? <a href="${pageContext.request.contextPath}/register">Register again</a>
        </div>
    </div>
</div>

<script>
    const boxes = document.querySelectorAll('.otp-box');
    const hiddenOtp = document.getElementById('otpHidden');
    const form = document.getElementById('otpForm');

    boxes.forEach((box, idx) => {
        box.addEventListener('input', () => {
            box.value = box.value.replace(/\D/g, '').slice(0, 1);
            if (box.value && idx < boxes.length - 1) {
                boxes[idx + 1].focus();
            }
        });

        box.addEventListener('keydown', (e) => {
            if (e.key === 'Backspace' && !box.value && idx > 0) {
                boxes[idx - 1].focus();
            }
        });

        box.addEventListener('paste', (e) => {
            e.preventDefault();
            const pasted = (e.clipboardData || window.clipboardData).getData('text').replace(/\D/g, '').slice(0, 6);
            pasted.split('').forEach((char, i) => {
                if (boxes[i]) boxes[i].value = char;
            });
            const nextIndex = Math.min(pasted.length, boxes.length - 1);
            boxes[nextIndex].focus();
        });
    });

    form.addEventListener('submit', () => {
        hiddenOtp.value = Array.from(boxes).map(b => b.value).join('');
    });
</script>
</body>
</html>