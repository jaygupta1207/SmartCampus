<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="java.time.LocalDateTime"%>
<%@ page import="java.time.format.DateTimeFormatter"%>
<%@ page import="com.smartcampus.dao.DBConnection"%>

<%
    // =========================================================
    // ADMIN SESSION CHECK
    // =========================================================

    String userRole =
            (String) session.getAttribute("userRole");

    String userName =
            (String) session.getAttribute("userName");

    if (userRole == null ||
        !"ADMIN".equals(userRole)) {

        response.sendRedirect("login.jsp");
        return;
    }


    // =========================================================
    // AUTO ACTIVATE EXPIRED SUSPENSIONS
    // =========================================================

    Connection expiryCon = null;
    PreparedStatement expiryPs = null;

    try {

        expiryCon = DBConnection.getConnection();

        String expirySql =
            "UPDATE users " +
            "SET is_active = TRUE, " +
            "suspension_start = NULL, " +
            "suspension_end = NULL, " +
            "suspension_reason = NULL " +
            "WHERE is_active = FALSE " +
            "AND suspension_end IS NOT NULL " +
            "AND suspension_end <= NOW() " +
            "AND deleted_at IS NULL";

        expiryPs =
                expiryCon.prepareStatement(expirySql);

        expiryPs.executeUpdate();

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (expiryPs != null) {
                expiryPs.close();
            }
        } catch (Exception ignored) {}

        try {
            if (expiryCon != null) {
                expiryCon.close();
            }
        } catch (Exception ignored) {}
    }


    // =========================================================
    // SEARCH + FILTER
    // =========================================================

    String search =
            request.getParameter("search");

    String roleFilter =
            request.getParameter("role");

    if (search == null) {
        search = "";
    }

    if (roleFilter == null) {
        roleFilter = "";
    }


    // =========================================================
    // USER COUNTS
    // =========================================================

    int totalUsers = 0;
    int totalStudents = 0;
    int totalFaculty = 0;
    int totalManagement = 0;
    int totalAdmins = 0;

    Connection countCon = null;
    PreparedStatement countPs = null;
    ResultSet countRs = null;

    try {

        countCon =
                DBConnection.getConnection();

        String countSql =
            "SELECT " +
            "COUNT(*) AS total, " +
            "SUM(role='STUDENT') AS students, " +
            "SUM(role='FACULTY') AS faculty, " +
            "SUM(role='MANAGEMENT') AS management, " +
            "SUM(role='ADMIN') AS admins " +
            "FROM users " +
            "WHERE deleted_at IS NULL";

        countPs =
                countCon.prepareStatement(countSql);

        countRs =
                countPs.executeQuery();

        if (countRs.next()) {

            totalUsers =
                    countRs.getInt("total");

            totalStudents =
                    countRs.getInt("students");

            totalFaculty =
                    countRs.getInt("faculty");

            totalManagement =
                    countRs.getInt("management");

            totalAdmins =
                    countRs.getInt("admins");
        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (countRs != null) {
                countRs.close();
            }
        } catch (Exception ignored) {}

        try {
            if (countPs != null) {
                countPs.close();
            }
        } catch (Exception ignored) {}

        try {
            if (countCon != null) {
                countCon.close();
            }
        } catch (Exception ignored) {}
    }
%>


