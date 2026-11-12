<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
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
    // SEARCH + FILTER
    // =========================================================

    String search =
            request.getParameter("search");

    String statusFilter =
            request.getParameter("status");

    String priorityFilter =
            request.getParameter("priority");


    if (search == null) {
        search = "";
    }

    if (statusFilter == null) {
        statusFilter = "";
    }

    if (priorityFilter == null) {
        priorityFilter = "";
    }


    // =========================================================
    // REJECTED VIEW CHECK
    // =========================================================

    boolean rejectedView =
            "REJECTED".equalsIgnoreCase(statusFilter);


    // =========================================================
    // COMPLAINT COUNTS
    // =========================================================

    int totalComplaints = 0;
    int pendingComplaints = 0;
    int inProgressComplaints = 0;
    int resolvedComplaints = 0;
    int rejectedComplaints = 0;


    Connection countCon = null;
    PreparedStatement countPs = null;
    ResultSet countRs = null;


    try {

        countCon =
                DBConnection.getConnection();


        String countSql =
            "SELECT " +
            "COUNT(*) AS total, " +
            "SUM(status='PENDING') AS pending, " +
            "SUM(status='IN_PROGRESS') AS in_progress, " +
            "SUM(status='RESOLVED') AS resolved, " +
            "SUM(status='REJECTED') AS rejected " +
            "FROM complaints";


        countPs =
                countCon.prepareStatement(countSql);

        countRs =
                countPs.executeQuery();


        if (countRs.next()) {

            totalComplaints =
                    countRs.getInt("total");

            pendingComplaints =
                    countRs.getInt("pending");

            inProgressComplaints =
                    countRs.getInt("in_progress");

            resolvedComplaints =
                    countRs.getInt("resolved");

            rejectedComplaints =
                    countRs.getInt("rejected");
        }


    } catch (Exception e) {

        e.printStackTrace();


    } finally {

        try {
            if (countRs != null)
                countRs.close();
        } catch (Exception ignored) {}


        try {
            if (countPs != null)
                countPs.close();
        } catch (Exception ignored) {}


        try {
            if (countCon != null)
                countCon.close();
        } catch (Exception ignored) {}
    }
%>


