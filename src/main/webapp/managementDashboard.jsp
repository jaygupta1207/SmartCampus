<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    /* =========================
       SESSION CHECK
    ========================= */

    String userRole =
        (String) session.getAttribute("userRole");

    String userName =
        (String) session.getAttribute("userName");

    if (session.getAttribute("userId") == null ||
        !"MANAGEMENT".equals(userRole)) {

        response.sendRedirect("login.jsp");
        return;
    }


    /* =========================
       DASHBOARD COUNTS
    ========================= */

    int totalComplaints = 0;
    int pendingComplaints = 0;
    int inProgressComplaints = 0;
    int resolvedComplaints = 0;
    int rejectedComplaints = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();


        /* TOTAL */

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM complaints"
        );

        rs = ps.executeQuery();

        if (rs.next()) {
            totalComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();


        /* PENDING */

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM complaints WHERE status='PENDING'"
        );

        rs = ps.executeQuery();

        if (rs.next()) {
            pendingComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();


        /* IN PROGRESS */

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM complaints WHERE status='IN_PROGRESS'"
        );

        rs = ps.executeQuery();

        if (rs.next()) {
            inProgressComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();


        /* RESOLVED */

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM complaints WHERE status='RESOLVED'"
        );

        rs = ps.executeQuery();

        if (rs.next()) {
            resolvedComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();


        /* REJECTED */

        ps = con.prepareStatement(
            "SELECT COUNT(*) FROM complaints WHERE status='REJECTED'"
        );

        rs = ps.executeQuery();

        if (rs.next()) {
            rejectedComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();


    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (rs != null) rs.close();
        } catch (Exception e) {}

        try {
            if (ps != null) ps.close();
        } catch (Exception e) {}

        try {
            if (con != null) con.close();
        } catch (Exception e) {}
    }
%>


<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>SmartCampus - Management Dashboard</title>

<style>

/* =========================
   RESET
========================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}


/* =========================
   BODY
========================= */

body {
    background: #f5f7fb;
    color: #111827;
}


/* =========================
   SIDEBAR
========================= */

.sidebar {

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

    display: flex;
    flex-direction: column;

    z-index: 1000;
}


.logo {

    font-size: 34px;

    font-weight: 700;

    margin-left: 20px;

    margin-bottom: 65px;

    letter-spacing: -0.5px;
}

.logo span {
    color: #c4b5fd;
}


.menu {

    list-style: none;

    display: flex;
    flex-direction: column;

    gap: 10px;
}

.menu li {
    width: 100%;
}


.menu a {

    display: block;

    width: 100%;

    padding: 15px 22px;

    color: white;

    text-decoration: none;

    border-radius: 14px;

    font-size: 18px;

    font-weight: 500;

    transition: all 0.25s ease;
}

.menu a:hover {

    background:
        rgba(255,255,255,0.12);

    transform: translateX(2px);
}

.menu a.active {

    background:
        rgba(255,255,255,0.20);

    color: white;

    box-shadow:
        0 5px 15px
        rgba(0,0,0,0.08);
}


.logout-item {
    margin-top: auto;
}


/* =========================
   MAIN
========================= */

.main {

    margin-left: 300px;

    padding: 40px 50px;

    min-height: 100vh;
}


/* =========================
   HEADER
========================= */

.header {

    display: flex;

    justify-content: space-between;

    align-items: center;

    margin-bottom: 30px;
}

.header h1 {

    font-size: 30px;

    font-weight: 700;

    color: #111827;
}

.header p {

    color: #6b7280;

    margin-top: 7px;

    font-size: 15px;
}


/* =========================
   PROFILE
========================= */

.profile {

    background: white;

    padding: 14px 22px;

    border-radius: 14px;

    box-shadow:
        0 5px 20px
        rgba(0,0,0,0.08);

    min-width: 180px;
}

.profile strong {

    color: #111827;

    font-size: 16px;

    font-weight: 600;
}

.profile small {

    color: #6b7280;

    font-size: 14px;
}


/* =========================
   WELCOME
========================= */