<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Manage Users | SmartCampus</title>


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

            background: #f4f7fb;

            color: #1f2937;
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

            padding: 25px 18px;

            z-index: 1000;
        }


        .logo {

            font-size: 24px;

            font-weight: bold;

            text-align: center;

            margin-bottom: 35px;
        }


        .logo span {

            color: #60a5fa;
        }


        .admin-info {

            background: #1f2937;

            padding: 15px;

            border-radius: 12px;

            margin-bottom: 25px;
        }


        .admin-info h3 {

            font-size: 15px;

            margin-bottom: 5px;
        }


        .admin-info p {

            font-size: 12px;

            color: #9ca3af;
        }


        .menu a {

            display: block;

            text-decoration: none;

            color: #d1d5db;

            padding: 13px 15px;

            margin-bottom: 7px;

            border-radius: 9px;

            font-size: 14px;

            transition: 0.2s;
        }


        .menu a:hover,
        .menu a.active {

            background: #2563eb;

            color: white;
        }


        .logout {

            position: absolute;

            bottom: 25px;

            left: 18px;
            right: 18px;
        }


        .logout a {

            display: block;

            text-align: center;

            background: #dc2626;

            color: white;

            padding: 12px;

            border-radius: 9px;

            text-decoration: none;
        }


        /* ================= MAIN ================= */

        .main {

            margin-left: 280px;

            padding: 35px 40px;

            min-height: 100vh;
        }


        /* ================= HEADER ================= */

        .header {

            display: flex;

            justify-content: space-between;

            align-items: center;

            margin-bottom: 30px;
        }


        .header h1 {

            font-size: 28px;
        }


        .header p {

            color: #6b7280;

            margin-top: 6px;
        }


        .admin-badge {

            background: #dbeafe;

            color: #1d4ed8;

            padding: 10px 16px;

            border-radius: 20px;

            font-size: 13px;

            font-weight: bold;
        }


        /* ================= SUMMARY ================= */

        .summary {

            display: grid;

            grid-template-columns:
                repeat(5, 1fr);

            gap: 15px;

            margin-bottom: 30px;
        }


        .summary-card {

            background: white;

            padding: 20px;

            border-radius: 14px;

            box-shadow:
                0 4px 15px rgba(0,0,0,0.05);
        }


        .summary-card h2 {

            font-size: 26px;

            margin-bottom: 6px;
        }


        .summary-card p {

            color: #6b7280;

            font-size: 13px;
        }


        /* ================= FILTER ================= */

        .filter-box {

            background: white;

            padding: 20px;

            border-radius: 14px;

            box-shadow:
                0 4px 15px rgba(0,0,0,0.05);

            margin-bottom: 25px;
        }


        .filter-form {

            display: flex;

            gap: 12px;

            align-items: center;
        }


        .search-input,
        .role-select {

            padding: 12px 14px;

            border: 1px solid #d1d5db;

            border-radius: 8px;

            font-size: 14px;

            outline: none;
        }


        .search-input {

            flex: 1;
        }


        .search-input:focus,
        .role-select:focus {

            border-color: #2563eb;
        }


        .filter-btn {

            border: none;

            background: #2563eb;

            color: white;

            padding: 12px 20px;

            border-radius: 8px;

            cursor: pointer;

            font-size: 14px;
        }


        .clear-btn {

            text-decoration: none;

            background: #e5e7eb;

            color: #374151;

            padding: 12px 18px;

            border-radius: 8px;

            font-size: 14px;
        }


        /* ================= TABLE ================= */

        .table-box {

            background: white;

            border-radius: 14px;

            box-shadow:
                0 4px 15px rgba(0,0,0,0.05);

            overflow: hidden;
        }


        .table-header {

            padding: 20px;

            border-bottom:
                1px solid #e5e7eb;
        }


        .table-header h2 {

            font-size: 19px;
        }


        .table-wrapper {

            overflow-x: auto;
        }


        table {

            width: 100%;

            border-collapse: collapse;

            min-width: 1500px;
        }


        th {

            background: #f8fafc;

            color: #6b7280;

            font-size: 12px;

            text-transform: uppercase;

            padding: 15px;

            text-align: left;

            white-space: nowrap;
        }


        td {

            padding: 15px;

            border-top:
                1px solid #f0f0f0;

            font-size: 13px;

            vertical-align: top;
        }


        tr:hover {

            background: #f8fafc;
        }


        /* ================= BADGES ================= */

        .role-badge {

            padding: 6px 10px;

            border-radius: 15px;

            font-size: 11px;

            font-weight: bold;

            display: inline-block;
        }


        .student {

            background: #dbeafe;

            color: #1d4ed8;
        }


        .faculty {

            background: #fef3c7;

            color: #92400e;
        }


        .management {

            background: #dcfce7;

            color: #166534;
        }


        .admin {

            background: #ede9fe;

            color: #6d28d9;
        }


        .verified {

            color: #15803d;

            font-weight: bold;
        }


        .not-verified {

            color: #dc2626;

            font-weight: bold;
        }


        .active-status {

            color: #15803d;

            font-weight: bold;
        }


        .inactive-status {

            color: #dc2626;

            font-weight: bold;
        }


        .suspended-status {

            color: #d97706;

            font-weight: bold;
        }


        .suspension-info {

            margin-top: 5px;

            color: #6b7280;

            font-size: 11px;
        }


        /* ================= ACTIONS ================= */

        .action-buttons {

            display: flex;

            gap: 7px;

            flex-wrap: wrap;
        }


        .action-btn {

            border: none;

            padding: 8px 12px;

            border-radius: 7px;

            font-size: 12px;

            cursor: pointer;

            text-decoration: none;

            display: inline-block;

            white-space: nowrap;
        }


        .suspend-btn {

            background: #f59e0b;

            color: white;
        }


        .suspend-btn:hover {

            background: #d97706;
        }


        .activate-btn {

            background: #16a34a;

            color: white;
        }


        .activate-btn:hover {

            background: #15803d;
        }


        .delete-btn {

            background: #dc2626;

            color: white;
        }


        .delete-btn:hover {

            background: #b91c1c;
        }


        .disabled-btn {

            background: #e5e7eb;

            color: #9ca3af;

            cursor: not-allowed;
        }


        /* ================= EMPTY ================= */

        .empty {

            text-align: center;

            padding: 40px;

            color: #6b7280;
        }


        /* ================= MODAL ================= */

        .modal {

            display: none;

            position: fixed;

            z-index: 5000;

            left: 0;
            top: 0;

            width: 100%;
            height: 100%;

            background:
                rgba(0,0,0,0.55);

            align-items: center;

            justify-content: center;
        }


        .modal-box {

            background: white;

            width: 450px;

            max-width: 92%;

            border-radius: 16px;

            padding: 25px;

            box-shadow:
                0 15px 40px rgba(0,0,0,0.25);
        }


        .modal-header {

            display: flex;

            justify-content: space-between;

            align-items: center;

            margin-bottom: 20px;
        }


        .modal-header h2 {

            font-size: 22px;
        }


        .close-btn {

            border: none;

            background: transparent;

            font-size: 28px;

            cursor: pointer;

            color: #6b7280;
        }


        .form-group {

            margin-bottom: 17px;
        }


        .form-group label {

            display: block;

            font-size: 13px;

            font-weight: bold;

            margin-bottom: 7px;
        }


        .form-group input,
        .form-group select,
        .form-group textarea {

            width: 100%;

            padding: 11px 12px;

            border: 1px solid #d1d5db;

            border-radius: 8px;

            font-size: 14px;

            outline: none;
        }


        .form-group textarea {

            resize: vertical;

            min-height: 80px;
        }


        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {

            border-color: #2563eb;
        }


        .modal-actions {

            display: flex;

            justify-content: flex-end;

            gap: 10px;

            margin-top: 20px;
        }


        .cancel-btn {

            border: none;

            background: #e5e7eb;

            color: #374151;

            padding: 11px 18px;

            border-radius: 8px;

            cursor: pointer;
        }


        .confirm-btn {

            border: none;

            background: #f59e0b;

            color: white;

            padding: 11px 18px;

            border-radius: 8px;

            cursor: pointer;

            font-weight: bold;
        }


        /* ================= RESPONSIVE ================= */

        @media(max-width: 1100px) {

            .summary {

                grid-template-columns:
                    repeat(3, 1fr);
            }
        }


        @media(max-width: 700px) {

            .sidebar {

                position: relative;

                width: 100%;

                height: auto;
            }


            .main {

                margin-left: 0;

                padding: 25px;
            }


            .summary {

                grid-template-columns:
                    repeat(2, 1fr);
            }


            .filter-form {

                flex-wrap: wrap;
            }


            .search-input {

                min-width: 100%;
            }


            .logout {

                position: static;

                margin-top: 20px;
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


    <div class="admin-info">

        <h3>
            <%= userName %>
        </h3>

        <p>
            System Administrator
        </p>

    </div>


    <div class="menu">

        <a href="adminDashboard.jsp">
            🏠 Dashboard
        </a>


        <a href="adminUsers.jsp"
           class="active">

            👥 Manage Users

        </a>


        <a href="adminComplaints.jsp">

            📋 All Complaints

        </a>


        <!-- BIN LINK -->

        <a href="adminBin.jsp">

            🗑️ Recycle Bin

        </a>


        <a href="profile.jsp">

            👤 My Profile

        </a>

    </div>


    <div class="logout">

        <a href="logout">

            🚪 Logout

        </a>

    </div>

</div>


<!-- ================= MAIN ================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">

        <div>

            <h1>
                Manage Users
            </h1>

            <p>
                View and monitor all registered SmartCampus users.
            </p>

        </div>


        <div class="admin-badge">

            ADMINISTRATOR

        </div>

    </div>


    <!-- ================= SUMMARY ================= -->

    <div class="summary">


        <div class="summary-card">

            <h2>
                <%= totalUsers %>
            </h2>

            <p>
                Total Users
            </p>

        </div>


        <div class="summary-card">

            <h2>
                <%= totalStudents %>
            </h2>

            <p>
                Students
            </p>

        </div>


        <div class="summary-card">

            <h2>
                <%= totalFaculty %>
            </h2>

            <p>
                Faculty
            </p>

        </div>


        <div class="summary-card">

            <h2>
                <%= totalManagement %>
            </h2>

            <p>
                Management
            </p>

        </div>


        <div class="summary-card">

            <h2>
                <%= totalAdmins %>
            </h2>

            <p>
                Administrators
            </p>

        </div>

    </div>


    <!-- ================= FILTER ================= -->

    <div class="filter-box">

        <form
            method="get"
            action="adminUsers.jsp"
            class="filter-form">


            <input
                type="text"
                name="search"
                class="search-input"
                placeholder="Search by name or email..."
                value="<%= search %>">


            <select
                name="role"
                class="role-select">


                <option value="">
                    All Roles
                </option>


                <option
                    value="STUDENT"
                    <%= "STUDENT".equals(roleFilter)
                        ? "selected" : "" %>>

                    Student

                </option>


                <option
                    value="FACULTY"
                    <%= "FACULTY".equals(roleFilter)
                        ? "selected" : "" %>>

                    Faculty

                </option>


                <option
                    value="MANAGEMENT"
                    <%= "MANAGEMENT".equals(roleFilter)
                        ? "selected" : "" %>>

                    Management

                </option>


                <option
                    value="ADMIN"
                    <%= "ADMIN".equals(roleFilter)
                        ? "selected" : "" %>>

                    Admin

                </option>

            </select>


            <button
                type="submit"
                class="filter-btn">

                🔍 Search

            </button>


            <a
                href="adminUsers.jsp"
                class="clear-btn">

                Clear

            </a>

        </form>

    </div>


    <!-- ================= USER TABLE ================= -->

    <div class="table-box">


        <div class="table-header">

            <h2>
                Registered Users
            </h2>

        </div>


        <div class="table-wrapper">


            <table>


                <thead>

                    <tr>

                        <th>ID</th>

                        <th>Name</th>

                        <th>Email</th>

                        <th>Role</th>

                        <th>Department</th>

                        <th>Phone</th>

                        <th>Email Status</th>

                        <th>Account Status</th>

                        <th>Created</th>

                        <th>Action</th>

                    </tr>

                </thead>


                <tbody>

<%

    Connection con = null;

    PreparedStatement ps = null;

    ResultSet rs = null;

    boolean hasUsers = false;


    try {

        con = DBConnection.getConnection();


        StringBuilder sql =
            new StringBuilder(

                "SELECT id, name, email, role, " +
                "department, phone, email_verified, " +
                "is_active, created_at, " +
                "suspension_start, " +
                "suspension_end, " +
                "suspension_reason " +
                "FROM users " +
                "WHERE deleted_at IS NULL"
            );


        if (!search.trim().isEmpty()) {

            sql.append(
                " AND (name LIKE ? OR email LIKE ?)"
            );

        }


        if (!roleFilter.trim().isEmpty()) {

            sql.append(
                " AND role = ?"
            );

        }


        sql.append(
            " ORDER BY created_at DESC"
        );


        ps =
            con.prepareStatement(
                sql.toString()
            );


        int parameterIndex = 1;


        if (!search.trim().isEmpty()) {

            String searchValue =
                "%" + search.trim() + "%";


            ps.setString(
                parameterIndex++,
                searchValue
            );


            ps.setString(
                parameterIndex++,
                searchValue
            );

        }


        if (!roleFilter.trim().isEmpty()) {

            ps.setString(
                parameterIndex++,
                roleFilter
            );

        }


        rs =
            ps.executeQuery();


        DateTimeFormatter displayFormatter =
            DateTimeFormatter.ofPattern(
                "dd-MM-yyyy HH:mm"
            );


        while (rs.next()) {

            hasUsers = true;


            long id =
                rs.getLong("id");


            String name =
                rs.getString("name");


            String email =
                rs.getString("email");


            String role =
                rs.getString("role");


            String department =
                rs.getString("department");


            String phone =
                rs.getString("phone");


            boolean emailVerified =
                rs.getBoolean("email_verified");


            boolean accountActive =
                rs.getBoolean("is_active");


            String createdAt =
                rs.getString("created_at");


            java.sql.Timestamp suspensionStart =
                rs.getTimestamp("suspension_start");


            java.sql.Timestamp suspensionEnd =
                rs.getTimestamp("suspension_end");


            String suspensionReason =
                rs.getString("suspension_reason");


            String roleClass =
                "student";


            if ("FACULTY".equals(role)) {

                roleClass =
                    "faculty";

            } else if ("MANAGEMENT".equals(role)) {

                roleClass =
                    "management";

            } else if ("ADMIN".equals(role)) {

                roleClass =
                    "admin";

            }


            boolean currentlySuspended =
                !accountActive &&
                suspensionEnd != null &&
                suspensionEnd.getTime()
                    > System.currentTimeMillis();

%>


                    <tr>


                        <td>

                            #<%= id %>

                        </td>


                        <td>

                            <strong>

                                <%= name %>

                            </strong>

                        </td>


                        <td>

                            <%= email %>

                        </td>


                        <td>

                            <span
                                class="role-badge <%= roleClass %>">

                                <%= role %>

                            </span>

                        </td>


                        <td>

                            <%= department == null
                                ? "-"
                                : department %>

                        </td>


                        <td>

                            <%= phone == null
                                ? "-"
                                : phone %>

                        </td>


                        <td>

<%

    if (emailVerified) {

%>

                            <span class="verified">

                                ✓ Verified

                            </span>

<%

    } else {

%>

                            <span class="not-verified">

                                ✗ Not Verified

                            </span>

<%

    }

%>

                        </td>


                        <td>

<%

    if (currentlySuspended) {

%>

                            <span class="suspended-status">

                                ● Suspended

                            </span>


<%

        if (suspensionEnd != null) {

%>

                            <div class="suspension-info">

                                Until:

                                <%= suspensionEnd
                                    .toLocalDateTime()
                                    .format(displayFormatter) %>

                            </div>

<%

        }


        if (suspensionReason != null &&
            !suspensionReason.trim().isEmpty()) {

%>

                            <div class="suspension-info">

                                Reason:

                                <%= suspensionReason %>

                            </div>

<%

        }

    } else if (accountActive) {

%>

                            <span class="active-status">

                                ● Active

                            </span>

<%

    } else {

%>

                            <span class="inactive-status">

                                ● Inactive

                            </span>

<%

    }

%>

                        </td>


                        <td>

                            <%= createdAt %>

                        </td>


                        <td>


                            <div class="action-buttons">


<%

    if ("ADMIN".equals(role)) {

%>

                                <span
                                    class="action-btn disabled-btn">

                                    Protected

                                </span>

<%

    } else {

%>


<%
        if (currentlySuspended) {
%>

                                <form
                                    method="post"
                                    action="suspendUser"
                                    style="display:inline;">

                                    <input
                                        type="hidden"
                                        name="action"
                                        value="activate">

                                    <input
                                        type="hidden"
                                        name="userId"
                                        value="<%= id %>">

                                    <button
                                        type="submit"
                                        class="action-btn activate-btn"
                                        onclick="return confirm('Activate this user?');">

                                        ✅ Activate

                                    </button>

                                </form>

<%
        } else {
%>

                                <button
                                    type="button"
                                    class="action-btn suspend-btn"
                                    onclick="openSuspendModal(
                                        '<%= id %>',
                                        '<%= name.replace("'", "\\'") %>'
                                    );">

                                    ⏸ Suspend

                                </button>

<%
        }
%>


                                <!-- DELETE / MOVE TO BIN -->

                                <form
                                    method="post"
                                    action="deleteUser"
                                    style="display:inline;"
                                    onsubmit="return confirm(
                                        'Move <%= name.replace("'", "\\'") %> to Recycle Bin?'
                                    );">


                                    <input
                                        type="hidden"
                                        name="userId"
                                        value="<%= id %>">


                                    <button
                                        type="submit"
                                        class="action-btn delete-btn">

                                        🗑️ Delete

                                    </button>

                                </form>


<%
    }

%>

                            </div>


                        </td>


                    </tr>


<%

        }


        if (!hasUsers) {

%>


                    <tr>

                        <td
                            colspan="10"
                            class="empty">

                            No users found.

                        </td>

                    </tr>


<%

        }


    } catch (Exception e) {

        e.printStackTrace();

%>


                    <tr>

                        <td
                            colspan="10"
                            class="empty">

                            ❌ Unable to load users.

                        </td>

                    </tr>


<%

    } finally {


        try {

            if (rs != null) {
                rs.close();
            }

        } catch (Exception ignored) {}


        try {

            if (ps != null) {
                ps.close();
            }

        } catch (Exception ignored) {}


        try {

            if (con != null) {
                con.close();
            }

        } catch (Exception ignored) {}

    }

