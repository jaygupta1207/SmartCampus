<%@ page language="java"
         contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>

<%@ page import="java.sql.*" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    // =========================================================
    // SESSION CHECK
    // =========================================================

    jakarta.servlet.http.HttpSession currentSession =
            request.getSession(false);

    if (currentSession == null ||
        currentSession.getAttribute("userId") == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    Long userId =
            (Long) currentSession.getAttribute("userId");

    String name = "";
    String email = "";
    String phone = "";
    String department = "";
    String role = "";
    String createdAt = "";

    // Suspension / account status
    boolean isActive = true;
    boolean isSuspended = false;

    String accountStatus = "Active";
    String suspensionEndDisplay = "";
    String suspensionReason = "";

    // =========================================================
    // LOAD USER DATA
    // =========================================================

    try {

        Connection con =
                DBConnection.getConnection();

        String sql =
                "SELECT name, email, phone, department, role, created_at, " +
                "is_active, suspension_start, suspension_end, " +
                "suspension_until, suspension_reason " +
                "FROM users WHERE id = ?";

        PreparedStatement ps =
                con.prepareStatement(sql);

        ps.setLong(1, userId);

        ResultSet rs =
                ps.executeQuery();

        if (rs.next()) {

            name = rs.getString("name");
            email = rs.getString("email");
            phone = rs.getString("phone");

            department =
                    rs.getString("department");

            role =
                    rs.getString("role");

            createdAt =
                    rs.getString("created_at");

            isActive =
                    rs.getBoolean("is_active");

            Timestamp suspensionStart =
                    rs.getTimestamp("suspension_start");

            Timestamp suspensionEnd =
                    rs.getTimestamp("suspension_end");

            Timestamp suspensionUntil =
                    rs.getTimestamp("suspension_until");

            suspensionReason =
                    rs.getString("suspension_reason");

            // =================================================
            // CHECK SUSPENSION
            // =================================================

            long currentTime =
                    System.currentTimeMillis();

            // Primary suspension period
            if (suspensionStart != null &&
                suspensionEnd != null &&
                suspensionStart.getTime() <= currentTime &&
                suspensionEnd.getTime() > currentTime) {

                isSuspended = true;

                java.text.SimpleDateFormat dateFormat =
                        new java.text.SimpleDateFormat(
                                "dd MMM yyyy, hh:mm a");

                suspensionEndDisplay =
                        dateFormat.format(suspensionEnd);

            }

            // Fallback suspension_until
            else if (suspensionUntil != null &&
                     suspensionUntil.getTime() > currentTime) {

                isSuspended = true;

                java.text.SimpleDateFormat dateFormat =
                        new java.text.SimpleDateFormat(
                                "dd MMM yyyy, hh:mm a");

                suspensionEndDisplay =
                        dateFormat.format(suspensionUntil);

            }

            // =================================================
            // EXPIRED SUSPENSION
            // =================================================

            else if (
                (suspensionEnd != null &&
                 suspensionEnd.getTime() <= currentTime)

                ||

                (suspensionUntil != null &&
                 suspensionUntil.getTime() <= currentTime)
            ) {

                PreparedStatement clearSuspensionPs = null;

                try {

                    clearSuspensionPs =
                            con.prepareStatement(
                                "UPDATE users SET " +
                                "suspension_start=NULL, " +
                                "suspension_end=NULL, " +
                                "suspension_until=NULL, " +
                                "suspension_reason=NULL " +
                                "WHERE id=?"
                            );

                    clearSuspensionPs.setLong(1, userId);

                    clearSuspensionPs.executeUpdate();

                } finally {

                    if (clearSuspensionPs != null) {

                        try {
                            clearSuspensionPs.close();
                        } catch (Exception ignored) {}
                    }
                }

                isSuspended = false;
            }

            // =================================================
            // FINAL ACCOUNT STATUS
            // =================================================

            if (isSuspended) {

                accountStatus = "Suspended";

            } else if (!isActive) {

                accountStatus = "Inactive";

            } else {

                accountStatus = "Active";
            }
        }

        rs.close();
        ps.close();
        con.close();

    } catch (Exception e) {

        e.printStackTrace();
    }


    // =========================================================
    // DASHBOARD PAGE
    // =========================================================

    String dashboardPage =
            "studentDashboard.jsp";

    if ("FACULTY".equals(role)) {

        dashboardPage =
                "facultyDashboard.jsp";

    } else if ("MANAGEMENT".equals(role)) {

        dashboardPage =
                "managementDashboard.jsp";

    } else if ("ADMIN".equals(role)) {

        dashboardPage =
                "adminDashboard.jsp";
    }


    // =========================================================
    // FIRST LETTER
    // =========================================================

    String firstLetter = "U";

    if (name != null &&
        !name.trim().isEmpty()) {

        firstLetter =
                name.trim()
                    .substring(0, 1)
                    .toUpperCase();
    }


    boolean isAdmin =
            "ADMIN".equals(role);
%>


<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        My Profile - SmartCampus
    </title>


    <style>

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;

            font-family:
                Arial,
                Helvetica,
                sans-serif;
        }


        body {

            background: #f4f6fb;

            color: #111827;

            min-height: 100vh;
        }


        /* =====================================================
           ADMIN SIDEBAR
           ===================================================== */

        .admin-sidebar {

            position: fixed;

            left: 0;
            top: 0;

            width: 280px;
            height: 100vh;

            background: #111827;

            color: white;

            padding: 30px 20px;

            z-index: 1000;

            display: flex;

            flex-direction: column;
        }


        .admin-sidebar .logo {

            font-size: 28px;

            font-weight: 700;

            margin-left: 30px;

            margin-bottom: 40px;

            white-space: nowrap;
        }


        .admin-sidebar .logo span {

            color: #60a5fa;
        }


        .admin-user {

            background: #1f2937;

            border-radius: 14px;

            padding: 16px;

            margin-bottom: 28px;
        }


        .admin-user h3 {

            font-size: 17px;

            margin-bottom: 6px;
        }


        .admin-user p {

            color: #94a3b8;

            font-size: 13px;
        }


        .admin-menu {

            list-style: none;

            padding: 0;

            margin: 0;

            display: flex;

            flex-direction: column;

            gap: 8px;

            flex: 1;
        }


        .admin-menu li {

            width: 100%;
        }


        .admin-menu a {

            display: block;

            width: 100%;

            color: #f8fafc;

            text-decoration: none;

            padding: 14px 18px;

            border-radius: 10px;

            font-size: 16px;

            font-weight: 500;

            transition: 0.2s;
        }


        .admin-menu a:hover {

            background: #1e293b;
        }


        .admin-menu a.active {

            background: #2563eb;

            color: white;
        }


        .admin-menu .admin-logout {

            margin-top: auto;

            padding-top: 10px;
        }


        .admin-menu .admin-logout a {

            background: #ef4444;

            color: white;

            text-align: center;

            padding: 14px 18px;

            font-size: 16px;

            border-radius: 10px;
        }


        .admin-menu .admin-logout a:hover {

            background: #dc2626;
        }


        .admin-main {

            margin-left: 280px;

            padding: 40px 45px;

            min-height: 100vh;
        }


        .admin-topbar {

            display: flex;

            justify-content: space-between;

            align-items: center;

            margin-bottom: 30px;
        }


        .admin-topbar h1 {

            font-size: 34px;

            color: #111827;
        }


        .admin-badge {

            background: #dbeafe;

            color: #2563eb;

            padding: 12px 22px;

            border-radius: 30px;

            font-size: 15px;

            font-weight: 700;
        }


        /* =====================================================
           USER SIDEBAR
           ===================================================== */

        .user-sidebar {

            position: fixed;

            left: 0;
            top: 0;

            width: 300px;
            height: 100vh;

            background:
                linear-gradient(
                    180deg,
                    #4f46e5 0%,
                    #7c3aed 100%
                );

            color: white;

            padding: 35px 25px;

            z-index: 1000;
        }


        .user-sidebar .logo {

            font-size: 34px;

            font-weight: 700;

            text-align: left;

            margin-left: 20px;

            margin-bottom: 65px;

            white-space: nowrap;
        }


        .user-sidebar .logo span {

            color: #c4b5fd;
        }


        .user-menu {

            list-style: none;

            padding: 0;

            margin: 0;

            display: flex;

            flex-direction: column;

            gap: 10px;
        }


        .user-menu li {

            width: 100%;
        }


        .user-menu a {

            display: block;

            width: 100%;

            color: white;

            text-decoration: none;

            padding: 15px 22px;

            border-radius: 14px;

            font-size: 18px;

            font-weight: 500;

            transition: 0.25s ease;
        }


        .user-menu a:hover {

            background:
                rgba(255,255,255,0.12);
        }


        .user-menu a.active {

            background:
                rgba(255,255,255,0.20);

            color: white;

            box-shadow:
                0 5px 15px rgba(0,0,0,0.08);
        }


        .user-main {

            margin-left: 300px;

            padding: 40px 50px;

            min-height: 100vh;
        }


        .user-topbar {

            display: flex;

            justify-content: space-between;

            align-items: center;

            margin-bottom: 30px;
        }


        .user-topbar h1 {

            font-size: 34px;

            font-weight: 700;

            color: #111827;
        }


        .user-profile {

            background: white;

            padding: 15px 22px;

            border-radius: 14px;

            box-shadow:
                0 5px 20px rgba(0,0,0,0.08);

            font-size: 16px;

            min-width: 180px;
        }


        /* =====================================================
           PROFILE HEADER
           ===================================================== */

        .user-profile-header {

            background:
                linear-gradient(
                    120deg,
                    #4f46e5,
                    #7c3aed
                );

            color: white;

            padding: 35px;

            border-radius: 20px;

            margin-bottom: 30px;

            display: flex;

            align-items: center;

            gap: 25px;

            box-shadow:
                0 10px 30px rgba(79,70,229,0.20);
        }


        .user-avatar {

            width: 105px;

            height: 105px;

            background: white;

            color: #4f46e5;

            border-radius: 50%;

            display: flex;

            align-items: center;

            justify-content: center;

            font-size: 45px;

            font-weight: 700;

            flex-shrink: 0;
        }


        .user-profile-header h2 {

            font-size: 30px;

            margin-bottom: 8px;
        }


        .user-profile-header p {

            font-size: 17px;

            opacity: 0.9;

            margin-bottom: 12px;
        }


        .user-role {

            display: inline-block;

            background:
                rgba(255,255,255,0.20);

            padding: 7px 16px;

            border-radius: 20px;

            font-size: 14px;

            font-weight: 700;
        }


        /* =====================================================
           CARDS
           ===================================================== */

        .user-card {

            background: white;

            padding: 28px;

            border-radius: 18px;

            margin-bottom: 25px;

            box-shadow:
                0 5px 20px rgba(0,0,0,0.07);
        }


        .user-card h2 {

            font-size: 24px;

            margin-bottom: 22px;

            color: #111827;
        }


        /* =====================================================
           INFO GRID
           ===================================================== */

        .info-grid {

            display: grid;

            grid-template-columns:
                repeat(2, 1fr);

            gap: 18px;
        }


        .info-box {

            background: #f8fafc;

            border: 1px solid #e5e7eb;

            padding: 20px;

            border-radius: 14px;
        }


        .info-label {

            color: #6b7280;

            font-size: 14px;

            margin-bottom: 8px;
        }


        .info-value {

            font-size: 17px;

            font-weight: 700;

            color: #222;

            word-break: break-word;
        }


        /* =====================================================
           ACCOUNT
           ===================================================== */

        .account-row {

            display: flex;

            justify-content: space-between;

            align-items: center;

            padding: 17px 0;

            border-bottom:
                1px solid #eee;
        }


        .account-row:last-child {

            border-bottom: none;
        }


        .account-label {

            color: #777;

            font-size: 16px;
        }


        .account-value {

            font-weight: 700;

            font-size: 16px;

            text-align: right;
        }


        /* =====================================================
           STATUS
           ===================================================== */

        .status {

            display: flex;

            align-items: center;

            justify-content: flex-end;

            gap: 8px;

            color: #16a34a;
        }


        .status-dot {

            width: 9px;

            height: 9px;

            border-radius: 50%;

            background: #22c55e;
        }


        .status.active {

            color: #16a34a;
        }


        .status.suspended {

            color: #dc2626;
        }


        .status.inactive {

            color: #d97706;
        }


        .status-dot.active {

            background: #22c55e;
        }


        .status-dot.suspended {

            background: #ef4444;
        }


        .status-dot.inactive {

            background: #f59e0b;
        }


        .status-details {

            margin-top: 6px;

            font-size: 13px;

            color: #6b7280;

            text-align: right;
        }


        /* =====================================================
           ACTIONS
           ===================================================== */

        .actions {

            display: grid;

            grid-template-columns:
                repeat(2, 1fr);

            gap: 20px;
        }


        .action-btn {

            display: block;

            text-align: center;

            text-decoration: none;

            padding: 17px;

            border-radius: 12px;

            font-size: 17px;

            font-weight: 700;

            transition: 0.2s;
        }


        .edit-btn {

            background: #4f46e5;

            color: white;
        }


        .password-btn {

            background: #f1f5f9;

            color: #334155;
        }


        .action-btn:hover {

            transform: translateY(-3px);

            box-shadow:
                0 8px 20px rgba(0,0,0,0.10);
        }


        /* =====================================================
           RESPONSIVE
           ===================================================== */

        @media(max-width: 900px) {

            .info-grid {

                grid-template-columns: 1fr;
            }


            .actions {

                grid-template-columns: 1fr;
            }


            .user-sidebar,
            .admin-sidebar {

                width: 230px;
            }


            .user-main {

                margin-left: 230px;
            }


            .admin-main {

                margin-left: 230px;
            }
        }


        @media(max-width: 650px) {

            .user-sidebar,
            .admin-sidebar {

                position: relative;

                width: 100%;

                height: auto;
            }


            .user-main,
            .admin-main {

                margin-left: 0;

                padding: 20px;
            }


            .user-topbar,
            .admin-topbar {

                flex-direction: column;

                align-items: flex-start;

                gap: 15px;
            }


            .user-profile-header {

                flex-direction: column;

                text-align: center;
            }
        }

    </style>

