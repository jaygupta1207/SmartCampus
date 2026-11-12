<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<%
    String role = (String) session.getAttribute("userRole");

    if (role == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    role = role.toUpperCase();
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Change Password - SmartCampus</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    background: #f4f6fb;
    color: #111827;
}

/* ================= SIDEBAR ================= */

.sidebar {
    position: fixed;
    left: 0;
    top: 0;
    width: 280px;
    height: 100vh;
    background: #111827;
    color: white;
    padding: 30px 20px;
    display: flex;
    flex-direction: column;
}

.logo {
    font-size: 28px;
    font-weight: 700;
    margin-bottom: 40px;
    padding-left: 10px;
}

.logo span {
    color: #60a5fa;
}

.admin-user {
    background: #1f2937;
    border-radius: 14px;
    padding: 18px;
    margin-bottom: 25px;
}

.admin-user h3 {
    font-size: 17px;
    margin-bottom: 6px;
}

.admin-user p {
    font-size: 13px;
    color: #9ca3af;
}

/* ================= MENU ================= */

.menu {
    list-style: none;
    display: flex;
    flex-direction: column;
    gap: 8px;
}

.menu li {
    margin: 0;
}

.menu a {
    display: block;
    color: white;
    text-decoration: none;
    padding: 14px 18px;
    border-radius: 10px;
    font-size: 16px;
    transition: 0.2s;
}

.menu a:hover {
    background: rgba(255,255,255,0.10);
}

.menu a.active {
    background: #2563eb;
}

.logout {
    margin-top: auto;
}

.logout a {
    background: #ef4444;
}

.logout a:hover {
    background: #dc2626;
}

/* ================= MAIN ================= */

.main {
    margin-left: 280px;
    padding: 40px 50px;
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 35px;
}

.topbar h1 {
    font-size: 30px;
    color: #111827;
}

.profile {
    background: white;
    padding: 12px 20px;
    border-radius: 14px;
    box-shadow: 0 3px 15px rgba(0,0,0,0.06);
    font-weight: 600;
    color: #2563eb;
}

/* ================= CARD ================= */

.card {
    max-width: 850px;
    background: white;
    padding: 40px;
    border-radius: 20px;
    box-shadow: 0 5px 25px rgba(0,0,0,0.08);
}

.card h2 {
    font-size: 25px;
    margin-bottom: 10px;
    color: #111827;
}

.subtitle {
    color: #777;
    margin-bottom: 30px;
    font-size: 16px;
}

/* ================= FORM ================= */

.form-group {
    margin-bottom: 22px;
}

label {
    display: block;
    font-weight: bold;
    margin-bottom: 8px;
}

/* ================= PASSWORD FIELD ================= */

.password-wrapper {
    position: relative;
    width: 100%;
}

.password-wrapper input {
    width: 100%;
    padding: 14px 50px 14px 15px;
    border: 1px solid #d5d9e2;
    border-radius: 10px;
    font-size: 16px;
    outline: none;
}

.password-wrapper input:focus {
    border-color: #4f46e5;
    box-shadow: 0 0 0 3px rgba(79,70,229,0.10);
}

/* ================= EYE BUTTON ================= */

.toggle-password {
    position: absolute;
    right: 14px;
    top: 50%;
    transform: translateY(-50%);
    border: none;
    background: transparent;
    cursor: pointer;
    font-size: 20px;
    padding: 3px;
    color: #6b7280;
}

.toggle-password:hover {
    color: #4f46e5;
}

/* ================= BUTTONS ================= */

.buttons {
    display: flex;
    gap: 15px;
    margin-top: 30px;
}

