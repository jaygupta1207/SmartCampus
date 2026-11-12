<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.smartcampus.dao.DBConnection" %>

<%!
    // HTML escaping - basic XSS protection
    public String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    // =====================================================
    // SESSION SECURITY
    // =====================================================

    HttpSession currentSession = request.getSession(false);

    if (currentSession == null ||
        currentSession.getAttribute("userId") == null ||
        currentSession.getAttribute("userRole") == null) {

        response.sendRedirect("login.jsp");
        return;
    }


    String userRole =
            currentSession.getAttribute("userRole").toString();

    String userName =
            currentSession.getAttribute("userName") != null
            ? currentSession.getAttribute("userName").toString()
            : "User";


    // =====================================================
    // ROLE SECURITY
    // Only MANAGEMENT and ADMIN allowed
    // =====================================================

    if (!"MANAGEMENT".equals(userRole) &&
        !"ADMIN".equals(userRole)) {

        response.sendRedirect("login.jsp");
        return;
    }


    // =====================================================
    // COMPLAINT ID VALIDATION
    // =====================================================

    String idParam = request.getParameter("id");

    if (idParam == null || idParam.trim().isEmpty()) {

        if ("ADMIN".equals(userRole)) {
            response.sendRedirect("adminComplaints.jsp");
        } else {
            response.sendRedirect("manageComplaints.jsp");
        }

        return;
    }


    long complaintId;

    try {

        complaintId = Long.parseLong(idParam);

        if (complaintId <= 0) {

            if ("ADMIN".equals(userRole)) {
                response.sendRedirect("adminComplaints.jsp");
            } else {
                response.sendRedirect("manageComplaints.jsp");
            }

            return;
        }

    } catch (NumberFormatException e) {

        if ("ADMIN".equals(userRole)) {
            response.sendRedirect("adminComplaints.jsp");
        } else {
            response.sendRedirect("manageComplaints.jsp");
        }

        return;
    }


    // =====================================================
    // DATABASE VARIABLES
    // =====================================================

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    String title = "";
    String description = "";
    String category = "";
    String priority = "";
    String status = "";
    String location = "";
    String createdAt = "";

    String submittedBy = "";
    String userEmail = "";
    String submittedRole = "";
    String department = "";

    String adminResponse = "";

    boolean complaintFound = false;


    // =====================================================
    // FETCH COMPLAINT
    // =====================================================

    try {

        con = DBConnection.getConnection();

        String sql =
            "SELECT c.id, c.title, c.description, c.category, " +
            "c.priority, c.status, c.location, c.created_at, " +
            "c.admin_response, " +
            "u.name AS user_name, " +
            "u.email AS user_email, " +
            "u.role AS user_role, " +
            "u.department " +
            "FROM complaints c " +
            "JOIN users u ON c.user_id = u.id " +
            "WHERE c.id = ?";

        ps = con.prepareStatement(sql);

        ps.setLong(1, complaintId);

        rs = ps.executeQuery();


        if (rs.next()) {

            complaintFound = true;

            title =
                rs.getString("title");

            description =
                rs.getString("description");

            category =
                rs.getString("category");

            priority =
                rs.getString("priority");

            status =
                rs.getString("status");

            location =
                rs.getString("location");

            createdAt =
                rs.getString("created_at");

            adminResponse =
                rs.getString("admin_response");

            submittedBy =
                rs.getString("user_name");

            userEmail =
                rs.getString("user_email");

            submittedRole =
                rs.getString("user_role");

            department =
                rs.getString("department");
        }


    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (rs != null)
                rs.close();
        } catch (Exception ignored) {}

        try {
            if (ps != null)
                ps.close();
        } catch (Exception ignored) {}

        try {
            if (con != null)
                con.close();
        } catch (Exception ignored) {}
    }


    // =====================================================
    // BACK LINK
    // =====================================================

    String backPage;

    if ("ADMIN".equals(userRole)) {

        backPage = "adminComplaints.jsp";

    } else {

        backPage = "manageComplaints.jsp";
    }

