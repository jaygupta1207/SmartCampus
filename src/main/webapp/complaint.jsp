<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    // ==========================================
    // SECURITY CHECK
    // ==========================================

    HttpSession currentSession = request.getSession(false);

    // User must be logged in
    if (currentSession == null ||
        currentSession.getAttribute("userId") == null ||
        currentSession.getAttribute("userRole") == null) {

        response.sendRedirect("login.jsp");
        return;
    }

    // Only STUDENT and FACULTY can raise complaints
    String userRole =
            currentSession.getAttribute("userRole").toString();

    if (!"STUDENT".equals(userRole) &&
        !"FACULTY".equals(userRole)) {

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

<title>SmartCampus | Register Complaint</title>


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
    min-height: 100vh;
    background: #f4f6fb;
    color: #222;
}


/* ============================================
   SIDEBAR
============================================ */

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


/* ============================================
   LOGO
============================================ */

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

    padding: 15px 22px;

    color: white;
    text-decoration: none;

    border-radius: 14px;

    font-size: 18px;
    font-weight: 500;

    transition: 0.2s;

    white-space: nowrap;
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


/* ============================================
   MAIN CONTENT
============================================ */

.main {
    margin-left: 300px;

    padding: 40px 50px;

    min-height: 100vh;
}


/* ============================================
   HEADER
============================================ */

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


/* ============================================
   FORM CARD
============================================ */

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


/* ============================================
   FORM
============================================ */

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

    transition: 0.2s;

    background: white;
}

input:focus,
select:focus,
textarea:focus {
    border-color: #4f46e5;

    box-shadow:
        0 0 0 3px rgba(79,70,229,0.10);
}

textarea {
    min-height: 150px;

    resize: vertical;
}


/* ============================================
   BUTTONS
============================================ */

.buttons {
    display: flex;

    gap: 12px;

    margin-top: 10px;
}

.submit-btn {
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

.submit-btn:hover {
    transform: translateY(-1px);

    box-shadow:
        0 8px 20px rgba(79,70,229,0.25);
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


/* ============================================
   INFO
============================================ */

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


/* ============================================
   MOBILE
============================================ */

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


<!-- ============================================
     SIDEBAR
============================================ -->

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

            <a href="complaint.jsp"
               class="active">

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


<!-- ============================================
     MAIN CONTENT
============================================ -->

<div class="main">


    <!-- HEADER -->

    <div class="header">

        <h1>
            Register Complaint
        </h1>

        <p>
            Submit your complaint and our campus authority will review it.
        </p>

    </div>


    <!-- FORM CARD -->

    <div class="form-card">


        <div class="form-title">
            Complaint Details
        </div>


        <form action="submitComplaint"
              method="post">


            <!-- TITLE -->

            <div class="form-group">

                <label>
                    Complaint Title
                </label>

                <input
                    type="text"
                    name="title"
                    placeholder="Enter complaint title"
                    maxlength="150"
                    required>

            </div>


            <!-- CATEGORY + PRIORITY -->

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

                        <option value="ELECTRICAL">
                            Electrical
                        </option>

                        <option value="PLUMBING">
                            Plumbing
                        </option>

                        <option value="CLEANLINESS">
                            Cleanliness
                        </option>

                        <option value="IT">
                            IT / Technical
                        </option>

                        <option value="HOSTEL">
                            Hostel
                        </option>

                        <option value="ACADEMIC">
                            Academic
                        </option>

                        <option value="OTHER">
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

                        <option value="LOW">
                            Low
                        </option>

                        <option value="MEDIUM"
                                selected>
                            Medium
                        </option>

                        <option value="HIGH">
                            High
                        </option>

                        <option value="URGENT">
                            Urgent
                        </option>

                    </select>

                </div>


            </div>


            <!-- LOCATION -->

            <div class="form-group">

                <label>
                    Location
                </label>

                <input
                    type="text"
                    name="location"
                    placeholder="Example: Block A, Room 204"
                    maxlength="200"
                    required>

            </div>


            <!-- DESCRIPTION -->

            <div class="form-group">

                <label>
                    Complaint Description
                </label>

                <textarea
                    name="description"
                    placeholder="Describe your complaint in detail..."
                    required></textarea>

            </div>


            <!-- BUTTONS -->

            <div class="buttons">


                <button
                    type="submit"
                    class="submit-btn">

                    📝 Submit Complaint

                </button>


                <a
                    href="<%= dashboardPage %>"
                    class="cancel-btn">

                    Cancel

                </a>


            </div>


        </form>


        <!-- INFO -->

        <div class="info-box">

            <strong>Note:</strong>

            Please provide accurate information about the issue.

            After submission, you can track the complaint status from

            <b>My Complaints</b>.

        </div>


    </div>


</div>


</body>

</html>