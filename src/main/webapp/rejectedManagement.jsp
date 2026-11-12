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
%>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>Rejected Complaints - SmartCampus</title>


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


.header-left h1 {

    font-size: 30px;

    font-weight: 700;

    color: #111827;
}


.header-left p {

    color: #6b7280;

    margin-top: 7px;

    font-size: 15px;
}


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
}


.profile small {

    color: #6b7280;

    font-size: 14px;
}


/* =========================
   BANNER
========================= */

.banner {

    background:
        linear-gradient(
            135deg,
            #ef4444,
            #dc2626
        );

    color: white;

    padding: 30px;

    border-radius: 20px;

    margin-bottom: 30px;

    box-shadow:
        0 12px 35px
        rgba(239,68,68,0.20);
}


.banner h2 {

    font-size: 25px;

    margin-bottom: 10px;
}


.banner p {

    color: #fee2e2;

    font-size: 15px;

    line-height: 1.6;
}


/* =========================
   COMPLAINT CARD
========================= */

.complaint-card {

    background: white;

    border-radius: 18px;

    padding: 28px;

    margin-bottom: 25px;

    box-shadow:
        0 5px 20px
        rgba(0,0,0,0.07);

    border-left: 5px solid #ef4444;

    transition: 0.3s;
}


.complaint-card:hover {

    transform: translateY(-3px);

    box-shadow:
        0 10px 30px
        rgba(0,0,0,0.10);
}


/* =========================
   COMPLAINT TOP
========================= */

.complaint-top {

    display: flex;

    justify-content: space-between;

    align-items: center;

    margin-bottom: 18px;
}


.complaint-title {

    font-size: 22px;

    font-weight: 700;

    color: #111827;
}


.complaint-id {

    color: #6b7280;

    font-size: 14px;
}


/* =========================
   BADGES
========================= */

.details {

    display: flex;

    flex-wrap: wrap;

    gap: 10px;

    margin-bottom: 20px;
}


.badge {

    padding: 7px 14px;

    border-radius: 20px;

    font-size: 12px;

    font-weight: 700;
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

    background: #fee2e2;

    color: #b91c1c;
}


/* =========================
   INFO
========================= */

.info {

    color: #374151;

    font-size: 15px;

    margin-bottom: 10px;

    line-height: 1.6;
}


/* =========================
   DESCRIPTION
========================= */

.description {

    background: #f9fafb;

    border-radius: 12px;

    padding: 18px;

    margin-top: 20px;

    margin-bottom: 20px;

    line-height: 1.6;

    color: #374151;
}


.description strong {

    display: block;

    color: #111827;

    margin-bottom: 8px;
}


/* =========================
   MANAGEMENT RESPONSE
========================= */

.response {

    background: #fff7ed;

    border: 1px solid #fed7aa;

    border-radius: 12px;

    padding: 18px;

    margin-top: 18px;
}


.response strong {

    display: block;

    color: #9a3412;

    margin-bottom: 8px;
}


.response p {

    color: #7c2d12;

    line-height: 1.6;
}


/* =========================
   DATE
========================= */

.date {

    color: #9ca3af;

    font-size: 13px;

    margin-top: 18px;
}


/* =========================
   MANAGE BUTTON
========================= */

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

    font-size: 14px;

    font-weight: 600;

    transition: 0.2s;
}


.manage-btn:hover {

    transform: translateY(-2px);

    box-shadow:
        0 7px 18px
        rgba(79,70,229,0.25);
}


/* =========================
   EMPTY
========================= */

.empty {

    background: white;

    border-radius: 18px;

    padding: 60px;

    text-align: center;

    color: #6b7280;

    box-shadow:
        0 5px 20px
        rgba(0,0,0,0.07);
}


.empty-icon {

    font-size: 50px;

    margin-bottom: 15px;
}


.empty h2 {

    color: #374151;

    margin-bottom: 8px;
}


/* =========================
   RESPONSIVE
========================= */

@media (max-width: 900px) {

    .sidebar {

        width: 230px;

        padding: 30px 18px;
    }

    .main {

        margin-left: 230px;

        padding: 25px;
    }

    .complaint-top {

        flex-direction: column;

        align-items: flex-start;

        gap: 8px;
    }
}


