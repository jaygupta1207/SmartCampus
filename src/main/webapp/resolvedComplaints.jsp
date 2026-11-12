<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    Long userId = (Long) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");

    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Role-based dashboard
    String dashboardPage;

    if ("FACULTY".equals(userRole)) {
        dashboardPage = "facultyDashboard.jsp";
    } else {
        dashboardPage = "studentDashboard.jsp";
    }
%>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>Resolved Complaints - SmartCampus</title>

<style>

/* ================= GLOBAL ================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    background: #f4f6fb;
    color: #222;
    min-height: 100vh;
}


/* ================= SIDEBAR ================= */

.sidebar {
    position: fixed;
    left: 0;
    top: 0;
    width: 300px;
    height: 100vh;

    background: linear-gradient(
        180deg,
        #4f46e5,
        #7c3aed
    );

    color: white;
    padding: 35px 25px;
    overflow-y: auto;
}


/* ================= LOGO ================= */

.logo {
    font-size: 34px;
    font-weight: bold;
    margin-bottom: 65px;
    padding-left: 20px;
    white-space: nowrap;
}

.logo span {
    color: #c4b5fd;
}


/* ================= MENU ================= */

.menu {
    list-style: none;
    padding: 0;
    margin: 0;
}

.menu li {
    margin: 5px 0;
}

.menu a {
    display: block;
    padding: 15px 22px;

    color: white;
    text-decoration: none;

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

    box-shadow:
        0 4px 12px rgba(0,0,0,0.08);
}


/* ================= LOGOUT ================= */

.logout-area {
    margin: 5px 0;
}

.logout-area a {
    display: block;

    padding: 15px 22px;

    color: white;
    text-decoration: none;

    border-radius: 14px;

    font-size: 18px;

    transition: 0.2s;
}

.logout-area a:hover {
    background: rgba(255,255,255,0.12);
}


/* ================= MAIN ================= */

.main {
    margin-left: 300px;
    padding: 40px 50px;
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
    font-size: 30px;
    color: #111827;
}


/* ================= PROFILE ================= */

.profile {
    background: white;

    padding: 12px 20px;

    border-radius: 12px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.08);

    min-width: 160px;

    text-align: center;
}


/* ================= COMPLAINT CARD ================= */

.complaint-card {
    background: white;

    padding: 25px;

    border-radius: 18px;

    margin-bottom: 20px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);

    transition: 0.3s;
}

.complaint-card:hover {
    transform: translateY(-3px);

    box-shadow:
        0 10px 28px rgba(0,0,0,0.10);
}


/* ================= COMPLAINT TOP ================= */

.complaint-top {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;

    gap: 20px;

    margin-bottom: 15px;
}

.complaint-title {
    font-size: 21px;
    font-weight: bold;

    color: #111827;
}

.complaint-id {
    color: #777;
    font-size: 13px;

    white-space: nowrap;
}


/* ================= DETAILS ================= */

.details {
    display: flex;

    gap: 10px;

    flex-wrap: wrap;

    margin-bottom: 15px;
}

.badge {
    padding: 7px 12px;

    border-radius: 20px;

    font-size: 12px;

    font-weight: bold;
}

.category {
    background: #eef2ff;
    color: #4338ca;
}

.priority {
    background: #fff7ed;
    color: #c2410c;
}

.status {
    background: #dcfce7;
    color: #166534;
}


/* ================= LOCATION / DESCRIPTION / DATE ================= */

.location,
.description,
.date {
    margin-top: 12px;

    color: #555;

    line-height: 1.5;
}

.date {
    font-size: 13px;
    color: #888;
}


/* ================= EMPTY ================= */

.empty {
    background: white;

    border-radius: 18px;

    padding: 70px 20px;

    text-align: center;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);
}

.empty-icon {
    font-size: 55px;

    margin-bottom: 20px;
}

.empty h2 {
    margin-bottom: 10px;

    color: #111827;
}

.empty p {
    color: #777;

    font-size: 17px;
}


/* ================= BUTTON ================= */