%>


<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>SmartCampus - Complaint Details</title>


<style>

/* =====================================================
   RESET
   ===================================================== */

* {

    margin: 0;

    padding: 0;

    box-sizing: border-box;

    font-family: Arial, Helvetica, sans-serif;
}


body {

    background: #f5f7fb;

    color: #111827;
}


/* =====================================================
   SIDEBAR
   ===================================================== */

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

    display: flex;

    flex-direction: column;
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

    padding: 15px 22px;

    color: white;

    text-decoration: none;

    font-size: 18px;

    font-weight: 500;

    border-radius: 14px;

    transition: 0.2s;
}


.menu a:hover {

    background: rgba(255,255,255,0.12);
}


.menu a.active {

    background: rgba(255,255,255,0.20);

    color: white;

    box-shadow:
        0 5px 15px rgba(0,0,0,0.12);
}


/* =====================================================
   MAIN
   ===================================================== */

.main {

    margin-left: 300px;

    padding: 40px 50px;

    min-height: 100vh;
}


/* =====================================================
   TOPBAR
   ===================================================== */

.topbar {

    display: flex;

    justify-content: space-between;

    align-items: center;

    margin-bottom: 30px;
}


.topbar h1 {

    font-size: 32px;

    color: #111827;

    margin-bottom: 5px;
}


.topbar p {

    color: #6b7280;

    font-size: 16px;
}


.profile-box {

    background: white;

    padding: 14px 22px;

    border-radius: 15px;

    box-shadow:
        0 8px 25px rgba(0,0,0,0.08);

    min-width: 190px;
}


.profile-box strong {

    font-size: 16px;
}


.profile-box small {

    color: #6b7280;

    font-size: 14px;
}


/* =====================================================
   PAGE HEADER
   ===================================================== */

.page-header {

    background: linear-gradient(
        135deg,
        #4f46e5,
        #7c3aed
    );

    color: white;

    padding: 28px 35px;

    border-radius: 20px;

    margin-bottom: 30px;

    box-shadow:
        0 10px 25px rgba(79,70,229,0.20);
}


.page-header h2 {

    font-size: 28px;

    margin-bottom: 8px;
}


.page-header p {

    font-size: 16px;

    color: #ede9fe;
}


/* =====================================================
   DETAILS CARD
   ===================================================== */

.details-container {

    background: white;

    padding: 35px;

    border-radius: 22px;

    box-shadow:
        0 8px 30px rgba(0,0,0,0.07);
}


.details-title {

    font-size: 23px;

    font-weight: 600;

    margin-bottom: 28px;
}


.info-grid {

    display: grid;

    grid-template-columns: 1fr 1fr;

    gap: 20px;
}


.info-box {

    background: #f9fafb;

    border: 1px solid #e5e7eb;

    padding: 20px;

    border-radius: 14px;
}


.info-box.full {

    grid-column: 1 / -1;
}


.info-label {

    font-size: 13px;

    font-weight: 600;

    color: #64748b;

    margin-bottom: 9px;

    text-transform: uppercase;
}


.info-value {

    font-size: 17px;

    color: #111827;

    font-weight: 500;

    word-break: break-word;
}


.description {

    line-height: 1.7;

    white-space: pre-wrap;
}


/* =====================================================
   STATUS
   ===================================================== */