@media (max-width: 650px) {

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

        gap: 20px;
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
            <a href="rejectedManagement.jsp"
               class="active">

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
     MAIN
========================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">


        <div class="header-left">

            <h1>
                Rejected Complaints
            </h1>

            <p>
                Complaints rejected by management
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


    <!-- BANNER -->

    <div class="banner">

        <h2>
            ❌ Rejected Complaints
        </h2>

        <p>
            View rejected complaints, review their details
            and manage their status or response.
        </p>

    </div>


<%

    Connection con = null;

    PreparedStatement ps = null;

    ResultSet rs = null;

    boolean hasComplaints = false;


    try {

        con = DBConnection.getConnection();


        String sql =

            "SELECT c.id, c.title, c.description, " +
            "c.category, c.priority, c.status, " +
            "c.location, c.created_at, " +
            "c.admin_response, " +
            "u.name AS submitted_by, " +
            "u.email AS submitted_email, " +
            "u.role AS submitted_role, " +
            "u.department AS submitted_department " +
            "FROM complaints c " +
            "JOIN users u ON c.user_id = u.id " +
            "WHERE c.status = 'REJECTED' " +
            "ORDER BY c.updated_at DESC";


        ps = con.prepareStatement(sql);

        rs = ps.executeQuery();


        while (rs.next()) {

            hasComplaints = true;

%>


    <!-- =========================
         COMPLAINT CARD
    ========================= -->

    <div class="complaint-card">


        <div class="complaint-top">


            <div class="complaint-title">

                <%= rs.getString("title") %>

            </div>


            <div class="complaint-id">

                Complaint #<%= rs.getLong("id") %>

            </div>


        </div>


        <!-- BADGES -->

        <div class="details">


            <span class="badge category">

                <%= rs.getString("category") %>

            </span>


            <span class="badge priority">

                Priority:
                <%= rs.getString("priority") %>

            </span>


            <span class="badge status">

                ❌ REJECTED

            </span>


        </div>


        <!-- SUBMITTED BY -->

        <div class="info">

            👤

            <strong>
                Submitted By:
            </strong>

            <%= rs.getString("submitted_by") %>

        </div>


        <!-- EMAIL -->

        <div class="info">

            📧

            <strong>
                Email:
            </strong>

            <%= rs.getString("submitted_email") %>

        </div>


        <!-- ROLE -->

        <div class="info">

            🎓

            <strong>
                Role:
            </strong>

            <%= rs.getString("submitted_role") %>

        </div>


        <!-- DEPARTMENT -->

        <div class="info">

            🏢

            <strong>
                Department:
            </strong>

            <%= rs.getString("submitted_department") %>

        </div>


        <!-- LOCATION -->

        <div class="info">

            📍

            <strong>
                Location:
            </strong>

            <%= rs.getString("location") %>

        </div>


        <!-- DESCRIPTION -->

        <div class="description">

            <strong>
                📝 Description:
            </strong>

            <%= rs.getString("description") %>

        </div>


        <!-- DATE -->

        <div class="date">

            📅 Submitted:
            <%= rs.getTimestamp("created_at") %>

        </div>


        <!-- RESPONSE -->

        <%
            String responseText =
                rs.getString("admin_response");

            if (responseText != null &&
                !responseText.trim().isEmpty()) {
        %>

            <div class="response">

                <strong>
                    💬 Management Response
                </strong>

                <p>
                    <%= responseText %>
                </p>

            </div>

        <%
            }
        %>


        <!-- MANAGE -->

        <a
            href="complaintDetails.jsp?id=<%= rs.getLong("id") %>"
            class="manage-btn">

            ⚙️ Manage Complaint

        </a>


    </div>


<%
        }


        if (!hasComplaints) {
%>


        <!-- EMPTY -->

        <div class="empty">

            <div class="empty-icon">
                🎉
            </div>

            <h2>
                No Rejected Complaints
            </h2>

            <p>
                There are currently no rejected complaints.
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
                Unable to Load Complaints
            </h2>

            <p>
                Please try again later.
            </p>

        </div>


<%
    } finally {

        try {
            if (rs != null) rs.close();
        } catch (Exception ignored) {}

        try {
            if (ps != null) ps.close();
        } catch (Exception ignored) {}

        try {
            if (con != null) con.close();
        } catch (Exception ignored) {}
    }
%>


</div>


</body>
</html>