<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"
    import="java.sql.*"
    import="com.smartcampus.dao.DBConnection" %>

<%
    // ============================================================
    // SESSION CHECK
    // ============================================================

    if (session == null || session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Long userId = (Long) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    if (userRole == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ============================================================
    // ROLE BASED DASHBOARD
    // ============================================================

    String dashboardPage;

    if ("ADMIN".equals(userRole)) {
        dashboardPage = "adminDashboard.jsp";
    } else if ("FACULTY".equals(userRole)) {
        dashboardPage = "facultyDashboard.jsp";
    } else if ("MANAGEMENT".equals(userRole)) {
        dashboardPage = "managementDashboard.jsp";
    } else {
        dashboardPage = "studentDashboard.jsp";
    }

    // ============================================================
    // USER DATA
    // ============================================================

    String name = "";
    String email = "";
    String phone = "";
    String department = "";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        String sql =
                "SELECT name, email, phone, department " +
                "FROM users WHERE id=?";

        ps = con.prepareStatement(sql);
        ps.setLong(1, userId);

        rs = ps.executeQuery();

        if (rs.next()) {

            name = rs.getString("name");
            email = rs.getString("email");
            phone = rs.getString("phone");
            department = rs.getString("department");

            if (name == null) name = "";
            if (email == null) email = "";
            if (phone == null) phone = "";
            if (department == null) department = "";
        }

    } catch (Exception e) {

        e.printStackTrace();
        response.sendRedirect("profileUpdateDatabaseError.jsp");
        return;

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

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Edit Profile - SmartCampus</title>

    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: #f3f5fb;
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

            background: linear-gradient(
                180deg,
                #4f46e5,
                #7c3aed
            );

            padding: 35px 25px;
            color: white;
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
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        .menu a {
            text-decoration: none;
            color: white;

            padding: 15px 22px;

            font-size: 18px;
            font-weight: 500;

            border-radius: 14px;

            transition: 0.2s ease;
        }

        .menu a:hover {
            background: rgba(255, 255, 255, 0.12);
        }

        .menu a.active {
            background: rgba(255, 255, 255, 0.20);
            color: white;

            box-shadow:
                0 6px 15px rgba(0, 0, 0, 0.12);
        }

        /* =========================================================
           ADMIN SIDEBAR
           ========================================================= */

        .admin-sidebar {
            background: #111827;
            width: 280px;
        }

        .admin-sidebar .logo {
            font-size: 28px;
        }

        .admin-sidebar .logo span {
            color: #818cf8;
        }

        .admin-sidebar .menu a.active {
            background: #4f46e5;
        }

        .admin-sidebar .menu a.logout {
            background: #dc2626;
        }

        /* =========================================================
           MAIN CONTENT
           ========================================================= */

        .main {
            margin-left: 300px;
            padding: 45px 50px;
            min-height: 100vh;
        }

        .admin-main {
            margin-left: 280px;
        }

        .page-title {
            font-size: 38px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .page-subtitle {
            color: #64748b;
            font-size: 18px;
            margin-bottom: 35px;
        }

        /* =========================================================
           EDIT CARD
           ========================================================= */

        .edit-card {
            max-width: 900px;
            margin: 0 auto;

            background: white;

            border-radius: 24px;

            padding: 40px;

            box-shadow:
                0 10px 30px rgba(15, 23, 42, 0.08);
        }

        .card-title {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 30px;
        }

        /* =========================================================
           FORM
           ========================================================= */

        .form-group {
            margin-bottom: 25px;
        }

        .form-group label {
            display: block;

            font-size: 17px;
            font-weight: 700;

            margin-bottom: 10px;
        }

        .form-group input,
        .form-group select {
            width: 100%;

            padding: 15px 18px;

            border: 1px solid #cbd5e1;

            border-radius: 14px;

            font-size: 17px;

            outline: none;

            background: white;

            color: #111827;
        }

        .form-group input:focus,
        .form-group select:focus {
            border-color: #4f46e5;

            box-shadow:
                0 0 0 3px rgba(79, 70, 229, 0.12);
        }

        .form-group input[readonly] {
            background: #f1f5f9;
            color: #64748b;
            cursor: not-allowed;
        }

        /* =========================================================
           BUTTONS
           ========================================================= */

        .buttons {
            display: flex;
            gap: 18px;
            margin-top: 35px;
        }

        .btn {
            flex: 1;

            text-align: center;

            text-decoration: none;

            border: none;

            padding: 16px 20px;

            border-radius: 14px;

            font-size: 18px;

            font-weight: 700;

            cursor: pointer;

            transition: 0.2s ease;
        }

        .btn-cancel {
            background: #eef2f7;
            color: #334155;
        }

        .btn-cancel:hover {
            background: #e2e8f0;
        }

        .btn-save {
            background: linear-gradient(
                90deg,
                #4f46e5,
                #7c3aed
            );

            color: white;
        }

        .btn-save:hover {
            transform: translateY(-1px);

            box-shadow:
                0 8px 20px rgba(79, 70, 229, 0.25);
        }

        /* =========================================================
           RESPONSIVE
           ========================================================= */

        @media (max-width: 900px) {

            .sidebar {
                width: 230px;
            }

            .main {
                margin-left: 230px;
                padding: 30px;
            }

            .admin-main {
                margin-left: 230px;
            }

            .logo {
                font-size: 27px;
                margin-left: 10px;
            }

            .menu a {
                font-size: 16px;
                padding: 13px 15px;
            }
        }

        @media (max-width: 650px) {

            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
            }

            .main,
            .admin-main {
                margin-left: 0;
                padding: 25px;
            }

            .edit-card {
                padding: 25px;
            }

            .buttons {
                flex-direction: column;
            }
        }

    </style>

</head>

<body>

<!-- ============================================================
     SIDEBAR
     ============================================================ -->

<aside class="sidebar <%= "ADMIN".equals(userRole) ? "admin-sidebar" : "" %>">

    <div class="logo">
        Smart<span>Campus</span>
    </div>

    <nav class="menu">

        <!-- Dashboard -->

        <a href="<%= dashboardPage %>">
            Dashboard
        </a>


        <% if ("ADMIN".equals(userRole)) { %>

            <a href="adminUsers.jsp">
                Manage Users
            </a>

            <a href="adminComplaints.jsp">
                Manage Complaints
            </a>

            <a href="profile.jsp" class="active">
                My Profile
            </a>

        <% } else { %>

            <% if ("STUDENT".equals(userRole) ||
                   "FACULTY".equals(userRole)) { %>

                <a href="complaint.jsp">
                    Register Complaint
                </a>

                <a href="myComplaints.jsp">
                    My Complaints
                </a>

                <a href="updates.jsp">
                    Complaint Updates
                </a>

            <% } else if ("MANAGEMENT".equals(userRole)) { %>

                <a href="manageComplaints.jsp">
                    All Complaints
                </a>

                <a href="pendingManagement.jsp">
                    Pending Complaints
                </a>

                <a href="managementInProgress.jsp">
                    In Progress
                </a>

                <a href="resolvedManagement.jsp">
                    Resolved Complaints
                </a>

            <% } %>

            <a href="profile.jsp">
                My Profile
            </a>

        <% } %>


        <!-- Logout -->

        <a href="logout"
           class="<%= "ADMIN".equals(userRole) ? "logout" : "" %>">
            Logout
        </a>

    </nav>

</aside>


<!-- ============================================================
     MAIN
     ============================================================ -->

<main class="main <%= "ADMIN".equals(userRole) ? "admin-main" : "" %>">

    <h1 class="page-title">
        Edit Profile
    </h1>

    <p class="page-subtitle">
        Update your personal information.
    </p>


    <!-- ========================================================
         EDIT PROFILE CARD
         ======================================================== -->

    <div class="edit-card">

        <div class="card-title">
            Personal Information
        </div>


        <form action="updateProfile"
              method="post">


            <!-- FULL NAME -->

            <div class="form-group">

                <label for="name">
                    Full Name
                </label>

                <input
                    type="text"
                    id="name"
                    name="name"
                    value="<%= name %>"
                    maxlength="100"
                    required
                >

            </div>


            <!-- EMAIL -->

            <div class="form-group">

                <label for="email">
                    Email Address
                </label>

                <input
                    type="email"
                    id="email"
                    name="email"
                    value="<%= email %>"
                    readonly
                >

            </div>


            <!-- PHONE -->

            <div class="form-group">

                <label for="phone">
                    Phone Number
                </label>

                <input
                    type="tel"
                    id="phone"
                    name="phone"
                    value="<%= phone %>"
                    maxlength="10"
                    pattern="[6-9][0-9]{9}"
                    title="Enter a valid 10-digit Indian mobile number starting with 6, 7, 8 or 9."
                    required
                >

            </div>


            <!-- DEPARTMENT -->

            <div class="form-group">

                <label for="department">
                    Department
                </label>

                <select
                    id="department"
                    name="department"
                    required
                >

                    <option value="">
                        Select Department
                    </option>

                    <option value="CSE"
                        <%= "CSE".equals(department) ? "selected" : "" %>>
                        Computer Science & Engineering
                    </option>

                    <option value="IoT"
                        <%= "IoT".equals(department) ? "selected" : "" %>>
                        CSE - IoT
                    </option>

                    <option value="AI & DS"
                        <%= "AI & DS".equals(department) ? "selected" : "" %>>
                        AI & DS
                    </option>

                    <option value="ECE"
                        <%= "ECE".equals(department) ? "selected" : "" %>>
                        Electronics & Communication
                    </option>

                    <option value="ME"
                        <%= "ME".equals(department) ? "selected" : "" %>>
                        Mechanical Engineering
                    </option>

                    <option value="CE"
                        <%= "CE".equals(department) ? "selected" : "" %>>
                        Civil Engineering
                    </option>

                    <option value="EE"
                        <%= "EE".equals(department) ? "selected" : "" %>>
                        Electrical Engineering
                    </option>

                    <option value="Other"
                        <%= "Other".equals(department) ? "selected" : "" %>>
                        Other
                    </option>

                </select>

            </div>


            <!-- BUTTONS -->

            <div class="buttons">

                <a href="profile.jsp"
                   class="btn btn-cancel">
                    Cancel
                </a>

                <button
                    type="submit"
                    class="btn btn-save">
                    Save Changes
                </button>

            </div>

        </form>

    </div>

</main>

</body>
</html>