.status {

    display: inline-block;

    padding: 7px 15px;

    border-radius: 20px;

    font-size: 13px;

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


/* =====================================================
   PRIORITY
   ===================================================== */

.priority-low {

    color: #16a34a;

    font-weight: 700;
}


.priority-medium {

    color: #d97706;

    font-weight: 700;
}


.priority-high {

    color: #ea580c;

    font-weight: 700;
}


.priority-urgent {

    color: #dc2626;

    font-weight: 700;
}


/* =====================================================
   MANAGEMENT SECTION
   ===================================================== */

.management-section {

    margin-top: 35px;

    padding-top: 30px;

    border-top: 1px solid #e5e7eb;
}


.management-section h3 {

    font-size: 22px;

    margin-bottom: 8px;
}


.management-section > p {

    color: #6b7280;

    margin-bottom: 25px;

    line-height: 1.5;
}


/* =====================================================
   CURRENT RESPONSE
   ===================================================== */

.current-response {

    background: #f5f3ff;

    border: 1px solid #ddd6fe;

    border-radius: 14px;

    padding: 20px;

    margin-bottom: 25px;
}


.current-response h4 {

    color: #4c1d95;

    margin-bottom: 10px;

    font-size: 15px;
}


.current-response p {

    color: #374151;

    line-height: 1.6;

    white-space: pre-wrap;
}


/* =====================================================
   UPDATE FORM
   ===================================================== */

.update-form {

    background: #f9fafb;

    border: 1px solid #e5e7eb;

    border-radius: 15px;

    padding: 25px;
}


.form-group {

    margin-bottom: 22px;
}


.form-group label {

    display: block;

    font-size: 14px;

    font-weight: 600;

    color: #374151;

    margin-bottom: 9px;
}


.form-group select,
.form-group textarea {

    width: 100%;

    padding: 13px 15px;

    border: 1px solid #d1d5db;

    border-radius: 10px;

    background: white;

    color: #111827;

    font-size: 15px;

    outline: none;

    transition: 0.2s;
}


.form-group select:focus,
.form-group textarea:focus {

    border-color: #6366f1;

    box-shadow:
        0 0 0 3px rgba(99,102,241,0.12);
}


.form-group textarea {

    min-height: 120px;

    resize: vertical;

    line-height: 1.5;
}


.update-btn {

    border: none;

    padding: 13px 24px;

    border-radius: 10px;

    background: linear-gradient(
        90deg,
        #4f46e5,
        #7c3aed
    );

    color: white;

    font-size: 15px;

    font-weight: 600;

    cursor: pointer;

    transition: 0.2s;
}


.update-btn:hover {

    transform: translateY(-1px);

    box-shadow:
        0 8px 20px rgba(79,70,229,0.25);
}


/* =====================================================
   BACK BUTTON
   ===================================================== */

.back-area {

    margin-top: 25px;
}


.back-btn {

    display: inline-block;

    padding: 13px 22px;

    border-radius: 10px;

    background: #4f46e5;

    color: white;

    text-decoration: none;

    font-size: 15px;

    font-weight: 600;

    transition: 0.2s;
}


.back-btn:hover {

    background: #3730a3;
}


/* =====================================================
   NOT FOUND
   ===================================================== */

.not-found {

    background: white;

    padding: 70px 30px;

    border-radius: 20px;

    text-align: center;

    box-shadow:
        0 8px 30px rgba(0,0,0,0.07);
}


.not-found .icon {

    font-size: 55px;

    margin-bottom: 18px;
}


.not-found h2 {

    font-size: 26px;

    margin-bottom: 10px;
}


.not-found p {

    color: #6b7280;

    margin-bottom: 25px;
}


/* =====================================================
   RESPONSIVE
   ===================================================== */

@media (max-width: 900px) {

    .sidebar {

        width: 240px;
    }

    .main {

        margin-left: 240px;

        padding: 30px;
    }

    .info-grid {

        grid-template-columns: 1fr;
    }

    .info-box.full {

        grid-column: auto;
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

    .topbar {

        flex-direction: column;

        align-items: flex-start;

        gap: 15px;
    }

}

</style>

</head>


<body>


<!-- =====================================================
     SIDEBAR
     ===================================================== -->

<div class="sidebar">

    <div class="logo">

        Smart<span>Campus</span>

    </div>


    <ul class="menu">


        <% if ("ADMIN".equals(userRole)) { %>


            <li>

                <a href="adminDashboard.jsp">

                    🏠 Dashboard

                </a>

            </li>


            <li>

                <a href="adminComplaints.jsp"
                   class="active">

                    📋 All Complaints

                </a>

            </li>


            <li>

                <a href="adminUsers.jsp">

                    👥 Users

                </a>

            </li>


            <li>

                <a href="profile.jsp">

                    👤 My Profile

                </a>

            </li>


        <% } else { %>


            <li>

                <a href="managementDashboard.jsp">

                    🏠 Dashboard

                </a>

            </li>


            <li>

                <a href="manageComplaints.jsp"
                   class="active">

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


        <% } %>


        <li>

            <a href="logout">

                🚪 Logout

            </a>

        </li>


    </ul>

</div>


<!-- =====================================================
     MAIN
     ===================================================== -->

<div class="main">


    <div class="topbar">

        <div>

            <h1>

                Complaint Details

            </h1>


            <p>

                Review and manage complaint information

            </p>

        </div>


        <div class="profile-box">

            👤

            <strong>

                <%= escapeHtml(userName) %>

            </strong>

            <br>


            <small>

                <%= "ADMIN".equals(userRole)
                    ? "Administrator"
                    : "Management" %>

            </small>

        </div>

    </div>


<%

    if (complaintFound) {


        // Status CSS class

        String statusClass = "pending";

        if ("IN_PROGRESS".equals(status)) {

            statusClass = "progress";

        } else if ("RESOLVED".equals(status)) {

            statusClass = "resolved";

        } else if ("REJECTED".equals(status)) {

            statusClass = "rejected";

        }


        // Priority CSS class

        String priorityClass = "priority-medium";

        if ("LOW".equals(priority)) {

            priorityClass = "priority-low";

        } else if ("HIGH".equals(priority)) {

            priorityClass = "priority-high";

        } else if ("URGENT".equals(priority)) {

            priorityClass = "priority-urgent";

        }

%>


    <!-- =================================================
         PAGE HEADER
         ================================================= -->

    <div class="page-header">

        <h2>

            Complaint #<%= complaintId %>

        </h2>


        <p>

            Submitted by

            <%= escapeHtml(submittedBy) %>

        </p>

    </div>


    <!-- =================================================
         DETAILS
         ================================================= -->

    <div class="details-container">


        <div class="details-title">

            📋 Complaint Information

        </div>


        <div class="info-grid">


            <!-- SUBMITTED BY -->

            <div class="info-box">

                <div class="info-label">

                    Submitted By

                </div>


                <div class="info-value">

                    <%= escapeHtml(submittedBy) %>

                </div>

            </div>


            <!-- EMAIL -->

            <div class="info-box">

                <div class="info-label">

                    Email

                </div>


                <div class="info-value">

                    <%= escapeHtml(userEmail) %>

                </div>

            </div>


            <!-- ROLE -->

            <div class="info-box">

                <div class="info-label">

                    Role

                </div>


                <div class="info-value">

                    <%= escapeHtml(submittedRole) %>

                </div>

            </div>


            <!-- DEPARTMENT -->

            <div class="info-box">

                <div class="info-label">

                    Department

                </div>


                <div class="info-value">

                    <%= department != null &&
                        !department.trim().isEmpty()
                        ? escapeHtml(department)
                        : "-" %>

                </div>

            </div>


            <!-- TITLE -->

            <div class="info-box full">

                <div class="info-label">

                    Complaint Title

                </div>


                <div class="info-value">

                    <%= escapeHtml(title) %>

                </div>

            </div>


            <!-- DESCRIPTION -->

            <div class="info-box full">

                <div class="info-label">

                    Description

                </div>


                <div class="info-value description">

                    <%= escapeHtml(description) %>

                </div>

            </div>


            <!-- CATEGORY -->

            <div class="info-box">

                <div class="info-label">

                    Category

                </div>


                <div class="info-value">

                    <%= escapeHtml(category) %>

                </div>

            </div>


            <!-- PRIORITY -->

            <div class="info-box">

                <div class="info-label">

                    Priority

                </div>


                <div class="info-value <%= priorityClass %>">

                    <%= escapeHtml(priority) %>

                </div>

            </div>


            <!-- LOCATION -->

            <div class="info-box">

                <div class="info-label">

                    Location

                </div>


                <div class="info-value">

                    📍 <%= escapeHtml(location) %>

                </div>

            </div>


            <!-- CURRENT STATUS -->

            <div class="info-box">

                <div class="info-label">

                    Current Status

                </div>


                <div class="info-value">

                    <span class="status <%= statusClass %>">

                        <%= escapeHtml(
                            status.replace("_", " ")
                        ) %>

                    </span>

                </div>

            </div>


            <!-- SUBMITTED ON -->

            <div class="info-box full">

                <div class="info-label">

                    Submitted On

                </div>


                <div class="info-value">

                    <%= escapeHtml(createdAt) %>

                </div>

            </div>


        </div>


        <!-- =================================================
             MANAGEMENT SECTION
             ================================================= -->

        <div class="management-section">


            <h3>

                ⚙️ Complaint Management

            </h3>


            <p>

                Update the complaint status and add a management response.

            </p>


            <!-- =============================================
                 CURRENT MANAGEMENT RESPONSE
                 ============================================= -->

            <% if (adminResponse != null &&
                   !adminResponse.trim().isEmpty()) { %>


                <div class="current-response">

                    <h4>

                        Previous Management Response

                    </h4>


                    <p>

                        <%= escapeHtml(adminResponse) %>

                    </p>

                </div>


            <% } %>


            <!-- =============================================
                 UPDATE FORM
                 ============================================= -->

            <form action="updateComplaint"
                  method="post"
                  class="update-form">


                <!-- Complaint ID -->

                <input type="hidden"
                       name="complaintId"
                       value="<%= complaintId %>">


                <!-- STATUS -->

                <div class="form-group">

                    <label for="status">

                        Complaint Status

                    </label>


                    <select id="status"
                            name="status"
                            required>


                        <option value="PENDING"
                            <%= "PENDING".equals(status)
                                ? "selected"
                                : "" %>>

                            Pending

                        </option>


                        <option value="IN_PROGRESS"
                            <%= "IN_PROGRESS".equals(status)
                                ? "selected"
                                : "" %>>

                            In Progress

                        </option>


                        <option value="RESOLVED"
                            <%= "RESOLVED".equals(status)
                                ? "selected"
                                : "" %>>

                            Resolved

                        </option>


                        <option value="REJECTED"
                            <%= "REJECTED".equals(status)
                                ? "selected"
                                : "" %>>

                            Rejected

                        </option>


                    </select>

                </div>


                <!-- RESPONSE -->

                <div class="form-group">

                    <label for="adminResponse">

                        Management Response

                    </label>


                    <textarea id="adminResponse"
                              name="adminResponse"
                              maxlength="2000"
                              placeholder="Write a response or update for this complaint..."><%= escapeHtml(adminResponse) %></textarea>

                </div>


                <!-- UPDATE BUTTON -->

                <button type="submit"
                        class="update-btn">

                    💾 Update Complaint

                </button>


            </form>


            <!-- BACK -->

            <div class="back-area">

                <a href="<%= backPage %>"
                   class="back-btn">

                    ← Back to Complaints

                </a>

            </div>


        </div>


    </div>


<%

    } else {

%>


    <!-- =================================================
         NOT FOUND
         ================================================= -->

    <div class="not-found">

        <div class="icon">

            🔍

        </div>


        <h2>

            Complaint Not Found

        </h2>


        <p>

            The requested complaint does not exist

            or has been removed.

        </p>


        <a href="<%= backPage %>"
           class="back-btn">

            ← Back to Complaints

        </a>

    </div>


<%

    }

%>


</div>


</body>

</html>