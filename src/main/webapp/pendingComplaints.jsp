<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    // =========================================================
    // SESSION CHECK
    // =========================================================

    Long userId = (Long) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");

    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }


    // =========================================================
    // DASHBOARD ACCORDING TO ROLE
    // =========================================================

    String dashboardPage = "studentDashboard.jsp";

    if ("FACULTY".equals(userRole)) {
        dashboardPage = "facultyDashboard.jsp";
    } 
    else if ("MANAGEMENT".equals(userRole)) {
        dashboardPage = "managementDashboard.jsp";
    }
%>


<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>Pending Complaints - SmartCampus</title>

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
    min-height: 100vh;
}


/* =========================================================
   SIDEBAR
   ========================================================= */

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


/* =========================================================
   LOGO
   ========================================================= */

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


/* =========================================================
   MENU
   ========================================================= */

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

    box-shadow:
        0 4px 12px rgba(0,0,0,0.08);
}


/* =========================================================
   LOGOUT
   ========================================================= */

.logout-area {
    margin: 5px 0;
}

.logout-area a {
    display: block;

    color: white;
    text-decoration: none;

    padding: 15px 22px;

    border-radius: 14px;

    font-size: 18px;

    transition: 0.2s;
}

.logout-area a:hover {
    background: rgba(255,255,255,0.12);
}


/* =========================================================
   MAIN
   ========================================================= */

.main {
    margin-left: 300px;

    padding: 40px 50px;

    min-height: 100vh;
}


/* =========================================================
   HEADER
   ========================================================= */

.header {
    display: flex;

    justify-content: space-between;

    align-items: center;

    margin-bottom: 30px;
}

.header h1 {
    color: #111827;

    font-size: 30px;

    margin-bottom: 6px;
}

.header p {
    color: #6b7280;

    margin-top: 5px;

    font-size: 17px;
}


/* =========================================================
   PROFILE
   ========================================================= */

.profile {
    background: white;

    padding: 12px 20px;

    border-radius: 12px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.08);

    min-width: 170px;

    text-align: center;
}

.profile strong {
    color: #111827;

    font-size: 16px;
}

.profile small {
    color: #6b7280;

    font-size: 14px;
}


/* =========================================================
   MANAGEMENT INFO
   ========================================================= */

.management-info {
    background:
        linear-gradient(
            135deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 25px 30px;

    border-radius: 18px;

    margin-bottom: 25px;

    box-shadow:
        0 10px 30px rgba(79,70,229,0.20);
}

.management-info h2 {
    font-size: 23px;

    margin-bottom: 8px;
}

.management-info p {
    color: #ede9fe;

    line-height: 1.5;
}


/* =========================================================
   COMPLAINT CARD
   ========================================================= */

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


/* =========================================================
   COMPLAINT TOP
   ========================================================= */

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


/* =========================================================
   SUBMITTED BY
   ========================================================= */

.submitted-by {
    background: #f5f3ff;

    border-left: 4px solid #6366f1;

    padding: 12px 15px;

    border-radius: 8px;

    margin-bottom: 15px;

    color: #374151;
}

.submitted-by strong {
    color: #111827;
}


/* =========================================================
   DETAILS
   ========================================================= */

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
    background: #fef3c7;

    color: #92400e;
}

.department {
    background: #ecfdf5;

    color: #047857;
}


/* =========================================================
   LOCATION
   ========================================================= */

.location {
    margin-top: 12px;

    color: #555;

    line-height: 1.5;
}


/* =========================================================
   DESCRIPTION
   ========================================================= */

.description {
    margin-top: 12px;

    color: #555;

    line-height: 1.5;
}


/* =========================================================
   DATE
   ========================================================= */

.date {
    margin-top: 12px;

    font-size: 13px;

    color: #888;
}


/* =========================================================
   MANAGEMENT BUTTON
   ========================================================= */

.manage-btn {
    display: inline-block;

    margin-top: 20px;

    padding: 12px 22px;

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

    transition: 0.3s;
}

.manage-btn:hover {
    transform: translateY(-2px);

    opacity: 0.9;
}


/* =========================================================
   EMPTY
   ========================================================= */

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


/* =========================================================
   BUTTON
   ========================================================= */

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
}

.btn:hover {
    opacity: 0.9;
}


/* =========================================================
   RESPONSIVE
   ========================================================= */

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

    .complaint-top {
        flex-direction: column;
    }
}


@media(max-width: 600px) {

    .sidebar {
        position: relative;

        width: 100%;

        height: auto;

        min-height: 500px;
    }

    .main {
        margin-left: 0;

        padding: 20px;
    }

}

</style>

</head>


<body>


<!-- =========================================================
     SIDEBAR
     ========================================================= -->

<div class="sidebar">


    <!-- LOGO -->

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <ul class="menu">


<%

    // =========================================================
    // MANAGEMENT SIDEBAR
    // =========================================================

    if ("MANAGEMENT".equals(userRole)) {

%>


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


<%

    } else {

%>


        <!-- STUDENT / FACULTY -->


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
            <a href="pendingComplaints.jsp"
               class="active">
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


<%

    }