<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>
        <%= rejectedView
            ? "Rejected Complaints"
            : "All Complaints" %>
        | SmartCampus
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
            background: #f4f7fb;
            color: #1f2937;
            min-height: 100vh;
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
            font-size: 27px;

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
        .filter-select {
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
        .filter-select:focus {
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

            min-width: 1200px;

            border-collapse: collapse;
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

        .status-badge,
        .priority-badge,
        .category-badge {

            display: inline-block;

            padding: 6px 10px;

            border-radius: 15px;

            font-size: 11px;

            font-weight: bold;

            white-space: nowrap;
        }


        .pending {
            background: #fef3c7;
            color: #92400e;
        }


        .in-progress {
            background: #dbeafe;
            color: #1d4ed8;
        }


        .resolved {
            background: #dcfce7;
            color: #166534;
        }


        .rejected {
            background: #fee2e2;
            color: #991b1b;
        }


        .low {
            background: #e5e7eb;
            color: #374151;
        }


        .medium {
            background: #dbeafe;
            color: #1d4ed8;
        }


        .high {
            background: #fed7aa;
            color: #9a3412;
        }


        .urgent {
            background: #fee2e2;
            color: #991b1b;
        }


        .category-badge {
            background: #f3f4f6;
            color: #374151;
        }


        /* ================= VIEW BUTTON ================= */

        .view-btn {
            display: inline-block;

            background: #2563eb;

            color: white;

            text-decoration: none;

            padding: 8px 13px;

            border-radius: 7px;

            font-size: 12px;

            white-space: nowrap;
        }


        .view-btn:hover {
            background: #1d4ed8;
        }


        /* ================= EMPTY ================= */

        .empty {
            text-align: center;

            padding: 45px;

            color: #6b7280;
        }


        /* ================= RESPONSIVE ================= */

        @media(max-width: 1100px) {

            .summary {
                grid-template-columns:
                    repeat(3, 1fr);
            }
        }


        @media(max-width: 800px) {

            .sidebar {
                width: 230px;
            }

            .main {
                margin-left: 230px;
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
        }


        @media(max-width: 600px) {

            .sidebar {
                position: relative;

                width: 100%;

                height: auto;
            }

            .main {
                margin-left: 0;

                padding: 20px;
            }

            .header {
                flex-direction: column;

                align-items: flex-start;

                gap: 15px;
            }

            .summary {
                grid-template-columns: 1fr;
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


            <a href="adminUsers.jsp">
                👥 Manage Users
            </a>


            <a href="adminComplaints.jsp"
               class="<%= rejectedView ? "" : "active" %>">

                📋 All Complaints

            </a>


            <!-- REJECTED COMPLAINTS
                 REMOVED FROM SIDEBAR -->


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

                    <%= rejectedView
                        ? "Rejected Complaints"
                        : "All Complaints" %>

                </h1>


                <p>

                    <%= rejectedView
                        ? "View complaints rejected by management."
                        : "Monitor all complaints registered in SmartCampus." %>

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
                    <%= totalComplaints %>
                </h2>

                <p>
                    Total Complaints
                </p>

            </div>


            <div class="summary-card">

                <h2>
                    <%= pendingComplaints %>
                </h2>

                <p>
                    Pending
                </p>

            </div>


            <div class="summary-card">

                <h2>
                    <%= inProgressComplaints %>
                </h2>

                <p>
                    In Progress
                </p>

            </div>


            <div class="summary-card">

                <h2>
                    <%= resolvedComplaints %>
                </h2>

                <p>
                    Resolved
                </p>

            </div>


            <div class="summary-card">

                <h2>
                    <%= rejectedComplaints %>
                </h2>

                <p>
                    Rejected
                </p>

            </div>


        </div>


        <!-- ================= FILTER ================= -->

        <div class="filter-box">


            <form
                method="get"
                action="adminComplaints.jsp"
                class="filter-form">


                <input
                    type="text"
                    name="search"
                    class="search-input"
                    placeholder="Search complaint title or description..."
                    value="<%= search %>">


                <select
                    name="status"
                    class="filter-select">


                    <option value="">
                        All Status
                    </option>


                    <option
                        value="PENDING"
                        <%= "PENDING".equals(statusFilter)
                            ? "selected" : "" %>>

                        Pending

                    </option>


                    <option
                        value="IN_PROGRESS"
                        <%= "IN_PROGRESS".equals(statusFilter)
                            ? "selected" : "" %>>

                        In Progress

                    </option>


                    <option
                        value="RESOLVED"
                        <%= "RESOLVED".equals(statusFilter)
                            ? "selected" : "" %>>

                        Resolved

                    </option>


                    <option
                        value="REJECTED"
                        <%= "REJECTED".equals(statusFilter)
                            ? "selected" : "" %>>

                        Rejected

                    </option>


                </select>


                <select
                    name="priority"
                    class="filter-select">


                    <option value="">
                        All Priority
                    </option>


                    <option
                        value="LOW"
                        <%= "LOW".equals(priorityFilter)
                            ? "selected" : "" %>>

                        Low

                    </option>


                    <option
                        value="MEDIUM"
                        <%= "MEDIUM".equals(priorityFilter)
                            ? "selected" : "" %>>

                        Medium

                    </option>


                    <option
                        value="HIGH"
                        <%= "HIGH".equals(priorityFilter)
                            ? "selected" : "" %>>

                        High

                    </option>


                    <option
                        value="URGENT"
                        <%= "URGENT".equals(priorityFilter)
                            ? "selected" : "" %>>

                        Urgent

                    </option>


                </select>


                <button
                    type="submit"
                    class="filter-btn">

                    🔍 Search

                </button>


                <a
                    href="<%= rejectedView
                            ? "adminComplaints.jsp?status=REJECTED"
                            : "adminComplaints.jsp" %>"
                    class="clear-btn">

                    Clear

                </a>


            </form>

        </div>


        <!-- ================= TABLE ================= -->

        <div class="table-box">


            <div class="table-header">

                <h2>

                    <%= rejectedView
                        ? "Rejected Complaints"
                        : "Registered Complaints" %>

                </h2>

            </div>


            <div class="table-wrapper">


                <table>


                    <thead>

                        <tr>

                            <th>ID</th>

                            <th>Complaint</th>

                            <th>Submitted By</th>

                            <th>Role</th>

                            <th>Category</th>

                            <th>Priority</th>

                            <th>Status</th>

                            <th>Location</th>

                            <th>Created</th>

                            <th>Action</th>

                        </tr>

                    </thead>


                    <tbody>

<%

    // =========================================================
    // MAIN COMPLAINT QUERY
    // =========================================================

    Connection con = null;

    PreparedStatement ps = null;

    ResultSet rs = null;

    boolean hasComplaints = false;

    boolean queryError = false;


    try {

        con =
            DBConnection.getConnection();


        StringBuilder sql =
            new StringBuilder(

                "SELECT c.id, c.title, c.description, " +

                "c.category, c.priority, c.status, " +

                "c.location, c.created_at, " +

                "u.name AS user_name, " +

                "u.email AS user_email, " +

                "u.role AS user_role, " +

                "u.department " +

                "FROM complaints c " +

                "JOIN users u ON c.user_id = u.id " +

                "WHERE 1=1"
            );


        // =====================================================
        // REJECTED VIEW = ONLY REJECTED COMPLAINTS
        // =====================================================

        if (rejectedView) {

            sql.append(
                " AND c.status = 'REJECTED'"
            );

        } else if (!statusFilter.trim().isEmpty()) {

            sql.append(
                " AND c.status = ?"
            );
        }


        // =====================================================
        // SEARCH
        // =====================================================

        if (!search.trim().isEmpty()) {

            sql.append(
                " AND (" +

                "c.title LIKE ? " +

                "OR c.description LIKE ? " +

                "OR u.name LIKE ? " +

                "OR u.email LIKE ?" +

                ")"
            );
        }


        // =====================================================
        // PRIORITY
        // =====================================================

        if (!priorityFilter.trim().isEmpty()) {

            sql.append(
                " AND c.priority = ?"
            );
        }


        sql.append(
            " ORDER BY c.created_at DESC"
        );


        ps =
            con.prepareStatement(
                sql.toString()
            );


        int parameterIndex = 1;


        // =====================================================
        // STATUS PARAMETER
        // =====================================================

        if (!rejectedView &&
            !statusFilter.trim().isEmpty()) {

            ps.setString(
                parameterIndex++,
                statusFilter
            );
        }


        // =====================================================
        // SEARCH PARAMETERS
        // =====================================================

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


            ps.setString(
                parameterIndex++,
                searchValue
            );


            ps.setString(
                parameterIndex++,
                searchValue
            );
        }


        // =====================================================
        // PRIORITY PARAMETER
        // =====================================================

        if (!priorityFilter.trim().isEmpty()) {

            ps.setString(
                parameterIndex++,
                priorityFilter
            );
        }


        rs =
            ps.executeQuery();


        while (rs.next()) {

            hasComplaints = true;


            long complaintId =
                rs.getLong("id");


            String title =
                rs.getString("title");


            String description =
                rs.getString("description");


            String category =
                rs.getString("category");


            String priority =
                rs.getString("priority");


            String status =
                rs.getString("status");


            String location =
                rs.getString("location");


            String createdAt =
                rs.getString("created_at");


            String submittedBy =
                rs.getString("user_name");


            String submittedEmail =
                rs.getString("user_email");


            String submittedRole =
                rs.getString("user_role");


            String department =
                rs.getString("department");


            String statusClass =
                "pending";


            if ("IN_PROGRESS".equals(status)) {

                statusClass =
                    "in-progress";

            } else if ("RESOLVED".equals(status)) {

                statusClass =
                    "resolved";

            } else if ("REJECTED".equals(status)) {

                statusClass =
                    "rejected";
            }


            String priorityClass =
                "medium";


            if ("LOW".equals(priority)) {

                priorityClass =
                    "low";

            } else if ("HIGH".equals(priority)) {

                priorityClass =
                    "high";

            } else if ("URGENT".equals(priority)) {

                priorityClass =
                    "urgent";
            }

%>


                        <tr>


                            <td>

                                #<%= complaintId %>

                            </td>


                            <td>

                                <strong>

                                    <%= title %>

                                </strong>

                                <br>


                                <span
                                    style="
                                        color:#6b7280;
                                        font-size:12px;
                                    ">

                                    <%= description.length() > 80
                                        ? description.substring(0,80) + "..."
                                        : description %>

                                </span>

                            </td>


                            <td>

                                <strong>

                                    <%= submittedBy %>

                                </strong>

                                <br>


                                <span
                                    style="
                                        color:#6b7280;
                                        font-size:11px;
                                    ">

                                    <%= submittedEmail %>

                                </span>

                            </td>


                            <td>

                                <%= submittedRole %>

                            </td>


                            <td>

                                <span
                                    class="category-badge">

                                    <%= category %>

                                </span>

                            </td>


                            <td>

                                <span
                                    class="priority-badge <%= priorityClass %>">

                                    <%= priority %>

                                </span>

                            </td>


                            <td>

                                <span
                                    class="status-badge <%= statusClass %>">

                                    <%= status.replace("_", " ") %>

                                </span>

                            </td>


                            <td>

                                <%= location %>

                            </td>


                            <td>

                                <%= createdAt %>

                            </td>


                            <td>

                                <a
                                    href="complaintDetails.jsp?id=<%= complaintId %>"
                                    class="view-btn">

                                    👁 View

                                </a>

                            </td>


                        </tr>


<%

        }


    } catch (Exception e) {

        e.printStackTrace();

        queryError = true;


    } finally {


        try {

            if (rs != null)
                rs.close();

        } catch (Exception ignored) {}


        try {

            if (ps != null)
                ps.close();

        } catch (Exception ignored) {}


        try {

            if (con != null)
                con.close();

        } catch (Exception ignored) {}
    }


    if (queryError) {

%>


                        <tr>

                            <td
                                colspan="10"
                                class="empty">

                                ❌ Unable to load complaints.

                            </td>

                        </tr>


<%

    } else if (!hasComplaints) {

%>


                        <tr>

                            <td
                                colspan="10"
                                class="empty">

                                <%= rejectedView
                                    ? "❌ No rejected complaints found."
                                    : "📋 No complaints found." %>

                            </td>

                        </tr>


<%

    }

%>


                    </tbody>

                </table>

            </div>

        </div>

    </div>

</body>

</html>