%>


                </tbody>

            </table>


        </div>

    </div>


</div>


<!-- =========================================================
     SUSPEND MODAL
     ========================================================= -->

<div
    id="suspendModal"
    class="modal">


    <div class="modal-box">


        <div class="modal-header">

            <h2>
                Suspend User
            </h2>


            <button
                type="button"
                class="close-btn"
                onclick="closeSuspendModal()">

                &times;

            </button>

        </div>


        <form
            method="post"
            action="suspendUser">


            <input
                type="hidden"
                name="action"
                value="suspend">


            <input
                type="hidden"
                name="userId"
                id="suspendUserId">


            <div class="form-group">

                <label>
                    User
                </label>


                <input
                    type="text"
                    id="suspendUserName"
                    readonly>

            </div>


            <div class="form-group">

                <label>
                    Suspension Duration
                </label>


                <select
                    id="durationType"
                    onchange="setDuration();">


                    <option value="DAY">

                        1 Day

                    </option>


                    <option value="WEEK">

                        1 Week

                    </option>


                    <option value="CUSTOM">

                        Custom

                    </option>

                </select>

            </div>


            <div class="form-group">

                <label>
                    Start Date & Time
                </label>


                <input
                    type="datetime-local"
                    name="startDate"
                    id="startDate"
                    required>

            </div>


            <div class="form-group">

                <label>
                    End Date & Time
                </label>


                <input
                    type="datetime-local"
                    name="endDate"
                    id="endDate"
                    required>

            </div>


            <div class="form-group">

                <label>
                    Reason
                </label>


                <textarea
                    name="reason"
                    maxlength="255"
                    placeholder="Enter suspension reason..."></textarea>

            </div>


            <div class="modal-actions">


                <button
                    type="button"
                    class="cancel-btn"
                    onclick="closeSuspendModal()">

                    Cancel

                </button>


                <button
                    type="submit"
                    class="confirm-btn">

                    Suspend User

                </button>

            </div>


        </form>


    </div>