%>


        <!-- LOGOUT -->

        <li class="logout-area">

            <a href="logout">
                🚪 Logout
            </a>

        </li>


    </ul>

</div>


<!-- =========================================================
     MAIN
     ========================================================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">


        <div>

<%

    if ("MANAGEMENT".equals(userRole)) {

%>

            <h1>
                Pending Complaints
            </h1>

            <p>
                Review complaints waiting for management action
            </p>

<%

    } else {

%>

            <h1>
                My Pending Complaints
            </h1>

            <p>
                Track your complaints that are waiting for resolution
            </p>

<%

    }

%>

        </div>


        <!-- USER PROFILE -->

        <div class="profile">

            👤

            <strong>
                <%= userName %>
            </strong>

            <br>

            <small>
                <%= userRole %>
            </small>

        </div>


    </div>


<%

    // =========================================================
    // MANAGEMENT INFORMATION
    // =========================================================

    if ("MANAGEMENT".equals(userRole)) {

%>


    <div class="management-info">

        <h2>
            ⏳ Pending Complaint Management
        </h2>

        <p>
            These complaints have been submitted by
            students and faculty members and are
            waiting for management action.
        </p>

    </div>


<%

    }

%>


<%

    // =========================================================
    // DATABASE
    // =========================================================

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    boolean hasComplaints = false;


    try {

        con = DBConnection.getConnection();

        String sql;


        /*
         * MANAGEMENT:
         * Show ALL pending complaints.
         *
         * STUDENT/FACULTY:
         * Show only their own pending complaints.
         */


        if ("MANAGEMENT".equals(userRole)) {

            sql =
                "SELECT c.id, c.title, c.description, " +
                "c.category, c.priority, c.status, " +
                "c.location, c.created_at, " +
                "u.name AS user_name, " +
                "u.email AS user_email, " +
                "u.role AS user_role, " +
                "u.department AS user_department " +
                "FROM complaints c " +
                "JOIN users u ON c.user_id = u.id " +
                "WHERE c.status = 'PENDING' " +
                "ORDER BY c.created_at DESC";

            ps = con.prepareStatement(sql);

        } else {

            sql =
                "SELECT id, title, description, " +
                "category, priority, status, " +
                "location, created_at " +
                "FROM complaints " +
                "WHERE user_id = ? " +
                "AND status = 'PENDING' " +
                "ORDER BY created_at DESC";

            ps = con.prepareStatement(sql);

            ps.setLong(1, userId);
        }


        rs = ps.executeQuery();


        // =====================================================
        // DISPLAY COMPLAINTS
        // =====================================================

        while (rs.next()) {

            hasComplaints = true;

%>


    <!-- =====================================================
         COMPLAINT CARD
         ===================================================== -->

    <div class="complaint-card">


        <div class="complaint-top">


            <div class="complaint-title">

                <%= rs.getString("title") %>

            </div>


            <div class="complaint-id">

                Complaint #

                <%= rs.getLong("id") %>

            </div>


        </div>


<%

        // =====================================================
        // MANAGEMENT ONLY - SUBMITTED BY
        // =====================================================

        if ("MANAGEMENT".equals(userRole)) {

%>


        <div class="submitted-by">

            👤

            <strong>
                Submitted By:
            </strong>

            <%= rs.getString("user_name") %>

            &nbsp;&nbsp; | &nbsp;&nbsp;

            <strong>
                Role:
            </strong>

            <%= rs.getString("user_role") %>

            &nbsp;&nbsp; | &nbsp;&nbsp;

            <strong>
                Department:
            </strong>

            <%= rs.getString("user_department") %>

        </div>


<%

        }

%>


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


<%

        if ("MANAGEMENT".equals(userRole)) {

%>


            <span class="badge department">

                <%= rs.getString("user_department") %>

            </span>


<%

        }

%>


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


<%

        // =====================================================
        // MANAGEMENT ACTION
        // =====================================================

        if ("MANAGEMENT".equals(userRole)) {

%>


        <a
            href="complaintDetails.jsp?id=<%= rs.getLong("id") %>"
            class="manage-btn">

            ⚙️ Manage Complaint

        </a>


<%

        }

%>


    </div>


<%

        }


        // =====================================================
        // NO COMPLAINTS
        // =====================================================

        if (!hasComplaints) {

%>


    <div class="empty">


        <div class="empty-icon">
            🎉
        </div>


        <h2>
            No Pending Complaints
        </h2>


        <p>

<%

        if ("MANAGEMENT".equals(userRole)) {

%>

            There are currently no complaints waiting
            for management action.

<%

        } else {

%>

            You don't have any complaints waiting
            for resolution.

<%

        }

%>

        </p>


<%

        if ("MANAGEMENT".equals(userRole)) {

%>


        <a
            href="manageComplaints.jsp"
            class="btn">

            View All Complaints

        </a>


<%

        } else {

%>


        <a
            href="myComplaints.jsp"
            class="btn">

            View All Complaints

        </a>


<%

        }

%>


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