.save-btn {
    border: none;
    padding: 14px 25px;
    border-radius: 10px;
    background: linear-gradient(90deg, #4f46e5, #7c3aed);
    color: white;
    font-size: 16px;
    font-weight: bold;
    cursor: pointer;
}

.cancel-btn {
    padding: 14px 25px;
    border-radius: 10px;
    background: #eef1f6;
    color: #333;
    text-decoration: none;
    font-weight: bold;
}

.save-btn:hover {
    opacity: 0.9;
}

.cancel-btn:hover {
    background: #e1e5ec;
}

/* ================= SECURITY NOTE ================= */

.security-note {
    margin-top: 25px;
    padding: 18px;
    background: #f0f4ff;
    border-left: 4px solid #4f46e5;
    border-radius: 8px;
    color: #555;
    line-height: 1.5;
}

/* ================= RESPONSIVE ================= */

@media(max-width: 800px) {

    .sidebar {
        width: 220px;
    }

    .main {
        margin-left: 220px;
        padding: 25px;
    }
}

</style>

</head>

<body>

<!-- ================= SIDEBAR ================= -->

<div class="sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>

    <% if (role.equals("ADMIN")) { %>

        <!-- ADMIN -->

        <div class="admin-user">
            <h3>System Administrator</h3>
            <p>System Administrator</p>
        </div>

        <ul class="menu">

            <li>
                <a href="adminDashboard.jsp">
                    🏠 Dashboard
                </a>
            </li>

            <li>
                <a href="adminUsers.jsp">
                    👥 Manage Users
                </a>
            </li>

            <li>
                <a href="adminComplaints.jsp">
                    📋 All Complaints
                </a>
            </li>

            <li>
                <a href="profile.jsp">
                    👤 My Profile
                </a>
            </li>

        </ul>

    <% } else if (role.equals("MANAGEMENT")) { %>

        <!-- MANAGEMENT -->

        <div class="admin-user">
            <h3>Management Team</h3>
            <p>Complaint Management</p>
        </div>

        <ul class="menu">

            <li>
                <a href="managementDashboard.jsp">
                    🏠 Dashboard
                </a>
            </li>

            <li>
                <a href="manageComplaints.jsp">
                    📋 All Complaints
                </a>
            </li>

            <li>
                <a href="pendingManagement.jsp">
                    ⏳ Pending Complaints
                </a>
            </li>

            <li>
                <a href="managementInProgress.jsp">
                    🔄 In Progress
                </a>
            </li>

            <li>
                <a href="resolvedManagement.jsp">
                    ✅ Resolved Complaints
                </a>
            </li>

            <li>
                <a href="profile.jsp">
                    👤 My Profile
                </a>
            </li>

        </ul>

    <% } else if (role.equals("FACULTY")) { %>

        <!-- FACULTY -->

        <ul class="menu">

            <li>
                <a href="facultyDashboard.jsp">
                    🏠 Dashboard
                </a>
            </li>

            <li>
                <a href="complaint.jsp">
                    📝 Register Complaint
                </a>
            </li>

            <li>
                <a href="myComplaints.jsp">
                    📋 My Complaints
                </a>
            </li>

            <li>
                <a href="pendingComplaints.jsp">
                    ⏳ Pending
                </a>
            </li>

            <li>
                <a href="resolvedComplaints.jsp">
                    ✅ Resolved
                </a>
            </li>

            <li>
                <a href="updates.jsp">
                    🔔 Complaint Updates
                </a>
            </li>

            <li>
                <a href="profile.jsp">
                    👤 My Profile
                </a>
            </li>

        </ul>

    <% } else { %>

        <!-- STUDENT -->

        <ul class="menu">

            <li>
                <a href="studentDashboard.jsp">
                    🏠 Dashboard
                </a>
            </li>

            <li>
                <a href="complaint.jsp">
                    📝 Register Complaint
                </a>
            </li>

            <li>
                <a href="myComplaints.jsp">
                    📋 My Complaints
                </a>
            </li>

            <li>
                <a href="pendingComplaints.jsp">
                    ⏳ Pending
                </a>
            </li>

            <li>
                <a href="resolvedComplaints.jsp">
                    ✅ Resolved
                </a>
            </li>

            <li>
                <a href="updates.jsp">
                    🔔 Complaint Updates
                </a>
            </li>

            <li>
                <a href="profile.jsp">
                    👤 My Profile
                </a>
            </li>

        </ul>

    <% } %>

    <!-- LOGOUT -->

    <ul class="menu logout">

        <li>
            <a href="logout">
                🚪 Logout
            </a>
        </li>

    </ul>

</div>


<!-- ================= MAIN CONTENT ================= -->

<div class="main">

    <div class="topbar">

        <h1>Change Password</h1>

        <div class="profile">
            👤 <%= role %>
        </div>

    </div>


    <div class="card">

        <h2>🔐 Update Your Password</h2>

        <p class="subtitle">
            Keep your SmartCampus account secure by using a strong password.
        </p>


        <form action="changePassword" method="post">

            <!-- CURRENT PASSWORD -->

            <div class="form-group">

                <label for="currentPassword">
                    Current Password
                </label>

                <div class="password-wrapper">

                    <input
                        type="password"
                        id="currentPassword"
                        name="currentPassword"
                        placeholder="Enter current password"
                        required>

                    <button
                        type="button"
                        class="toggle-password"
                        onclick="togglePassword('currentPassword', this)"
                        aria-label="Show password">
                        👁️
                    </button>

                </div>

            </div>


            <!-- NEW PASSWORD -->

            <div class="form-group">

                <label for="newPassword">
                    New Password
                </label>

                <div class="password-wrapper">

                    <input
                        type="password"
                        id="newPassword"
                        name="newPassword"
                        placeholder="Enter new password"
                        required>

                    <button
                        type="button"
                        class="toggle-password"
                        onclick="togglePassword('newPassword', this)"
                        aria-label="Show password">
                        👁️
                    </button>

                </div>

            </div>


            <!-- CONFIRM PASSWORD -->

            <div class="form-group">

                <label for="confirmPassword">
                    Confirm New Password
                </label>

                <div class="password-wrapper">

                    <input
                        type="password"
                        id="confirmPassword"
                        name="confirmPassword"
                        placeholder="Confirm new password"
                        required>

                    <button
                        type="button"
                        class="toggle-password"
                        onclick="togglePassword('confirmPassword', this)"
                        aria-label="Show password">
                        👁️
                    </button>

                </div>

            </div>


            <div class="buttons">

                <a href="profile.jsp" class="cancel-btn">
                    Cancel
                </a>

                <button type="submit" class="save-btn">
                    🔒 Change Password
                </button>

            </div>

        </form>


        <div class="security-note">

            <strong>🔐 Security Tip:</strong><br>

            Use a strong password that is difficult for others to guess.
            Do not share your password with anyone.

        </div>

    </div>

</div>


<script>

function togglePassword(inputId, button) {

    const input = document.getElementById(inputId);

    if (input.type === "password") {

        input.type = "text";
        button.textContent = "🙈";
        button.setAttribute("aria-label", "Hide password");

    } else {

        input.type = "password";
        button.textContent = "👁️";
        button.setAttribute("aria-label", "Show password");

    }
}

</script>

</body>
</html>