.btn {
    display: inline-block;

    margin-top: 20px;

    padding: 13px 25px;

    background:
        linear-gradient(
            90deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    text-decoration: none;

    border-radius: 10px;

    font-weight: bold;

    transition: 0.2s;
}

.btn:hover {
    opacity: 0.9;

    transform: translateY(-2px);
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

    .header {
        flex-direction: column;

        align-items: flex-start;

        gap: 15px;
    }
}


@media(max-width: 600px) {

    .sidebar {
        position: relative;

        width: 100%;

        height: auto;

        min-height: 600px;
    }

    .main {
        margin-left: 0;

        padding: 20px;
    }

    .complaint-top {
        flex-direction: column;

        align-items: flex-start;
    }
}

</style>

</head>


<body>


<!-- ================= SIDEBAR ================= -->

<div class="sidebar">


    <!-- LOGO -->

    <div class="logo">

        Smart<span>Campus</span>

    </div>


    <!-- MENU -->

    <ul class="menu">


        <!-- DASHBOARD -->

        <li>

            <a href="<%= dashboardPage %>">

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


        <!-- PENDING -->

        <li>

            <a href="pendingComplaints.jsp">

                ⏳ Pending

            </a>

        </li>


        <!-- RESOLVED -->

        <li>

            <a href="resolvedComplaints.jsp" class="active">

                ✅ Resolved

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

        <li class="logout-area">

            <a href="logout">

                🚪 Logout

            </a>

        </li>


    </ul>

</div>



<!-- ================= MAIN ================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">

        <h1>

            Resolved Complaints

        </h1>


        <!-- USER PROFILE -->

        <div class="profile">

            👤 <%= userName %>

        </div>

    </div>



<%

    Connection con = null;

    PreparedStatement ps = null;

    ResultSet rs = null;

    boolean hasComplaints = false;


    try {

        con = DBConnection.getConnection();


        String sql =
            "SELECT id, title, description, category, priority, " +
            "status, location, created_at " +
            "FROM complaints " +
            "WHERE user_id = ? AND status = 'RESOLVED' " +
            "ORDER BY created_at DESC";


        ps = con.prepareStatement(sql);

        ps.setLong(1, userId);

        rs = ps.executeQuery();


        while (rs.next()) {

            hasComplaints = true;

%>


        <!-- ================= COMPLAINT CARD ================= -->

        <div class="complaint-card">


            <!-- TOP -->

            <div class="complaint-top">


                <div class="complaint-title">

                    <%= rs.getString("title") %>

                </div>


                <div class="complaint-id">

                    Complaint #

                    <%= rs.getLong("id") %>

                </div>


            </div>


            <!-- DETAILS -->

            <div class="details">


                <span class="badge category">

                    <%= rs.getString("category") %>

                </span>


                <span class="badge priority">

                    Priority:

                    <%= rs.getString("priority") %>

                </span>


                <span class="badge status">

                    <%= rs.getString("status") %>

                </span>


            </div>


            <!-- LOCATION -->

            <div class="location">

                📍

                <strong>

                    Location:

                </strong>

                <%= rs.getString("location") %>

            </div>


            <!-- DESCRIPTION -->

            <div class="description">

                <strong>

                    Description:

                </strong>

                <br>

                <%= rs.getString("description") %>

            </div>


            <!-- DATE -->

            <div class="date">

                📅 Submitted:

                <%= rs.getTimestamp("created_at") %>

            </div>


        </div>


<%

        }


        // ================= NO COMPLAINTS =================

        if (!hasComplaints) {

%>


        <div class="empty">


            <div class="empty-icon">

                ✅

            </div>


            <h2>

                No Resolved Complaints

            </h2>


            <p>

                You don't have any resolved complaints yet.

            </p>


            <a
                href="myComplaints.jsp"
                class="btn">

                View All Complaints

            </a>


        </div>


<%

        }


    } catch (Exception e) {

%>


        <div class="empty">


            <div class="empty-icon">

                ⚠️

            </div>


            <h2>

                Unable to Load Complaints

            </h2>


            <p>

                Something went wrong while loading complaints.

            </p>


        </div>


<%

        e.printStackTrace();


    } finally {


        try {

            if (rs != null)
                rs.close();

        } catch (Exception e) {}


        try {

            if (ps != null)
                ps.close();

        } catch (Exception e) {}


        try {

            if (con != null)
                con.close();

        } catch (Exception e) {}

    }

%>


</div>


</body>

</html>