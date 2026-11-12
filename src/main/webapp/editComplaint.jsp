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

    if (session == null ||
        session.getAttribute("userId") == null) {

        response.sendRedirect("login.jsp");
        return;
    }


    // =========================================================
    // GET USER ID
    // =========================================================

    Object userIdObject =
            session.getAttribute("userId");

    long userId;

    try {

        userId =
                Long.parseLong(
                        String.valueOf(userIdObject)
                );

    } catch (Exception e) {

        response.sendRedirect("login.jsp");
        return;
    }


    // =========================================================
    // USER INFORMATION
    // =========================================================

    String userName = "User";

    if (session.getAttribute("userName") != null) {

        userName =
                String.valueOf(
                        session.getAttribute("userName")
                );
    }


    String userRole = "STUDENT";

    if (session.getAttribute("userRole") != null) {

        userRole =
                String.valueOf(
                        session.getAttribute("userRole")
                ).trim().toUpperCase();
    }


    // =========================================================
    // DASHBOARD PAGE
    // =========================================================

    String dashboardPage =
            "studentDashboard.jsp";

    if ("FACULTY".equals(userRole)) {

        dashboardPage =
                "facultyDashboard.jsp";
    }


    // =========================================================
    // COMPLAINT ID
    // =========================================================

    String idParameter =
            request.getParameter("id");


    if (idParameter == null ||
        idParameter.trim().isEmpty()) {

        response.sendRedirect("myComplaints.jsp");
        return;
    }


    long complaintId;

    try {

        complaintId =
                Long.parseLong(
                        idParameter.trim()
                );

    } catch (Exception e) {

        response.sendRedirect("myComplaints.jsp");
        return;
    }


    // =========================================================
    // COMPLAINT DATA
    // =========================================================

    String title = "";
    String category = "";
    String priority = "";
    String location = "";
    String description = "";

    boolean complaintFound = false;


    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;


    try {

        con =
                DBConnection.getConnection();


        // =====================================================
        // ONLY CURRENT USER'S PENDING COMPLAINT
        // =====================================================

        String sql =
                "SELECT id, title, category, priority, " +
                "location, description " +
                "FROM complaints " +
                "WHERE id = ? " +
                "AND user_id = ? " +
                "AND UPPER(TRIM(status)) = 'PENDING'";


        ps =
                con.prepareStatement(sql);


        ps.setLong(1, complaintId);

        ps.setLong(2, userId);


        rs =
                ps.executeQuery();


        if (rs.next()) {

            complaintFound = true;

            title =
                    rs.getString("title");

            category =
                    rs.getString("category");

            priority =
                    rs.getString("priority");

            location =
                    rs.getString("location");

            description =
                    rs.getString("description");
        }


    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {

            if (rs != null) {
                rs.close();
            }

        } catch (Exception e) {
        }


        try {

            if (ps != null) {
                ps.close();
            }

        } catch (Exception e) {
        }


        try {

            if (con != null) {
                con.close();
            }

        } catch (Exception e) {
        }
    }


    // =========================================================
    // COMPLAINT NOT FOUND
    // =========================================================

    if (!complaintFound) {

%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        Complaint Not Found - SmartCampus
    </title>

    <style>

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            background: #f4f6fb;

            display: flex;
            justify-content: center;
            align-items: center;
        }

        .error-box {
            width: 460px;
            max-width: 90%;

            background: white;

            padding: 40px;

            border-radius: 18px;

            text-align: center;

            box-shadow:
                0 5px 20px rgba(0,0,0,0.08);
        }

        .error-icon {
            font-size: 55px;
            margin-bottom: 15px;
        }

        .error-box h2 {
            color: #111827;
            margin-bottom: 12px;
        }

        .error-box p {
            color: #6b7280;
            line-height: 1.6;
        }

        .back-btn {
            display: inline-block;

            margin-top: 22px;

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

            font-weight: 600;
        }

        .back-btn:hover {
            opacity: 0.9;
        }

    </style>

</head>

<body>

    <div class="error-box">

        <div class="error-icon">
            ⚠️
        </div>

        <h2>
            Complaint Not Found
        </h2>

        <p>

            This complaint does not exist,
            does not belong to your account,
            or is no longer pending.

        </p>

        <a
            href="myComplaints.jsp"
            class="back-btn">

            ← Back to My Complaints

        </a>

    </div>

</body>

</html>

<%

        return;
    }

%>