</head>


<body>


<% if (isAdmin) { %>

<!-- =========================================================
     ADMIN PROFILE
     ========================================================= -->

<div class="admin-sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <div class="admin-user">

        <h3>
            System Administrator
        </h3>

        <p>
            System Administrator
        </p>

    </div>


    <ul class="admin-menu">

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
            <a href="profile.jsp"
               class="active">
                👤 My Profile
            </a>
        </li>


        <li class="admin-logout">

            <a href="logout">
                🚪 Logout
            </a>

        </li>

    </ul>

</div>


<div class="admin-main">

    <div class="admin-topbar">

        <h1>
            My Profile
        </h1>

        <div class="admin-badge">
            👤 ADMINISTRATOR
        </div>

    </div>


    <!-- PROFILE HEADER -->

    <div class="user-profile-header">

        <div class="user-avatar">
            <%= firstLetter %>
        </div>

        <div>

            <h2>
                <%= name %>
            </h2>

            <p>
                SmartCampus ADMIN Account
            </p>

            <span class="user-role">
                👤 ADMIN
            </span>

        </div>

    </div>


    <!-- PERSONAL INFORMATION -->

    <div class="user-card">

        <h2>
            👤 Personal Information
        </h2>

        <div class="info-grid">

            <div class="info-box">

                <div class="info-label">
                    Full Name
                </div>

                <div class="info-value">
                    <%= name %>
                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Email Address
                </div>

                <div class="info-value">
                    <%= email %>
                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Phone Number
                </div>

                <div class="info-value">

                    <%= (phone == null ||
                         phone.isEmpty())
                            ? "Not Provided"
                            : phone %>

                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Department
                </div>

                <div class="info-value">

                    <%= (department == null ||
                         department.isEmpty())
                            ? "Not Assigned"
                            : department %>

                </div>

            </div>

        </div>

    </div>


    <!-- ACCOUNT INFORMATION -->

    <div class="user-card">

        <h2>
            🔐 Account Information
        </h2>


        <div class="account-row">

            <div class="account-label">
                Account Role
            </div>

            <div class="account-value">
                <%= role %>
            </div>

        </div>


        <div class="account-row">

            <div class="account-label">
                Account Status
            </div>

            <div class="account-value">

                <%
                    String statusClassAdmin = "active";

                    if ("Suspended".equals(accountStatus)) {

                        statusClassAdmin =
                                "suspended";

                    } else if ("Inactive".equals(accountStatus)) {

                        statusClassAdmin =
                                "inactive";
                    }
                %>

                <span class="status <%= statusClassAdmin %>">

                    <span class="status-dot <%= statusClassAdmin %>">
                    </span>

                    <%= accountStatus %>

                </span>


                <% if ("Suspended".equals(accountStatus)) { %>

                    <div class="status-details">

                        ⏰ Suspended until:

                        <strong>
                            <%= suspensionEndDisplay %>
                        </strong>

                    </div>

                <% } %>

            </div>

        </div>


        <% if ("Suspended".equals(accountStatus)) { %>

        <div class="account-row">

            <div class="account-label">
                Suspension Reason
            </div>

            <div class="account-value">

                <%= (suspensionReason == null ||
                     suspensionReason.trim().isEmpty())
                        ? "Not specified"
                        : suspensionReason %>

            </div>

        </div>

        <% } %>


        <div class="account-row">

            <div class="account-label">
                Member Since
            </div>

            <div class="account-value">
                <%= createdAt %>
            </div>

        </div>

    </div>


    <!-- ACCOUNT ACTIONS -->

    <div class="user-card">

        <h2>
            ⚙️ Account Actions
        </h2>

        <div class="actions">

            <a href="editProfile.jsp"
               class="action-btn edit-btn">

                ✏️ Edit Profile

            </a>


            <a href="changePassword.jsp"
               class="action-btn password-btn">

                🔒 Change Password

            </a>

        </div>

    </div>

</div>


<% } else { %>


<!-- =========================================================
     STUDENT / FACULTY / MANAGEMENT
     ========================================================= -->

<div class="user-sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <ul class="user-menu">


        <% if ("MANAGEMENT".equals(role)) { %>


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
            <a href="rejectedManagement.jsp">
                ❌ Rejected Complaints
            </a>
        </li>


        <% } else { %>


        <li>

            <a href="<%= dashboardPage %>">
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

            <a href="updates.jsp">
                🔔 Complaint Updates
            </a>

        </li>


        <% } %>


        <li>

            <a href="profile.jsp"
               class="active">

                👤 My Profile

            </a>

        </li>


        <li>

            <a href="logout">

                🚪 Logout

            </a>

        </li>


    </ul>

</div>


<!-- =========================================================
     USER MAIN
     ========================================================= -->

<div class="user-main">


    <div class="user-topbar">

        <h1>
            My Profile
        </h1>

        <div class="user-profile">

            👤 <%= name %>

        </div>

    </div>


    <!-- PROFILE HEADER -->

    <div class="user-profile-header">

        <div class="user-avatar">

            <%= firstLetter %>

        </div>


        <div>

            <h2>
                <%= name %>
            </h2>

            <p>
                SmartCampus <%= role %> Account
            </p>


            <span class="user-role">

                👤 <%= role %>

            </span>

        </div>

    </div>


    <!-- PERSONAL INFORMATION -->

    <div class="user-card">

        <h2>
            👤 Personal Information
        </h2>


        <div class="info-grid">


            <div class="info-box">

                <div class="info-label">
                    Full Name
                </div>

                <div class="info-value">
                    <%= name %>
                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Email Address
                </div>

                <div class="info-value">
                    <%= email %>
                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Phone Number
                </div>

                <div class="info-value">

                    <%= (phone == null ||
                         phone.isEmpty())
                            ? "Not Provided"
                            : phone %>

                </div>

            </div>


            <div class="info-box">

                <div class="info-label">
                    Department
                </div>

                <div class="info-value">

                    <%= (department == null ||
                         department.isEmpty())
                            ? "Not Assigned"
                            : department %>

                </div>

            </div>


        </div>

    </div>


    <!-- ACCOUNT INFORMATION -->

    <div class="user-card">

        <h2>
            🔐 Account Information
        </h2>


        <div class="account-row">

            <div class="account-label">
                Account Role
            </div>

            <div class="account-value">
                <%= role %>
            </div>

        </div>


        <div class="account-row">

            <div class="account-label">
                Account Status
            </div>

            <div class="account-value">


                <%
                    String statusClassUser = "active";

                    if ("Suspended".equals(accountStatus)) {

                        statusClassUser =
                                "suspended";

                    } else if ("Inactive".equals(accountStatus)) {

                        statusClassUser =
                                "inactive";
                    }
                %>


                <span class="status <%= statusClassUser %>">

                    <span class="status-dot <%= statusClassUser %>">
                    </span>

                    <%= accountStatus %>

                </span>


                <% if ("Suspended".equals(accountStatus)) { %>

                    <div class="status-details">

                        ⏰ Suspended until:

                        <strong>
                            <%= suspensionEndDisplay %>
                        </strong>

                    </div>

                <% } %>


            </div>

        </div>


        <% if ("Suspended".equals(accountStatus)) { %>

        <div class="account-row">

            <div class="account-label">
                Suspension Reason
            </div>

            <div class="account-value">

                <%= (suspensionReason == null ||
                     suspensionReason.trim().isEmpty())
                        ? "Not specified"
                        : suspensionReason %>

            </div>

        </div>

        <% } %>


        <div class="account-row">

            <div class="account-label">
                Member Since
            </div>

            <div class="account-value">

                <%= createdAt %>

            </div>

        </div>


    </div>


    <!-- ACCOUNT ACTIONS -->

    <div class="user-card">

        <h2>
            ⚙️ Account Actions
        </h2>


        <div class="actions">


            <a href="editProfile.jsp"
               class="action-btn edit-btn">

                ✏️ Edit Profile

            </a>


            <a href="changePassword.jsp"
               class="action-btn password-btn">

                🔒 Change Password

            </a>


        </div>

    </div>


</div>


<% } %>


</body>

</html>