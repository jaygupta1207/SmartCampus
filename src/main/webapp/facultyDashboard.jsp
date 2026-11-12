<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.*" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    // ============================================
    // CHECK LOGIN SESSION
    // ============================================

    jakarta.servlet.http.HttpSession currentSession =
            request.getSession(false);

    if (currentSession == null ||
        currentSession.getAttribute("userId") == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    Long userId =
            (Long) currentSession.getAttribute("userId");

    String userName =
            (String) currentSession.getAttribute("userName");

    if (userName == null) {
        userName = "Faculty";
    }


    // ============================================
    // COMPLAINT COUNTS
    // ============================================

    int totalComplaints = 0;
    int pendingComplaints = 0;
    int resolvedComplaints = 0;

    try {

        Connection con = DBConnection.getConnection();

        // Total complaints
        String totalSQL =
            "SELECT COUNT(*) FROM complaints WHERE user_id = ?";

        PreparedStatement psTotal =
            con.prepareStatement(totalSQL);

        psTotal.setLong(1, userId);

        ResultSet rsTotal =
            psTotal.executeQuery();

        if (rsTotal.next()) {
            totalComplaints = rsTotal.getInt(1);
        }


        // Pending complaints
        String pendingSQL =
            "SELECT COUNT(*) FROM complaints " +
            "WHERE user_id = ? " +
            "AND status IN ('PENDING','IN_PROGRESS')";

        PreparedStatement psPending =
            con.prepareStatement(pendingSQL);

        psPending.setLong(1, userId);

        ResultSet rsPending =
            psPending.executeQuery();

        if (rsPending.next()) {
            pendingComplaints = rsPending.getInt(1);
        }


        // Resolved complaints
        String resolvedSQL =
            "SELECT COUNT(*) FROM complaints " +
            "WHERE user_id = ? " +
            "AND status = 'RESOLVED'";

        PreparedStatement psResolved =
            con.prepareStatement(resolvedSQL);

        psResolved.setLong(1, userId);

        ResultSet rsResolved =
            psResolved.executeQuery();

        if (rsResolved.next()) {
            resolvedComplaints = rsResolved.getInt(1);
        }


        rsTotal.close();
        rsPending.close();
        rsResolved.close();

        psTotal.close();
        psPending.close();
        psResolved.close();

        con.close();

    } catch (Exception e) {
        e.printStackTrace();
    }
%>


<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Faculty Dashboard - SmartCampus</title>


<style>

/* ============================================
   RESET
============================================ */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}


/* ============================================
   BODY
============================================ */

body {
    background: #f4f6fb;
    color: #222;
    min-height: 100vh;
}


/* ============================================
   SIDEBAR
============================================ */