<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        SmartCampus | Edit Complaint
    </title>


    <style>

        /* =====================================================
           RESET
           ===================================================== */

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }


        /* =====================================================
           BODY
           ===================================================== */

        body {
            min-height: 100vh;
            background: #f4f6fb;
            color: #222;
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


        /* =====================================================
           LOGO
           ===================================================== */

        .logo {
            font-size: 34px;
            font-weight: 700;

            margin-bottom: 65px;
            margin-left: 20px;

            white-space: nowrap;
        }

        .logo span {
            color: #c4b5fd;
        }


        /* =====================================================
           MENU
           ===================================================== */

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

            padding: 15px 22px;

            color: white;

            text-decoration: none;

            border-radius: 14px;

            font-size: 18px;

            font-weight: 500;

            transition: 0.2s;
        }

        .menu a:hover {
            background:
                rgba(255,255,255,0.12);
        }

        .menu a.active {
            background:
                rgba(255,255,255,0.20);

            box-shadow:
                0 4px 12px rgba(0,0,0,0.08);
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
           HEADER
           ===================================================== */

        .header {
            margin-bottom: 30px;
        }

        .header h1 {
            font-size: 34px;

            color: #111827;

            margin-bottom: 8px;
        }

        .header p {
            color: #6b7280;

            font-size: 16px;
        }


        /* =====================================================
           USER INFO
           ===================================================== */

        .user-info {
            display: inline-block;

            margin-top: 15px;

            padding: 10px 16px;

            background: white;

            border-radius: 10px;

            color: #374151;

            font-size: 14px;

            box-shadow:
                0 3px 12px rgba(0,0,0,0.05);
        }


        /* =====================================================
           FORM CARD
           ===================================================== */

        .form-card {
            background: white;

            max-width: 900px;

            padding: 35px;

            border-radius: 20px;

            box-shadow:
                0 5px 20px rgba(0,0,0,0.07);
        }

        .form-title {
            font-size: 24px;

            font-weight: 700;

            color: #111827;

            margin-bottom: 25px;
        }


        /* =====================================================
           FORM
           ===================================================== */

        .form-row {
            display: flex;

            gap: 20px;
        }

        .form-group {
            flex: 1;

            margin-bottom: 20px;
        }

        label {
            display: block;

            margin-bottom: 8px;

            font-size: 15px;

            font-weight: 600;

            color: #374151;
        }


        input,
        select,
        textarea {

            width: 100%;

            padding: 13px 14px;

            border: 1px solid #d1d5db;

            border-radius: 10px;

            font-size: 15px;

            outline: none;

            background: white;

            transition: 0.2s;
        }


        input:focus,
        select:focus,
        textarea:focus {

            border-color: #4f46e5;

            box-shadow:
                0 0 0 3px
                rgba(79,70,229,0.10);
        }


        textarea {
            min-height: 150px;

            resize: vertical;
        }


        /* =====================================================
           BUTTONS
           ===================================================== */

        .buttons {
            display: flex;

            gap: 12px;

            margin-top: 10px;
        }


        .update-btn {

            border: none;

            background:
                linear-gradient(
                    90deg,
                    #4f46e5,
                    #7c3aed
                );

            color: white;

            padding: 14px 26px;

            border-radius: 12px;

            font-size: 15px;

            font-weight: 600;

            cursor: pointer;

            transition: 0.2s;
        }


        .update-btn:hover {

            transform: translateY(-1px);

            box-shadow:
                0 8px 20px
                rgba(79,70,229,0.25);
        }


        .cancel-btn {

            text-decoration: none;

            background: #f1f5f9;

            color: #334155;

            padding: 14px 26px;

            border-radius: 12px;

            font-size: 15px;

            font-weight: 600;

            transition: 0.2s;
        }


        .cancel-btn:hover {
            background: #e2e8f0;
        }


        /* =====================================================
           INFO BOX
           ===================================================== */

        .info-box {

            margin-top: 25px;

            background: #eef2ff;

            border-left: 4px solid #4f46e5;

            padding: 16px;

            border-radius: 8px;

            color: #374151;

            font-size: 14px;

            line-height: 1.6;
        }


        /* =====================================================
           MOBILE
           ===================================================== */

        @media (max-width: 800px) {

            .sidebar {

                position: relative;

                width: 100%;

                height: auto;

                padding: 25px 20px;
            }


            .logo {

                margin-left: 10px;

                margin-bottom: 30px;
            }


            .main {

                margin-left: 0;

                padding: 25px;
            }


            .form-row {

                flex-direction: column;

                gap: 0;
            }


            .form-card {

                max-width: 100%;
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

                <a
                    href="myComplaints.jsp"
                    class="active">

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


            <!-- UPDATES -->

            <li>

                <a href="updates.jsp">

                    🔔 Complaint Updates

                </a>

            </li>


            <!-- PROFILE -->

            <li>

                <a href="profile.jsp">

                    👤 My Profile

                </a>

            </li>


            <!-- LOGOUT -->

            <li style="margin-top: 25px;">

                <a href="logout">

                    🚪 Logout

                </a>

            </li>


        </ul>

    </div>


    <!-- =====================================================
         MAIN CONTENT
         ===================================================== -->

    <div class="main">


        <!-- HEADER -->

        <div class="header">

            <h1>
                Edit Complaint
            </h1>


            <p>
                Update the details of your pending complaint.
            </p>


            <div class="user-info">

                👤

                <strong>
                    <%= userName %>
                </strong>

                &nbsp; | &nbsp;

                <%= userRole %>

                &nbsp; | &nbsp;

                Complaint #

                <%= complaintId %>

            </div>

        </div>


        <!-- =================================================
             FORM CARD
             ================================================= -->

        <div class="form-card">


            <div class="form-title">

                Edit Complaint Details

            </div>


            <!-- IMPORTANT:
                 Student/Faculty edit uses EditComplaintServlet
                 NOT the Management updateComplaint servlet.
            -->

            <form
                action="editComplaint"
                method="post">


                <!-- COMPLAINT ID -->

                <input
                    type="hidden"
                    name="complaintId"
                    value="<%= complaintId %>">


                <!-- =================================================
                     TITLE
                     ================================================= -->

                <div class="form-group">

                    <label>
                        Complaint Title
                    </label>


                    <input
                        type="text"
                        name="title"
                        value="<%= title %>"
                        maxlength="150"
                        placeholder="Enter complaint title"
                        required>

                </div>


                <!-- =================================================
                     CATEGORY + PRIORITY
                     ================================================= -->

                <div class="form-row">


                    <!-- CATEGORY -->

                    <div class="form-group">

                        <label>
                            Category
                        </label>


                        <select
                            name="category"
                            required>


                            <option value="">

                                Select Category

                            </option>


                            <option
                                value="ELECTRICAL"
                                <%= "ELECTRICAL".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Electrical

                            </option>


                            <option
                                value="PLUMBING"
                                <%= "PLUMBING".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Plumbing

                            </option>


                            <option
                                value="CLEANLINESS"
                                <%= "CLEANLINESS".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Cleanliness

                            </option>


                            <option
                                value="IT"
                                <%= "IT".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                IT / Technical

                            </option>


                            <option
                                value="HOSTEL"
                                <%= "HOSTEL".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Hostel

                            </option>


                            <option
                                value="ACADEMIC"
                                <%= "ACADEMIC".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Academic

                            </option>


                            <option
                                value="OTHER"
                                <%= "OTHER".equalsIgnoreCase(category)
                                    ? "selected"
                                    : "" %>>

                                Other

                            </option>


                        </select>

                    </div>


                    <!-- PRIORITY -->

                    <div class="form-group">

                        <label>
                            Priority
                        </label>


                        <select
                            name="priority"
                            required>


                            <option
                                value="LOW"
                                <%= "LOW".equalsIgnoreCase(priority)
                                    ? "selected"
                                    : "" %>>

                                Low

                            </option>


                            <option
                                value="MEDIUM"
                                <%= "MEDIUM".equalsIgnoreCase(priority)
                                    ? "selected"
                                    : "" %>>

                                Medium

                            </option>


                            <option
                                value="HIGH"
                                <%= "HIGH".equalsIgnoreCase(priority)
                                    ? "selected"
                                    : "" %>>

                                High

                            </option>


                            <option
                                value="URGENT"
                                <%= "URGENT".equalsIgnoreCase(priority)
                                    ? "selected"
                                    : "" %>>

                                Urgent

                            </option>


                        </select>

                    </div>


                </div>


                <!-- =================================================
                     LOCATION
                     ================================================= -->

                <div class="form-group">

                    <label>
                        Location
                    </label>


                    <input
                        type="text"
                        name="location"
                        value="<%= location %>"
                        maxlength="200"
                        placeholder="Example: Block A, Room 204"
                        required>

                </div>


                <!-- =================================================
                     DESCRIPTION
                     ================================================= -->

                <div class="form-group">

                    <label>
                        Complaint Description
                    </label>


                    <textarea
                        name="description"
                        placeholder="Describe your complaint in detail..."
                        required><%= description %></textarea>

                </div>


                <!-- =================================================
                     BUTTONS
                     ================================================= -->

                <div class="buttons">


                    <button
                        type="submit"
                        class="update-btn">

                        💾 Save Changes

                    </button>


                    <a
                        href="myComplaints.jsp"
                        class="cancel-btn">

                        Cancel

                    </a>


                </div>


            </form>


            <!-- =================================================
                 INFO
                 ================================================= -->

            <div class="info-box">

                <strong>
                    Note:
                </strong>

                You can edit only your own pending complaint.
                Once the complaint is no longer pending,
                editing will not be allowed.

            </div>


        </div>


    </div>


</body>

</html>