<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");

    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!"MANAGEMENT".equals(userRole)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>Resolved Complaints - SmartCampus</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    background: #f4f6fb;
    color: #111827;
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
    text-align: left;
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

    padding: 0;
    margin: 0;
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

    transition: 0.25s ease;
}

.menu a:hover {
    background: rgba(255,255,255,0.12);
}

.menu a.active {
    background: rgba(255,255,255,0.20);

    color: white;

    box-shadow:
        0 5px 15px rgba(0,0,0,0.08);
}


/* LOGOUT */

.logout-item {
    margin-top: auto;
}

.logout-item a {
    background: transparent !important;
    color: white !important;
    text-decoration: none !important;
    box-shadow: none !important;
}

.logout-item a:hover {
    background: rgba(255,255,255,0.12) !important;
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

.header-left h1 {
    font-size: 34px;
    font-weight: 700;

    margin-bottom: 8px;

    color: #111827;
}

.header-left p {
    color: #6b7280;

    font-size: 17px;
}


/* PROFILE */

.profile {
    background: white;

    padding: 15px 22px;

    border-radius: 14px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.08);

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


/* ================= BANNER ================= */

.banner {
    background:
        linear-gradient(
            135deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 30px;

    border-radius: 20px;

    margin-bottom: 30px;

    box-shadow:
        0 10px 30px rgba(79,70,229,0.25);
}

.banner h2 {
    font-size: 27px;
    font-weight: 700;

    margin-bottom: 10px;
}

.banner p {
    color: #ede9fe;

    font-size: 16px;

    line-height: 1.5;
}


/* ================= COMPLAINT CARD ================= */

.complaint-card {
    background: white;

    padding: 28px;

    border-radius: 18px;

    margin-bottom: 22px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);

    border-left: 5px solid #22c55e;
}


/* TOP */

.complaint-top {
    display: flex;

    justify-content: space-between;

    align-items: flex-start;

    margin-bottom: 18px;
}

.complaint-title {
    font-size: 23px;

    font-weight: 700;

    color: #111827;
}

.complaint-id {
    color: #6b7280;

    font-size: 14px;
}


/* ================= BADGES ================= */

.details {
    display: flex;

    gap: 10px;

    flex-wrap: wrap;

    margin-bottom: 20px;
}

.badge {
    padding: 7px 13px;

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
    background: #dcfce7;

    color: #166534;
}


/* ================= INFORMATION ================= */

.info-grid {
    display: grid;

    grid-template-columns:
        repeat(2, 1fr);

    gap: 15px;

    margin-bottom: 18px;
}

.info-box {
    background: #f9fafb;

    padding: 14px 16px;

    border-radius: 10px;

    border: 1px solid #e5e7eb;
}

.info-label {
    font-size: 12px;

    color: #6b7280;

    margin-bottom: 5px;

    font-weight: 700;
}

.info-value {
    font-size: 15px;

    color: #111827;
}


/* ================= DESCRIPTION ================= */

.description {
    margin-top: 15px;

    padding: 17px;

    background: #f9fafb;

    border-radius: 12px;

    line-height: 1.6;

    color: #374151;

    font-size: 15px;
}

.description strong {
    color: #111827;
}


/* ================= DATE ================= */

.date {
    margin-top: 15px;

    color: #9ca3af;

    font-size: 13px;
}


/* ================= RESPONSE ================= */

.response {
    margin-top: 18px;

    padding: 17px;

    background: #f0fdf4;

    border-radius: 12px;

    border: 1px solid #bbf7d0;

    line-height: 1.6;

    color: #374151;

    font-size: 15px;
}

.response-title {
    font-weight: 700;

    color: #166534;

    margin-bottom: 7px;
}

.response-text {
    color: #374151;

    line-height: 1.6;
}


/* ================= BUTTON ================= */

.action-area {
    margin-top: 22px;

    display: flex;

    justify-content: flex-end;
}

.view-btn {
    display: inline-block;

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

    font-weight: 700;

    transition: 0.3s;
}

.view-btn:hover {
    transform: translateY(-2px);

    box-shadow:
        0 7px 18px rgba(79,70,229,0.25);
}


/* ================= EMPTY ================= */

.empty {
    background: white;

    padding: 70px 30px;

    border-radius: 18px;

    text-align: center;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);
}