</div>


<script>


    function formatDateTimeLocal(date) {

        const year =
            date.getFullYear();


        const month =
            String(date.getMonth() + 1)
                .padStart(2, '0');


        const day =
            String(date.getDate())
                .padStart(2, '0');


        const hours =
            String(date.getHours())
                .padStart(2, '0');


        const minutes =
            String(date.getMinutes())
                .padStart(2, '0');


        return year + "-" +
               month + "-" +
               day + "T" +
               hours + ":" +
               minutes;
    }



    function openSuspendModal(userId, userName) {

        document.getElementById(
            "suspendUserId"
        ).value = userId;


        document.getElementById(
            "suspendUserName"
        ).value = userName;


        const now =
            new Date();


        document.getElementById(
            "startDate"
        ).value =
            formatDateTimeLocal(now);


        document.getElementById(
            "durationType"
        ).value = "DAY";


        setDuration();


        document.getElementById(
            "suspendModal"
        ).style.display = "flex";
    }



    function closeSuspendModal() {

        document.getElementById(
            "suspendModal"
        ).style.display = "none";
    }



    function setDuration() {

        const type =
            document.getElementById(
                "durationType"
            ).value;


        const startInput =
            document.getElementById(
                "startDate"
            );


        const endInput =
            document.getElementById(
                "endDate"
            );


        if (!startInput.value) {
            return;
        }


        const start =
            new Date(
                startInput.value
            );


        if (type === "CUSTOM") {

            endInput.disabled = false;

            return;
        }


        endInput.disabled = false;


        const end =
            new Date(start);


        if (type === "DAY") {

            end.setDate(
                end.getDate() + 1
            );

        } else if (type === "WEEK") {

            end.setDate(
                end.getDate() + 7
            );
        }


        endInput.value =
            formatDateTimeLocal(end);
    }



    document.getElementById(
        "startDate"
    ).addEventListener(
        "change",
        function() {

            if (
                document.getElementById(
                    "durationType"
                ).value !== "CUSTOM"
            ) {

                setDuration();
            }

        }
    );



    window.onclick =
        function(event) {

            const modal =
                document.getElementById(
                    "suspendModal"
                );


            if (event.target === modal) {

                closeSuspendModal();

            }

        };


</script>


</body>

</html>