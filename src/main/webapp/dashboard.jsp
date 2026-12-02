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
    <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.5/gsap.min.js"></script>
    <script src="${pageContext.request.contextPath}/js/motion.js"></script>
</head>
<body>
<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="nav-logo">Expense<span>Ledger</span></a>
    <div class="nav-right">
        <span>Hi, <strong>${sessionScope.loggedInUser.name}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
    </div>
</nav>

<div class="dashboard-container">
    <!-- Status Alerts -->
    <c:if test="${param.msg == 'group_created'}">
        <div class="alert alert-success">New group created!</div>
    </c:if>
    <c:if test="${param.msg == 'member_added'}">
        <div class="alert alert-success">Member added to group!</div>
    </c:if>
    <c:if test="${param.msg == 'group_deleted'}">
        <div class="alert alert-success">Group deleted successfully.</div>
    </c:if>
    <c:if test="${param.error == 'user_not_found'}">
        <div class="alert alert-error">No registered user found with that email. Ask them to register first!</div>
    </c:if>
    <c:if test="${param.error == 'already_member'}">
        <div class="alert alert-error">That user is already in this group.</div>
    </c:if>

    <div class="grid-layout">
        <!-- Left Column: Create Group Form -->
        <div class="glass-card" style="max-width: 100%;">
            <span class="brand-badge">New Group</span>
            <h2>Create Group</h2>
            <p class="subtitle">Start a shared ledger for trips, rent, or outings.</p>

            <form action="${pageContext.request.contextPath}/create-group" method="post">
                <div class="form-group">
                    <label>Group Name</label>
                    <input type="text" name="name" placeholder="e.g., Goa Trip, Flat 302" required>
                </div>
                <div class="form-group">
                    <label>Description (Optional)</label>
                    <input type="text" name="description" placeholder="Weekend expenses">
                </div>
                <button type="submit" class="btn-primary">Create Group</button>
            </form>
        </div>

        <!-- Right Column: Active Groups -->
        <div>
            <h2 style="margin-bottom: 16px;">Your Groups</h2>
            <c:choose>
                <c:when test="${empty groups}">
                    <div class="glass-card" style="max-width: 100%;">
                        <p class="subtitle" style="margin-bottom: 0;">You haven't joined or created any groups yet. Create your first group on the left!</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="groups-grid">
                        <c:forEach var="g" items="${groups}">
                            <div class="group-card">
                                <div class="group-title">${g.name}</div>
                                <div class="group-desc">${empty g.description ? 'Shared expense group' : g.description}</div>

                                <div class="member-pills">
                                    <c:forEach var="m" items="${g.members}">
                                        <span class="pill">${m.name}</span>
                                    </c:forEach>
                                </div>
								<div style="margin-bottom: 14px;">
								    <a href="${pageContext.request.contextPath}/group?id=${g.id}" class="btn-sm" style="display: inline-block; text-decoration: none;">
								        Open Ledger &rarr;
								    </a>
								</div>
                                <form class="inline-form" action="${pageContext.request.contextPath}/add-member" method="post">
                                    <input type="hidden" name="groupId" value="${g.id}">
                                    <input type="email" name="memberEmail" placeholder="Friend's registered email" required>
                                    <button type="submit" class="btn-sm">+ Add</button>
                                </form>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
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