.empty-icon {
    font-size: 55px;

    margin-bottom: 20px;
}

.empty h2 {
    font-size: 24px;

    margin-bottom: 10px;
}

.empty p {
    color: #6b7280;

    font-size: 15px;
}


/* ================= RESPONSIVE ================= */

@media(max-width: 900px) {

    .sidebar {
        width: 230px;

        padding: 30px 18px;
    }

    .main {
        margin-left: 230px;

        padding: 30px;
    }

    .info-grid {
        grid-template-columns: 1fr;
    }
}

@media(max-width: 650px) {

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

    .complaint-top {
        flex-direction: column;

        gap: 8px;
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

            <a href="resolvedManagement.jsp"
               class="active">

                ✅ Resolved Complaints

            </a>

        </li>


        <!-- REJECTED -->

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



<!-- ================= MAIN ================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">


        <div class="header-left">

            <h1>

                Resolved Complaints

            </h1>


            <p>

                Complaints successfully resolved by management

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

            ✅ Resolved Complaints

        </h2>


        <p>

            View complaints that have been successfully resolved

            and review the actions taken by the management team.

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

            "c.category, c.priority, c.status, c.location, " +

            "c.created_at, c.admin_response, " +

            "u.name AS submitted_by, " +

            "u.email AS submitted_email, " +

            "u.role AS submitted_role, " +

            "u.department AS submitted_department " +

            "FROM complaints c " +

            "JOIN users u ON c.user_id = u.id " +

            "WHERE c.status = 'RESOLVED' " +

            "ORDER BY c.updated_at DESC";


        ps = con.prepareStatement(sql);

        rs = ps.executeQuery();


        while (rs.next()) {

            hasComplaints = true;

%>


    <!-- ================= COMPLAINT CARD ================= -->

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

                ✅ RESOLVED

            </span>


        </div>



        <!-- INFORMATION -->

        <div class="info-grid">


            <div class="info-box">

                <div class="info-label">

                    SUBMITTED BY

                </div>


                <div class="info-value">

                    👤

                    <strong>

                        <%= rs.getString("submitted_by") %>

                    </strong>

                </div>

            </div>



            <div class="info-box">

                <div class="info-label">

                    EMAIL

                </div>


                <div class="info-value">

                    📧

                    <%= rs.getString("submitted_email") %>

                </div>

            </div>



            <div class="info-box">

                <div class="info-label">

                    ROLE

                </div>


                <div class="info-value">

                    🎓

                    <%= rs.getString("submitted_role") %>

                </div>

            </div>



            <div class="info-box">

                <div class="info-label">

                    DEPARTMENT

                </div>


                <div class="info-value">

                    🏢

                    <%= rs.getString("submitted_department") %>

                </div>

            </div>



            <div class="info-box">

                <div class="info-label">

                    LOCATION

                </div>


                <div class="info-value">

                    📍

                    <%= rs.getString("location") %>

                </div>

            </div>


        </div>



        <!-- DESCRIPTION -->

        <div class="description">

            📝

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

        String responseText =

            rs.getString("admin_response");


        if (responseText != null &&

            !responseText.trim().isEmpty()) {

%>


        <!-- RESPONSE -->

        <div class="response">


            <div class="response-title">

                💬 Management Response

            </div>


            <div class="response-text">

                <%= responseText %>

            </div>


        </div>


<%

        }

%>


        <!-- BUTTON -->

        <div class="action-area">


            <a

                href="complaintDetails.jsp?id=<%= rs.getLong("id") %>"

                class="view-btn">


                View Complaint Details →


            </a>


        </div>


    </div>


<%

        }


        if (!hasComplaints) {

%>


    <!-- EMPTY STATE -->

    <div class="empty">


        <div class="empty-icon">

            🎉

        </div>


        <h2>

            No Resolved Complaints

        </h2>


        <p>

            There are currently no resolved complaints.

        </p>


    </div>


<%

        }


    } catch (Exception e) {

%>


    <!-- ERROR STATE -->

    <div class="empty">


        <div class="empty-icon">

            ⚠️

        </div>


        <h2>

            Unable to Load Complaints

        </h2>


        <p>

            Something went wrong while loading resolved complaints.

        </p>


    </div>


<%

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