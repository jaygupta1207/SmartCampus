<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="com.smartcampus.dao.DBConnection"%>

<%
    // =========================
    // ADMIN SESSION CHECK
    // =========================

    String userRole = (String) session.getAttribute("userRole");
    String userName = (String) session.getAttribute("userName");

    if (userRole == null || !"ADMIN".equals(userRole)) {
        response.sendRedirect("login.jsp");
        return;
    }

    // =========================
    // COUNTERS
    // =========================

    int totalUsers = 0;
    int totalStudents = 0;
    int totalFaculty = 0;
    int totalManagement = 0;

    int totalComplaints = 0;
    int pendingComplaints = 0;
    int inProgressComplaints = 0;
    int resolvedComplaints = 0;
    int rejectedComplaints = 0;

    Connection con = null;

    try {

        con = DBConnection.getConnection();

        // =========================
        // TOTAL USERS
        // =========================

        String sql1 = "SELECT COUNT(*) FROM users";

        PreparedStatement ps1 = con.prepareStatement(sql1);
        ResultSet rs1 = ps1.executeQuery();

        if (rs1.next()) {
            totalUsers = rs1.getInt(1);
        }

        rs1.close();
        ps1.close();

        // =========================
        // STUDENTS
        // =========================

        String sql2 =
            "SELECT COUNT(*) FROM users WHERE role='STUDENT'";

        PreparedStatement ps2 = con.prepareStatement(sql2);
        ResultSet rs2 = ps2.executeQuery();

        if (rs2.next()) {
            totalStudents = rs2.getInt(1);
        }

        rs2.close();
        ps2.close();

        // =========================
        // FACULTY
        // =========================

        String sql3 =
            "SELECT COUNT(*) FROM users WHERE role='FACULTY'";

        PreparedStatement ps3 = con.prepareStatement(sql3);
        ResultSet rs3 = ps3.executeQuery();

        if (rs3.next()) {
            totalFaculty = rs3.getInt(1);
        }

        rs3.close();
        ps3.close();

        // =========================
        // MANAGEMENT
        // =========================

        String sql4 =
            "SELECT COUNT(*) FROM users WHERE role='MANAGEMENT'";

        PreparedStatement ps4 = con.prepareStatement(sql4);
        ResultSet rs4 = ps4.executeQuery();

        if (rs4.next()) {
            totalManagement = rs4.getInt(1);
        }

        rs4.close();
        ps4.close();

        // =========================
        // TOTAL COMPLAINTS
        // =========================

        String sql5 =
            "SELECT COUNT(*) FROM complaints";

        PreparedStatement ps5 = con.prepareStatement(sql5);
        ResultSet rs5 = ps5.executeQuery();

        if (rs5.next()) {
            totalComplaints = rs5.getInt(1);
        }

        rs5.close();
        ps5.close();

        // =========================
        // PENDING
        // =========================

        String sql6 =
            "SELECT COUNT(*) FROM complaints WHERE status='PENDING'";

        PreparedStatement ps6 = con.prepareStatement(sql6);
        ResultSet rs6 = ps6.executeQuery();

        if (rs6.next()) {
            pendingComplaints = rs6.getInt(1);
        }

        rs6.close();
        ps6.close();

        // =========================
        // IN PROGRESS
        // =========================

        String sql7 =
            "SELECT COUNT(*) FROM complaints WHERE status='IN_PROGRESS'";

        PreparedStatement ps7 = con.prepareStatement(sql7);
        ResultSet rs7 = ps7.executeQuery();

        if (rs7.next()) {
            inProgressComplaints = rs7.getInt(1);
        }

        rs7.close();
        ps7.close();

        // =========================
        // RESOLVED
        // =========================

        String sql8 =
            "SELECT COUNT(*) FROM complaints WHERE status='RESOLVED'";

        PreparedStatement ps8 = con.prepareStatement(sql8);
        ResultSet rs8 = ps8.executeQuery();

        if (rs8.next()) {
            resolvedComplaints = rs8.getInt(1);
        }

        rs8.close();
        ps8.close();

        // =========================
        // REJECTED
        // =========================

        String sql9 =
            "SELECT COUNT(*) FROM complaints WHERE status='REJECTED'";

        PreparedStatement ps9 = con.prepareStatement(sql9);
        ResultSet rs9 = ps9.executeQuery();

        if (rs9.next()) {
            rejectedComplaints = rs9.getInt(1);
        }

        rs9.close();
        ps9.close();

        con.close();

    } catch (Exception e) {

        e.printStackTrace();

        try {
            if (con != null) {
                con.close();
            }
        } catch (Exception ignored) {
        }
    }
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Admin Dashboard | SmartCampus</title>

    <style>

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, Helvetica, sans-serif;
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

        /* ================= SECTION ================= */

        .section-title {
            font-size: 20px;
            margin-bottom: 18px;
        }

        /* ================= COMPLAINT CARDS ================= */

        .stats {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 20px;
            margin-bottom: 35px;
        }

        .card {
            background: white;
            padding: 24px;
            border-radius: 15px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.06);
            text-decoration: none;
            color: inherit;
            transition: 0.2s;
        }

        .card:hover {
            transform: translateY(-3px);
            box-shadow: 0 7px 20px rgba(0, 0, 0, 0.1);
        }

        .card h4 {
            color: #6b7280;
            font-size: 14px;
            margin-bottom: 12px;
        }

        .card h2 {
            font-size: 30px;
            color: #111827;
        }

        .card p {
            font-size: 12px;
            color: #9ca3af;
            margin-top: 7px;
        }

        /* ================= USER CARDS ================= */

        .user-stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 35px;
        }

        .user-card {
            background: white;
            padding: 22px;
            border-radius: 14px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
            text-decoration: none;
            color: inherit;
            transition: 0.2s;
        }

        .user-card:hover {
            transform: translateY(-3px);
        }

        .user-card h3 {
            font-size: 25px;
            margin-bottom: 5px;
        }

        .user-card p {
            color: #6b7280;
            font-size: 13px;
        }

        /* ================= ACTIONS ================= */

        .actions {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
        }

        .action {
            background: white;
            padding: 25px;
            border-radius: 14px;
            text-decoration: none;
            color: #111827;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.05);
            transition: 0.2s;
        }

        .action:hover {
            transform: translateY(-3px);
            background: #f8fafc;
        }

        .action h3 {
            margin-bottom: 8px;
        }

        .action p {
            color: #6b7280;
            font-size: 13px;
        }

        /* ================= RESPONSIVE ================= */

        @media (max-width: 1100px) {

            .stats {
                grid-template-columns: repeat(3, 1fr);
            }

            .user-stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .actions {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 700px) {

            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
            }

            .main {
                margin-left: 0;
                padding: 25px;
            }

            .stats,
            .user-stats,
            .actions {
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

            <a href="adminDashboard.jsp"
               class="active">
                🏠 Dashboard
            </a>

            <a href="adminUsers.jsp">
                👥 Manage Users
            </a>

            <a href="adminComplaints.jsp">
                📋 All Complaints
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


    <!-- ================= MAIN CONTENT ================= -->

    <div class="main">

        <!-- HEADER -->

        <div class="header">

            <div>

                <h1>
                    Admin Dashboard
                </h1>

                <p>
                    Welcome back,
                    <strong>
                        <%= userName %>
                    </strong>
                </p>

            </div>

            <div class="admin-badge">
                ADMINISTRATOR
            </div>

        </div>


        <!-- ================= COMPLAINT OVERVIEW ================= -->

        <h2 class="section-title">
            Complaint Overview
        </h2>

        <div class="stats">

            <!-- TOTAL -->

            <a href="adminComplaints.jsp"
               class="card">

                <h4>
                    Total Complaints
                </h4>

                <h2>
                    <%= totalComplaints %>
                </h2>

                <p>
                    All registered complaints
                </p>

            </a>


            <!-- PENDING -->

            <a href="adminComplaints.jsp?status=PENDING"
               class="card">

                <h4>
                    Pending
                </h4>

                <h2>
                    <%= pendingComplaints %>
                </h2>

                <p>
                    Awaiting action
                </p>

            </a>


            <!-- IN PROGRESS -->

            <a href="adminComplaints.jsp?status=IN_PROGRESS"
               class="card">

                <h4>
                    In Progress
                </h4>

                <h2>
                    <%= inProgressComplaints %>
                </h2>

                <p>
                    Currently being handled
                </p>

            </a>


            <!-- RESOLVED -->

            <a href="adminComplaints.jsp?status=RESOLVED"
               class="card">

                <h4>
                    Resolved
                </h4>

                <h2>
                    <%= resolvedComplaints %>
                </h2>

                <p>
                    Successfully resolved
                </p>

            </a>


            <!-- REJECTED -->

            <a href="adminComplaints.jsp?status=REJECTED"
               class="card">

                <h4>
                    Rejected
                </h4>

                <h2>
                    <%= rejectedComplaints %>
                </h2>

                <p>
                    Rejected complaints
                </p>

            </a>

        </div>


        <!-- ================= USER OVERVIEW ================= -->

        <h2 class="section-title">
            User Overview
        </h2>

        <div class="user-stats">

            <!-- TOTAL USERS -->

            <a href="adminUsers.jsp"
               class="user-card">

                <h3>
                    <%= totalUsers %>
                </h3>

                <p>
                    Total Users
                </p>

            </a>


            <!-- STUDENTS -->

            <a href="adminUsers.jsp?role=STUDENT"
               class="user-card">

                <h3>
                    <%= totalStudents %>
                </h3>

                <p>
                    Students
                </p>

            </a>


            <!-- FACULTY -->

            <a href="adminUsers.jsp?role=FACULTY"
               class="user-card">

                <h3>
                    <%= totalFaculty %>
                </h3>

                <p>
                    Faculty
                </p>

            </a>


            <!-- MANAGEMENT -->

            <a href="adminUsers.jsp?role=MANAGEMENT"
               class="user-card">

                <h3>
                    <%= totalManagement %>
                </h3>

                <p>
                    Management
                </p>

            </a>

        </div>


        <!-- ================= ADMINISTRATION ================= -->

        <h2 class="section-title">
            Administration
        </h2>

        <div class="actions">

            <!-- MANAGE USERS -->

            <a href="adminUsers.jsp"
               class="action">

                <h3>
                    👥 Manage Users
                </h3>

                <p>
                    View and manage students,
                    faculty and management accounts.
                </p>

            </a>


            <!-- MANAGE COMPLAINTS -->

            <a href="adminComplaints.jsp"
               class="action">

                <h3>
                    📋 Manage Complaints
                </h3>

                <p>
                    View all campus complaints
                    and monitor their status.
                </p>

            </a>


            <!-- PROFILE -->

            <a href="profile.jsp"
               class="action">

                <h3>
                    👤 My Profile
                </h3>

                <p>
                    View and update administrator
                    profile information.
                </p>

            </a>

        </div>

    </div>

</body>

</html>