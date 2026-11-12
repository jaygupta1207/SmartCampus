<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    // Get logged-in user from session
    Long userId = (Long) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");

    // If session does not exist, send user to login
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int totalComplaints = 0;
    int pendingComplaints = 0;
    int resolvedComplaints = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();

        // Total complaints
        String totalSql =
            "SELECT COUNT(*) FROM complaints WHERE user_id = ?";

        ps = con.prepareStatement(totalSql);
        ps.setLong(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {
            totalComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();

        // Pending complaints
        String pendingSql =
            "SELECT COUNT(*) FROM complaints " +
            "WHERE user_id = ? AND status = 'PENDING'";

        ps = con.prepareStatement(pendingSql);
        ps.setLong(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {
            pendingComplaints = rs.getInt(1);
        }

        rs.close();
        ps.close();

        // Resolved complaints
        String resolvedSql =
            "SELECT COUNT(*) FROM complaints " +
            "WHERE user_id = ? AND status = 'RESOLVED'";

        ps = con.prepareStatement(resolvedSql);
        ps.setLong(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {
            resolvedComplaints = rs.getInt(1);
        }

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

<title>Student Dashboard - SmartCampus</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    background: #f4f6fb;
    color: #222;
}


/* ================= SIDEBAR ================= */

.sidebar {
    position: fixed;
    left: 0;
    top: 0;

    width: 300px;
    height: 100vh;

    background: linear-gradient(180deg, #4f46e5, #7c3aed);

    color: white;

    padding: 35px 25px;
}

.logo {
    font-size: 34px;
    font-weight: bold;

    margin-bottom: 65px;

    padding-left: 20px;
}

.logo span {
    color: #c4b5fd;
}

.menu {
    list-style: none;
}

.menu li {
    margin: 5px 0;
}

.menu a {
    display: block;

    color: white;
    text-decoration: none;

    padding: 15px 22px;

    border-radius: 14px;

    font-size: 18px;

    transition: 0.2s;
}

.menu a:hover {
    background: rgba(255,255,255,0.12);
}

.menu a.active {
    background: rgba(255,255,255,0.20);

    color: white;

    box-shadow: 0 4px 12px rgba(0,0,0,0.08);
}


/* ================= LOGOUT ================= */

.logout {
    margin: 5px 0;
}

.logout a {
    color: white;

    text-decoration: none;

    display: block;

    padding: 15px 22px;

    border-radius: 14px;

    font-size: 18px;

    transition: 0.2s;
}

.logout a:hover {
    background: rgba(255,255,255,0.12);
}


/* ================= MAIN ================= */

.main {
    margin-left: 300px;

    padding: 40px 50px;
}


/* ================= TOP BAR ================= */

.topbar {
    display: flex;

    justify-content: space-between;

    align-items: center;

    margin-bottom: 35px;
}

.topbar h1 {
    font-size: 30px;
}

.profile {
    background: white;

    padding: 12px 20px;

    border-radius: 12px;

    box-shadow: 0 3px 15px rgba(0,0,0,0.06);
}


/* ================= WELCOME ================= */

.welcome {
    background: linear-gradient(120deg, #4f46e5, #7c3aed);

    color: white;

    padding: 30px;

    border-radius: 18px;

    margin-bottom: 30px;
}

.welcome h2 {
    font-size: 27px;

    margin-bottom: 10px;
}

.welcome p {
    opacity: 0.9;
}


/* ================= CARDS ================= */

.cards {
    display: grid;

    grid-template-columns: repeat(3, 1fr);

    gap: 22px;

    margin-bottom: 30px;
}


/* CLICKABLE CARD */

.card-link {
    text-decoration: none;

    color: inherit;

    display: block;
}


/* CARD */

.card {
    background: white;

    padding: 25px;

    border-radius: 16px;

    box-shadow: 0 4px 18px rgba(0,0,0,0.07);

    transition: all 0.25s ease;

    cursor: pointer;

    min-height: 160px;
}

.card-link:hover .card {
    transform: translateY(-6px);

    box-shadow: 0 10px 30px rgba(79,70,229,0.18);
}


/* ICON */

.card-icon {
    font-size: 30px;

    margin-bottom: 15px;
}

.card h3 {
    margin-bottom: 8px;

    font-size: 21px;
}

.card p {
    color: #777;

    line-height: 1.5;
}


/* NUMBER */

.count {
    font-size: 32px;

    font-weight: bold;

    color: #4f46e5;

    margin-bottom: 5px;
}


/* ================= ACTIONS ================= */

.section-title {
    margin-bottom: 18px;
}

.actions {
    display: grid;

    grid-template-columns: repeat(2, 1fr);

    gap: 20px;
}

.action {
    background: white;

    padding: 25px;

    border-radius: 16px;

    text-decoration: none;

    color: #222;

    box-shadow: 0 4px 18px rgba(0,0,0,0.07);

    transition: 0.2s;
}

.action:hover {
    transform: translateY(-3px);

    box-shadow: 0 10px 25px rgba(0,0,0,0.10);
}

.action h3 {
    color: #4f46e5;

    margin-bottom: 8px;
}

.action p {
    color: #777;
}


/* ================= RESPONSIVE ================= */

@media(max-width: 900px) {

    .sidebar {
        width: 230px;
    }

    .main {
        margin-left: 230px;
        padding: 30px;
    }

    .cards {
        grid-template-columns: 1fr;
    }

    .actions {
        grid-template-columns: 1fr;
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


    <ul class="menu">


        <!-- DASHBOARD -->

        <li>
            <a href="studentDashboard.jsp" class="active">
                🏠 Dashboard
            </a>
        </li>


        <!-- REGISTER COMPLAINT -->

        <li>
            <a href="complaint.jsp">
                📝 Register Complaint
            </a>
        </li>


        <!-- MY COMPLAINTS -->

        <li>
            <a href="myComplaints.jsp">
                📋 My Complaints
            </a>
        </li>


        <!-- COMPLAINT UPDATES -->

        <li>
            <a href="updates.jsp">
                🔔 Complaint Updates
            </a>
        </li>


        <!-- MY PROFILE -->

        <li>
            <a href="profile.jsp">
                👤 My Profile
            </a>
        </li>


        <!-- LOGOUT -->

        <li class="logout">
            <a href="logout">
                🚪 Logout
            </a>
        </li>


    </ul>

</div>


<!-- ================= MAIN CONTENT ================= -->

<div class="main">


    <!-- TOP BAR -->

    <div class="topbar">

        <h1>
            Student Dashboard
        </h1>

        <div class="profile">
            👤 <%= userName %>
        </div>

    </div>


    <!-- ================= WELCOME ================= -->

    <div class="welcome">

        <h2>
            Welcome, <%= userName %> 👋
        </h2>

        <p>
            Manage your campus complaints and track their progress
            from one place.
        </p>

    </div>


    <!-- ================= STATISTICS ================= -->

    <div class="cards">


        <!-- MY COMPLAINTS -->

        <a href="myComplaints.jsp" class="card-link">

            <div class="card">

                <div class="card-icon">
                    📝
                </div>

                <div class="count">
                    <%= totalComplaints %>
                </div>

                <h3>
                    My Complaints
                </h3>

                <p>
                    View all complaints submitted by you.
                </p>

            </div>

        </a>


        <!-- PENDING -->

        <a href="pendingComplaints.jsp" class="card-link">

            <div class="card">

                <div class="card-icon">
                    ⏳
                </div>

                <div class="count">
                    <%= pendingComplaints %>
                </div>

                <h3>
                    Pending
                </h3>

                <p>
                    Complaints waiting for resolution.
                </p>

            </div>

        </a>


        <!-- RESOLVED -->

        <a href="resolvedComplaints.jsp" class="card-link">

            <div class="card">

                <div class="card-icon">
                    ✅
                </div>

                <div class="count">
                    <%= resolvedComplaints %>
                </div>

                <h3>
                    Resolved
                </h3>

                <p>
                    Complaints successfully resolved.
                </p>

            </div>

        </a>


    </div>


    <!-- ================= QUICK ACTIONS ================= -->

    <h2 class="section-title">
        Quick Actions
    </h2>


    <div class="actions">


        <!-- REGISTER COMPLAINT -->

        <a href="complaint.jsp" class="action">

            <h3>
                📝 Register New Complaint
            </h3>

            <p>
                Report an issue related to your campus facilities
                or services.
            </p>

        </a>


        <!-- TRACK COMPLAINT -->

        <a href="myComplaints.jsp" class="action">

            <h3>
                📋 Track My Complaints
            </h3>

            <p>
                Check the status and updates of your submitted complaints.
            </p>

        </a>


    </div>


</div>


</body>

</html>