.welcome {

    background:
        linear-gradient(
            135deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 32px;

    border-radius: 20px;

    margin-bottom: 30px;

    box-shadow:
        0 12px 35px
        rgba(79,70,229,0.25);
}

.welcome h2 {

    font-size: 30px;

    margin-bottom: 12px;
}

.welcome p {

    color: #ede9fe;

    font-size: 16px;

    line-height: 1.6;
}


/* =========================
   STATS
========================= */

.stats {

    display: grid;

    grid-template-columns:
        repeat(5, 1fr);

    gap: 20px;

    margin-bottom: 35px;
}


.stat-link {

    text-decoration: none;

    color: inherit;

    display: block;
}


.card {

    background: white;

    padding: 25px;

    border-radius: 18px;

    box-shadow:
        0 5px 20px
        rgba(0,0,0,0.07);

    transition: 0.3s;

    min-height: 165px;

    cursor: pointer;
}

.card:hover {

    transform: translateY(-6px);

    box-shadow:
        0 12px 30px
        rgba(0,0,0,0.12);
}

.card .icon {

    font-size: 30px;

    margin-bottom: 15px;
}

.card h3 {

    color: #6b7280;

    font-size: 15px;

    margin-bottom: 12px;
}

.card .number {

    font-size: 34px;

    font-weight: bold;

    color: #111827;
}


/* =========================
   MANAGEMENT ACTIONS
========================= */

.section-title {

    font-size: 24px;

    color: #111827;

    margin-bottom: 20px;
}

.actions {

    display: grid;

    grid-template-columns:
        repeat(4, 1fr);

    gap: 20px;
}

.action {

    background: white;

    padding: 25px;

    border-radius: 18px;

    text-decoration: none;

    color: #111827;

    box-shadow:
        0 5px 20px
        rgba(0,0,0,0.07);

    transition: 0.3s;

    cursor: pointer;
}

.action:hover {

    transform: translateY(-5px);

    box-shadow:
        0 12px 30px
        rgba(0,0,0,0.12);
}

.action-icon {

    font-size: 32px;

    margin-bottom: 15px;
}

.action h3 {

    font-size: 18px;

    margin-bottom: 8px;
}

.action p {

    color: #6b7280;

    font-size: 14px;

    line-height: 1.5;
}


/* =========================
   RESPONSIVE
========================= */

@media (max-width: 1300px) {

    .stats {
        grid-template-columns:
            repeat(3, 1fr);
    }
}

@media (max-width: 1200px) {

    .stats {
        grid-template-columns:
            repeat(2, 1fr);
    }

    .actions {
        grid-template-columns:
            repeat(2, 1fr);
    }
}

@media (max-width: 750px) {

    .sidebar {

        width: 230px;

        padding: 30px 18px;
    }

    .main {

        margin-left: 230px;

        padding: 25px;
    }

    .stats,
    .actions {

        grid-template-columns: 1fr;
    }

    .header {

        flex-direction: column;

        align-items: flex-start;

        gap: 15px;
    }
}

</style>

</head>


<body>


<!-- =========================
     SIDEBAR
========================= -->

<div class="sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <ul class="menu">

        <li>
            <a href="managementDashboard.jsp"
               class="active">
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

        <li>
            <a href="profile.jsp">
                👤 My Profile
            </a>
        </li>

        <li class="logout-item">
            <a href="logout">
                🚪 Logout
            </a>
        </li>

    </ul>

</div>


<!-- =========================
     MAIN CONTENT
========================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">

        <div>

            <h1>
                Management Dashboard
            </h1>

            <p>
                Complaint Management & Monitoring
            </p>

        </div>


        <div class="profile">

            👤

            <strong>
                <%= userName %>
            </strong>

            <br>

            <small>
                Management
            </small>

        </div>

    </div>


    <!-- WELCOME -->

    <div class="welcome">

        <h2>
            Welcome, <%= userName %> 👋
        </h2>

        <p>
            Manage campus complaints, monitor their status,
            assign responsibilities and ensure timely resolution.
        </p>

    </div>


    <!-- =========================
         STAT CARDS
    ========================= -->

    <div class="stats">


        <!-- TOTAL -->

        <a href="manageComplaints.jsp"
           class="stat-link">

            <div class="card">

                <div class="icon">
                    📋
                </div>

                <h3>
                    Total Complaints
                </h3>

                <div class="number">
                    <%= totalComplaints %>
                </div>

            </div>

        </a>


        <!-- PENDING -->

        <a href="pendingManagement.jsp"
           class="stat-link">

            <div class="card">

                <div class="icon">
                    ⏳
                </div>

                <h3>
                    Pending Complaints
                </h3>

                <div class="number">
                    <%= pendingComplaints %>
                </div>

            </div>

        </a>


        <!-- IN PROGRESS -->

        <a href="managementInProgress.jsp"
           class="stat-link">

            <div class="card">

                <div class="icon">
                    🔄
                </div>

                <h3>
                    In Progress
                </h3>

                <div class="number">
                    <%= inProgressComplaints %>
                </div>

            </div>

        </a>


        <!-- RESOLVED -->

        <a href="resolvedManagement.jsp"
           class="stat-link">

            <div class="card">

                <div class="icon">
                    ✅
                </div>

                <h3>
                    Resolved
                </h3>

                <div class="number">
                    <%= resolvedComplaints %>
                </div>

            </div>

        </a>


        <!-- REJECTED -->

        <a href="rejectedManagement.jsp"
           class="stat-link">

            <div class="card">

                <div class="icon">
                    ❌
                </div>

                <h3>
                    Rejected Complaints
                </h3>

                <div class="number">
                    <%= rejectedComplaints %>
                </div>

            </div>

        </a>


    </div>


    <!-- =========================
         MANAGEMENT ACTIONS
    ========================= -->

    <h2 class="section-title">
        Management Actions
    </h2>


    <div class="actions">


        <a href="manageComplaints.jsp"
           class="action">

            <div class="action-icon">
                📋
            </div>

            <h3>
                View All Complaints
            </h3>

            <p>
                View complaints submitted by
                students and faculty members.
            </p>

        </a>


        <a href="pendingManagement.jsp"
           class="action">

            <div class="action-icon">
                ⏳
            </div>

            <h3>
                Pending Complaints
            </h3>

            <p>
                Review complaints that are
                waiting for management action.
            </p>

        </a>


        <a href="managementInProgress.jsp"
           class="action">

            <div class="action-icon">
                🔄
            </div>

            <h3>
                In Progress
            </h3>

            <p>
                Track complaints currently
                being handled by management.
            </p>

        </a>


        <a href="resolvedManagement.jsp"
           class="action">

            <div class="action-icon">
                ✅
            </div>

            <h3>
                Resolved Complaints
            </h3>

            <p>
                View complaints that have
                already been resolved.
            </p>

        </a>


    </div>


</div>


</body>

</html>