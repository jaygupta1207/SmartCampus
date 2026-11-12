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

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Complaint Updates - SmartCampus</title>

<style>

/* =========================================================
   GLOBAL
   ========================================================= */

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
   TOP BAR
   ========================================================= */

.topbar {
    display: flex;

    justify-content: space-between;
    align-items: center;

    margin-bottom: 30px;
}

.topbar h1 {
    font-size: 32px;

    color: #111827;
}


/* =========================================================
   PROFILE
   ========================================================= */

.profile {
    background: white;

    padding: 12px 20px;

    border-radius: 12px;

    box-shadow:
        0 3px 15px rgba(0,0,0,0.06);

    font-size: 16px;

    min-width: 160px;

    text-align: center;
}


/* =========================================================
   INTRO
   ========================================================= */

.intro {
    background:
        linear-gradient(
            120deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 25px 30px;

    border-radius: 18px;

    margin-bottom: 30px;

    box-shadow:
        0 8px 25px rgba(79,70,229,0.18);
}

.intro h2 {
    font-size: 23px;

    margin-bottom: 8px;
}

.intro p {
    opacity: 0.9;

    line-height: 1.5;
}


/* =========================================================
   COMPLAINT CARD
   ========================================================= */

.complaint-card {
    background: white;

    padding: 28px;

    border-radius: 20px;

    margin-bottom: 25px;

    box-shadow:
        0 5px 22px rgba(0,0,0,0.07);

    transition: 0.25s;
}

.complaint-card:hover {
    transform: translateY(-3px);

    box-shadow:
        0 10px 30px rgba(0,0,0,0.10);
}


/* =========================================================
   COMPLAINT HEADER
   ========================================================= */

.complaint-header {
    display: flex;

    justify-content: space-between;
    align-items: flex-start;

    margin-bottom: 25px;

    gap: 20px;
}

.complaint-title {
    font-size: 22px;

    font-weight: bold;

    color: #111827;

    margin-bottom: 7px;
}

.complaint-id {
    color: #777;

    font-size: 13px;
}

.current-status {
    padding: 9px 15px;

    border-radius: 20px;

    background: #fff7ed;

    color: #c2410c;

    font-size: 12px;

    font-weight: bold;

    white-space: nowrap;
}


/* =========================================================
   TIMELINE
   ========================================================= */

.timeline {
    position: relative;

    margin-left: 10px;

    padding-left: 35px;
}

.timeline::before {
    content: "";

    position: absolute;

    left: 7px;

    top: 5px;

    bottom: 5px;

    width: 3px;

    background: #e5e7eb;

    border-radius: 5px;
}

.timeline-item {
    position: relative;

    padding-bottom: 28px;
}

.timeline-item:last-child {
    padding-bottom: 0;
}

.timeline-item::before {
    content: "";

    position: absolute;

    left: -34px;

    top: 4px;

    width: 15px;

    height: 15px;

    background: #4f46e5;

    border-radius: 50%;

    border: 4px solid #eef2ff;
}


/* =========================================================
   STATUS
   ========================================================= */

.status {
    display: inline-block;

    padding: 7px 13px;

    border-radius: 20px;

    font-size: 12px;

    font-weight: bold;

    margin-bottom: 8px;
}

.status.PENDING {
    background: #eef2ff;

    color: #4338ca;
}

.status.IN_PROGRESS {
    background: #fff7ed;

    color: #c2410c;
}

.status.RESOLVED {
    background: #dcfce7;

    color: #166534;
}

.status.REJECTED {
    background: #fee2e2;

    color: #991b1b;
}


/* =========================================================
   COMMENT
   ========================================================= */

.comment {
    color: #555;

    line-height: 1.6;

    margin-bottom: 6px;

    font-size: 15px;
}

.update-date {
    color: #999;

    font-size: 12px;
}


/* =========================================================
   EMPTY
   ========================================================= */

.empty {
    background: white;

    padding: 75px 20px;

    border-radius: 20px;

    text-align: center;

    box-shadow:
        0 5px 22px rgba(0,0,0,0.07);
}

.empty-icon {
    font-size: 55px;

    margin-bottom: 20px;
}

.empty h2 {
    margin-bottom: 10px;

    font-size: 24px;
}

.empty p {
    color: #777;

    font-size: 15px;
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

    .complaint-header {
        flex-direction: column;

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

            <a href="resolvedComplaints.jsp">

                ✅ Resolved

            </a>

        </li>


        <!-- COMPLAINT UPDATES -->

        <li>

            <a href="updates.jsp" class="active">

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


<!-- =========================================================
     MAIN
     ========================================================= -->

<div class="main">


    <!-- TOP BAR -->

    <div class="topbar">

        <h1>

            Complaint Updates

        </h1>


        <div class="profile">

            👤 <%= userName %>

        </div>

    </div>


    <!-- =====================================================
         INTRO
         ===================================================== -->

    <div class="intro">

        <h2>

            Track Your Complaint Progress 📊

        </h2>

        <p>

            View the current status and complete update history
            of your submitted complaints.

        </p>

    </div>


<%

    Connection con = null;

    PreparedStatement complaintPs = null;

    PreparedStatement updatePs = null;

    ResultSet complaintRs = null;

    ResultSet updateRs = null;

    boolean hasComplaints = false;


    try {

        con = DBConnection.getConnection();


        /* =====================================================
           GET USER COMPLAINTS
           ===================================================== */

        String complaintSql =

            "SELECT id, title, status " +

            "FROM complaints " +

            "WHERE user_id = ? " +

            "ORDER BY created_at DESC";


        complaintPs =
            con.prepareStatement(complaintSql);

        complaintPs.setLong(1, userId);

        complaintRs =
            complaintPs.executeQuery();


        while (complaintRs.next()) {

            hasComplaints = true;


            long complaintId =
                complaintRs.getLong("id");


            String complaintTitle =
                complaintRs.getString("title");


            String currentStatus =
                complaintRs.getString("status");

%>


    <!-- =====================================================
         COMPLAINT CARD
         ===================================================== -->

    <div class="complaint-card">


        <!-- COMPLAINT HEADER -->

        <div class="complaint-header">


            <div>

                <div class="complaint-title">

                    <%= complaintTitle %>

                </div>


                <div class="complaint-id">

                    Complaint #<%= complaintId %>

                </div>

            </div>


            <div class="current-status">

                CURRENT:

                <%= currentStatus %>

            </div>


        </div>


        <!-- =================================================
             TIMELINE
             ================================================= -->

        <div class="timeline">


<%

            String updateSql =

                "SELECT old_status, new_status, comment, created_at " +

                "FROM complaint_updates " +

                "WHERE complaint_id = ? " +

                "ORDER BY created_at ASC";


            updatePs =
                con.prepareStatement(updateSql);

            updatePs.setLong(1, complaintId);

            updateRs =
                updatePs.executeQuery();


            boolean complaintHasUpdates = false;


            while (updateRs.next()) {

                complaintHasUpdates = true;


                String newStatus =
                    updateRs.getString("new_status");


                String comment =
                    updateRs.getString("comment");

%>


            <!-- TIMELINE ITEM -->

            <div class="timeline-item">


                <span class="status <%= newStatus %>">

                    <%= newStatus %>

                </span>


                <div class="comment">

<%

                if (comment != null &&
                    !comment.trim().isEmpty()) {

%>

                    <strong>

                        Comment:

                    </strong>

                    <%= comment %>

<%

                } else {

%>

                    Status updated by campus authority.

<%

                }

%>

                </div>


                <div class="update-date">

                    📅

                    <%= updateRs.getTimestamp("created_at") %>

                </div>


            </div>


<%

            }


            updateRs.close();

            updateRs = null;


            updatePs.close();

            updatePs = null;


            /* =================================================
               INITIAL STATUS
               ================================================= */

            if (!complaintHasUpdates) {

%>


            <div class="timeline-item">


                <span class="status PENDING">

                    PENDING

                </span>


                <div class="comment">

                    Complaint registered successfully.

                    Waiting for authority action.

                </div>


                <div class="update-date">

                    📋 Initial complaint status

                </div>


            </div>


<%

            }

%>


        </div>


    </div>


<%

        }


        /* =====================================================
           NO COMPLAINTS
           ===================================================== */

        if (!hasComplaints) {

%>


    <div class="empty">


        <div class="empty-icon">

            🔔

        </div>


        <h2>

            No Complaints Yet

        </h2>


        <p>

            You haven't submitted any complaints yet.

        </p>


    </div>


<%

        }


    } catch (Exception e) {

        e.printStackTrace();

%>


    <div class="empty">


        <div class="empty-icon">

            ⚠️

        </div>


        <h2>

            Unable to Load Updates

        </h2>


        <p>

            Something went wrong while loading
            your complaint updates.

        </p>


    </div>


<%

    } finally {


        try {

            if (updateRs != null)

                updateRs.close();

        } catch (Exception e) {}


        try {

            if (complaintRs != null)

                complaintRs.close();

        } catch (Exception e) {}


        try {

            if (updatePs != null)

                updatePs.close();

        } catch (Exception e) {}


        try {

            if (complaintPs != null)

                complaintPs.close();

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