.sidebar {
    position: fixed;
    left: 0;
    top: 0;

    /* CHANGED: 280px → 300px */
    width: 300px;

    height: 100vh;

    background:
        linear-gradient(
            180deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 30px 20px;
    overflow-y: auto;
}


/* ============================================
   LOGO
============================================ */

.logo {
    font-size: 32px;
    font-weight: bold;

    margin-bottom: 45px;
    padding-left: 10px;

    white-space: nowrap;
}

.logo span {
    color: #c4b5fd;
}


/* ============================================
   MENU
============================================ */

.menu {
    list-style: none;
    padding: 0;
    margin: 0;
}

.menu li {
    margin: 10px 0;
}

.menu a {
    display: block;
    width: 100%;

    padding: 15px;

    color: white;
    text-decoration: none;

    border-radius: 12px;

    font-size: 17px;

    transition: 0.2s;

    white-space: nowrap;
}

.menu a:hover {
    background:
        rgba(255,255,255,0.18);
}

.menu a.active {
    background:
        rgba(255,255,255,0.20);
}


/* ============================================
   MAIN
============================================ */

.main {

    /* CHANGED: 280px → 300px */
    margin-left: 300px;

    padding: 35px;

    min-height: 100vh;
}


/* ============================================
   HEADER
============================================ */

.header {
    display: flex;

    justify-content: space-between;
    align-items: center;

    margin-bottom: 30px;
}

.header h1 {
    font-size: 34px;
    color: #111827;
}

.profile {
    background: white;

    padding: 15px 24px;

    border-radius: 14px;

    font-size: 18px;

    box-shadow:
        0 5px 18px rgba(0,0,0,0.06);

    white-space: nowrap;
}


/* ============================================
   WELCOME BANNER
============================================ */

.welcome {
    background:
        linear-gradient(
            120deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 38px;

    border-radius: 22px;

    margin-bottom: 30px;

    box-shadow:
        0 10px 30px rgba(79,70,229,0.20);
}

.welcome h2 {
    font-size: 32px;
    margin-bottom: 12px;
}

.welcome p {
    font-size: 18px;
    line-height: 1.6;
    opacity: 0.95;
}


/* ============================================
   STAT CARDS
============================================ */

.stats {
    display: grid;

    grid-template-columns:
        repeat(3, 1fr);

    gap: 25px;

    margin-bottom: 30px;
}

.stat-card {
    background: white;

    padding: 30px;

    border-radius: 20px;

    text-decoration: none;

    color: #222;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);

    transition: 0.25s;
}

.stat-card:hover {
    transform: translateY(-5px);

    box-shadow:
        0 12px 25px rgba(0,0,0,0.10);
}

.stat-icon {
    font-size: 42px;
    margin-bottom: 18px;
}

.stat-number {
    font-size: 40px;
    font-weight: bold;

    color: #4f46e5;

    margin-bottom: 5px;
}

.stat-title {
    font-size: 24px;
    font-weight: bold;

    margin-bottom: 8px;
}

.stat-description {
    color: #6b7280;

    font-size: 15px;

    line-height: 1.5;
}


/* ============================================
   QUICK ACTIONS
============================================ */

.quick-card {
    background: white;

    padding: 30px;

    border-radius: 20px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);
}

.quick-card h2 {
    font-size: 25px;
    margin-bottom: 20px;
}

.quick-actions {
    display: grid;

    grid-template-columns:
        repeat(2, 1fr);

    gap: 20px;
}

.quick-btn {
    display: block;

    padding: 20px;

    border-radius: 14px;

    text-decoration: none;

    font-size: 17px;

    font-weight: bold;

    text-align: center;

    transition: 0.2s;
}

.primary {
    background:
        linear-gradient(
            90deg,
            #4f46e5,
            #7c3aed
        );

    color: white;
}

.secondary {
    background: #f1f5f9;
    color: #334155;
}

.quick-btn:hover {
    transform: translateY(-3px);
}


/* ============================================
   RESPONSIVE
============================================ */

@media(max-width: 1000px) {

    .stats {
        grid-template-columns: 1fr;
    }
}


@media(max-width: 750px) {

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

    .quick-actions {
        grid-template-columns: 1fr;
    }
}

</style>

</head>


<body>


<!-- ============================================
     SIDEBAR
============================================ -->

<div class="sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <ul class="menu">


        <li>
            <a href="facultyDashboard.jsp"
               class="active">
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


        <li style="margin-top: 40px;">

            <!-- CHANGED: login.jsp → logout -->
            <a href="logout">
                🚪 Logout
            </a>

        </li>


    </ul>

</div>


<!-- ============================================
     MAIN CONTENT
============================================ -->

<div class="main">


    <!-- HEADER -->

    <div class="header">

        <h1>
            Faculty Dashboard
        </h1>


        <div class="profile">
            👤 <%= userName %>
        </div>

    </div>


    <!-- WELCOME -->

    <div class="welcome">

        <h2>
            Welcome, <%= userName %> 👋
        </h2>

        <p>
            Raise campus-related complaints, track their
            progress and stay updated with SmartCampus services.
        </p>

    </div>


    <!-- ========================================
         STATISTICS
    ========================================= -->

    <div class="stats">


        <!-- MY COMPLAINTS -->

        <a href="myComplaints.jsp"
           class="stat-card">

            <div class="stat-icon">
                📋
            </div>

            <div class="stat-number">
                <%= totalComplaints %>
            </div>

            <div class="stat-title">
                My Complaints
            </div>

            <div class="stat-description">
                View all complaints submitted by you.
            </div>

        </a>


        <!-- PENDING -->

        <a href="pendingComplaints.jsp"
           class="stat-card">

            <div class="stat-icon">
                ⏳
            </div>

            <div class="stat-number">
                <%= pendingComplaints %>
            </div>

            <div class="stat-title">
                Pending
            </div>

            <div class="stat-description">
                Complaints waiting for resolution.
            </div>

        </a>


        <!-- RESOLVED -->

        <a href="resolvedComplaints.jsp"
           class="stat-card">

            <div class="stat-icon">
                ✅
            </div>

            <div class="stat-number">
                <%= resolvedComplaints %>
            </div>

            <div class="stat-title">
                Resolved
            </div>

            <div class="stat-description">
                Complaints successfully resolved.
            </div>

        </a>


    </div>


    <!-- ========================================
         QUICK ACTIONS
    ========================================= -->

    <div class="quick-card">


        <h2>
            ⚡ Quick Actions
        </h2>


        <div class="quick-actions">


            <a href="complaint.jsp"
               class="quick-btn primary">

                📝 Register New Complaint

            </a>


            <a href="myComplaints.jsp"
               class="quick-btn secondary">

                📋 Track My Complaints

            </a>


        </div>


    </div>


</div>


</body>
</html>