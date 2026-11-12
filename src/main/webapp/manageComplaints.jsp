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

    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String userRole =
            (String) session.getAttribute("userRole");

    String userName =
            (String) session.getAttribute("userName");


    // =========================================================
    // MANAGEMENT ONLY
    // =========================================================

    if (!"MANAGEMENT".equals(userRole)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>SmartCampus - All Complaints</title>

<style>

/* =========================================================
   GLOBAL
   ========================================================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    background: #f4f6fb;
    color: #111827;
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


/* =========================================================
   LOGO
   ========================================================= */

.logo {
    font-size: 34px;
    font-weight: 700;
    text-align: left;
    margin-left: 20px;
    margin-bottom: 65px;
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


/* =========================================================
   LOGOUT
   ========================================================= */

.logout-area {
    position: static;
    width: 100%;
    margin-top: 0;
}

.logout-area a {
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
    font-size: 34px;
    font-weight: 700;
    color: #111827;

    margin-bottom: 8px;
}

.topbar p {
    color: #6b7280;
    font-size: 17px;
}


/* =========================================================
   PROFILE
   ========================================================= */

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


/* =========================================================
   PAGE HEADER
   ========================================================= */

.page-header {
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

.page-header h2 {
    margin-bottom: 10px;

    font-size: 27px;
    font-weight: 700;
}

.page-header p {
    color: #ede9fe;

    font-size: 16px;
    line-height: 1.5;
}


/* =========================================================
   TABLE CONTAINER
   ========================================================= */

.table-container {
    background: white;

    border-radius: 18px;

    padding: 28px;

    box-shadow:
        0 5px 20px rgba(0,0,0,0.07);

    overflow-x: auto;
}

.table-title {
    font-size: 22px;
    font-weight: 500;

    color: #111827;

    margin-bottom: 20px;
}


/* =========================================================
   TABLE
   ========================================================= */

table {
    width: 100%;
    border-collapse: collapse;

    min-width: 1100px;
}

thead {
    background: #f3f4f6;
}

th {
    padding: 15px 12px;

    text-align: left;

    font-size: 13px;

    color: #374151;

    white-space: nowrap;

    font-weight: 700;
}

td {
    padding: 15px 12px;

    border-top: 1px solid #e5e7eb;

    font-size: 13px;

    color: #4b5563;

    vertical-align: middle;
}

tr:hover {
    background: #f9fafb;
}


/* =========================================================
   STATUS
   ========================================================= */

.status {
    display: inline-block;

    padding: 6px 10px;

    border-radius: 20px;

    font-size: 11px;
    font-weight: 700;
}

.pending {
    background: #fef3c7;
    color: #92400e;
}

.progress {
    background: #dbeafe;
    color: #1e40af;
}

.resolved {
    background: #dcfce7;
    color: #166534;
}

.rejected {
    background: #fee2e2;
    color: #991b1b;
}


/* =========================================================
   PRIORITY
   ========================================================= */

.priority {
    font-weight: 700;
}

.low {
    color: #16a34a;
}

.medium {
    color: #d97706;
}

.high {
    color: #ea580c;
}

.urgent {
    color: #dc2626;
}


/* =========================================================
   VIEW BUTTON
   ========================================================= */

.view-btn {
    display: inline-block;

    padding: 9px 16px;

    background:
        linear-gradient(
            90deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    text-decoration: none;

    border-radius: 9px;

    font-size: 13px;
    font-weight: 700;

    transition: 0.25s ease;
}

.view-btn:hover {
    transform: translateY(-2px);

    box-shadow:
        0 7px 18px rgba(79,70,229,0.25);
}


/* =========================================================
   EMPTY
   ========================================================= */

.empty {
    text-align: center;

    padding: 60px 20px;

    color: #6b7280;
}

.empty-icon {
    font-size: 50px;
    margin-bottom: 15px;
}

.empty h3 {
    color: #111827;

    margin-bottom: 8px;

    font-size: 22px;
}


/* =========================================================
   RESPONSIVE
   ========================================================= */

@media(max-width: 900px) {

    .sidebar {
        width: 230px;
        padding: 30px 18px;
    }

    .main {
        margin-left: 230px;
        padding: 30px;
    }

    .logo {
        font-size: 30px;
        margin-left: 10px;
    }

    .menu a,
    .logout-area a {
        font-size: 17px;
        padding: 14px 18px;
    }
}

@media(max-width: 650px) {

    .sidebar {
        position: relative;
        width: 100%;
        height: auto;
        min-height: auto;
    }

    .main {
        margin-left: 0;
        padding: 20px;
    }

    .topbar {
        flex-direction: column;
        align-items: flex-start;
        gap: 15px;
    }

    .profile {
        width: 100%;
    }
}

</style>

</head>


<body>


<!-- =========================================================
     SIDEBAR
     ========================================================= -->

<div class="sidebar">

    <div class="logo">
        Smart<span>Campus</span>
    </div>


    <ul class="menu">


        <!-- DASHBOARD -->
        <li>
            <a href="managementDashboard.jsp">
                🏠 Dashboard
            </a>
        </li>


        <!-- ALL COMPLAINTS -->
        <li>
            <a
                href="manageComplaints.jsp"
                class="active">
                📋 All Complaints
            </a>
        </li>


        <!-- PENDING -->
        <li>
            <a href="pendingManagement.jsp">
                ⏳ Pending Complaints
            </a>
        </li>


        <!-- IN PROGRESS -->
        <li>
            <a href="managementInProgress.jsp">
                🔄 In Progress
            </a>
        </li>


        <!-- RESOLVED -->
        <li>
            <a href="resolvedManagement.jsp">
                ✅ Resolved Complaints
            </a>
        </li>


        <!-- REJECTED -->
        <li>
            <a href="rejectedManagement.jsp">
                ❌ Rejected Complaints
            </a>
        </li>


        <!-- PROFILE -->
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

        <div>

            <h1>
                All Complaints
            </h1>

            <p>
                View and manage campus complaints
            </p>

        </div>


        <div class="profile">

            👤

            <strong>
                <%= userName %>
            </strong>

            <br>

            <small>
                MANAGEMENT
            </small>

        </div>

    </div>



    <!-- PAGE HEADER -->

    <div class="page-header">

        <h2>
            Complaint Management
        </h2>

        <p>
            Review complaints submitted by students
            and faculty members.
        </p>

    </div>



    <!-- TABLE -->

    <div class="table-container">

        <div class="table-title">
            📋 All Registered Complaints
        </div>


<%

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    boolean hasComplaints = false;

    try {

        con = DBConnection.getConnection();


        String sql =
            "SELECT c.id, c.title, c.category, c.priority, " +
            "c.status, c.location, c.created_at, " +
            "u.name AS user_name, " +
            "u.email AS user_email, " +
            "u.role AS user_role, " +
            "u.department " +
            "FROM complaints c " +
            "JOIN users u ON c.user_id = u.id " +
            "ORDER BY c.created_at DESC";


        ps = con.prepareStatement(sql);

        rs = ps.executeQuery();

%>


        <table>

            <thead>

                <tr>

                    <th>ID</th>

                    <th>Submitted By</th>

                    <th>Role</th>

                    <th>Department</th>

                    <th>Title</th>

                    <th>Category</th>

                    <th>Priority</th>

                    <th>Location</th>

                    <th>Status</th>

                    <th>Date</th>

                    <th>Action</th>

                </tr>

            </thead>


            <tbody>


<%

        while (rs.next()) {

            hasComplaints = true;


            long complaintId =
                    rs.getLong("id");


            String title =
                    rs.getString("title");


            String category =
                    rs.getString("category");


            String priority =
                    rs.getString("priority");


            String status =
                    rs.getString("status");


            String location =
                    rs.getString("location");


            String submittedBy =
                    rs.getString("user_name");


            String submittedRole =
                    rs.getString("user_role");


            String department =
                    rs.getString("department");


            String createdAt =
                    rs.getString("created_at");


            // STATUS CLASS

            String statusClass = "pending";


            if ("IN_PROGRESS".equals(status)) {

                statusClass = "progress";

            }

            else if ("RESOLVED".equals(status)) {

                statusClass = "resolved";

            }

            else if ("REJECTED".equals(status)) {

                statusClass = "rejected";

            }


            // PRIORITY CLASS

            String priorityClass = "medium";


            if ("LOW".equals(priority)) {

                priorityClass = "low";

            }

            else if ("HIGH".equals(priority)) {

                priorityClass = "high";

            }

            else if ("URGENT".equals(priority)) {

                priorityClass = "urgent";

            }

%>


                <tr>


                    <!-- ID -->

                    <td>
                        #<%= complaintId %>
                    </td>


                    <!-- SUBMITTED BY -->

                    <td>

                        <strong>
                            <%= submittedBy %>
                        </strong>

                    </td>


                    <!-- ROLE -->

                    <td>
                        <%= submittedRole %>
                    </td>


                    <!-- DEPARTMENT -->

                    <td>

                        <%= department != null
                            ? department
                            : "-" %>

                    </td>


                    <!-- TITLE -->

                    <td>

                        <strong>
                            <%= title %>
                        </strong>

                    </td>


                    <!-- CATEGORY -->

                    <td>
                        <%= category %>
                    </td>


                    <!-- PRIORITY -->

                    <td>

                        <span
                            class="priority <%= priorityClass %>">

                            <%= priority %>

                        </span>

                    </td>


                    <!-- LOCATION -->

                    <td>
                        <%= location %>
                    </td>


                    <!-- STATUS -->

                    <td>

                        <span
                            class="status <%= statusClass %>">

                            <%= status.replace("_", " ") %>

                        </span>

                    </td>


                    <!-- DATE -->

                    <td>
                        <%= createdAt %>
                    </td>


                    <!-- ACTION -->

                    <td>

                        <a
                            href="complaintDetails.jsp?id=<%= complaintId %>"
                            class="view-btn">

                            View

                        </a>

                    </td>


                </tr>


<%

        }

%>


            </tbody>

        </table>


<%

        // =====================================================
        // NO COMPLAINTS
        // =====================================================

        if (!hasComplaints) {

%>


        <div class="empty">

            <div class="empty-icon">
                📭
            </div>

            <h3>
                No Complaints Yet
            </h3>

            <p>
                There are currently no complaints
                in the system.
            </p>

        </div>


<%

        }


    }

    catch (Exception e) {

%>


        <div class="empty">

            <div class="empty-icon">
                ⚠️
            </div>

            <h3>
                Unable to Load Complaints
            </h3>

            <p>
                Please try again later.
            </p>

        </div>


<%

    }

    finally {


        try {

            if (rs != null)
                rs.close();

        }
        catch (Exception e) {}


        try {

            if (ps != null)
                ps.close();

        }
        catch (Exception e) {}


        try {

            if (con != null)
                con.close();

        }
        catch (Exception e) {}

    }

%>


    </div>

</div>


</body>

</html>