<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection"%>
<%@ page import="java.sql.PreparedStatement"%>
<%@ page import="java.sql.ResultSet"%>
<%@ page import="com.smartcampus.dao.DBConnection"%>

<%
    // =========================================================
    // ADMIN SESSION CHECK
    // =========================================================

    String userRole =
            (String) session.getAttribute("userRole");

    String userName =
            (String) session.getAttribute("userName");

    if (userRole == null ||
        !"ADMIN".equals(userRole)) {

        response.sendRedirect("login.jsp");
        return;
    }
%>


<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Recycle Bin | SmartCampus</title>


    <style>

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;

            font-family:
                Arial,
                Helvetica,
                sans-serif;
        }


        body {
            background: #f4f7fb;
            color: #1f2937;
        }


        /* ================= SIDEBAR ================= */

        .sidebar {

            position: fixed;

            left: 0;
            top: 0;

            width: 280px;
            height: 100vh;

            background: #111827;

            color: white;

            padding: 25px 18px;

            z-index: 1000;
        }


        .logo {

            font-size: 24px;

            font-weight: bold;

            text-align: center;

            margin-bottom: 35px;
        }


        .logo span {
            color: #60a5fa;
        }


        .admin-info {

            background: #1f2937;

            padding: 15px;

            border-radius: 12px;

            margin-bottom: 25px;
        }


        .admin-info h3 {

            font-size: 15px;

            margin-bottom: 5px;
        }


        .admin-info p {

            font-size: 12px;

            color: #9ca3af;
        }


        .menu a {

            display: block;

            text-decoration: none;

            color: #d1d5db;

            padding: 13px 15px;

            margin-bottom: 7px;

            border-radius: 9px;

            font-size: 14px;

            transition: 0.2s;
        }


        .menu a:hover,
        .menu a.active {

            background: #2563eb;

            color: white;
        }


        .logout {

            position: absolute;

            bottom: 25px;

            left: 18px;
            right: 18px;
        }


        .logout a {

            display: block;

            text-align: center;

            background: #dc2626;

            color: white;

            padding: 12px;

            border-radius: 9px;

            text-decoration: none;
        }


        /* ================= MAIN ================= */

        .main {

            margin-left: 280px;

            padding: 35px 40px;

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

            font-size: 28px;
        }


        .header p {

            color: #6b7280;

            margin-top: 6px;
        }


        .admin-badge {

            background: #dbeafe;

            color: #1d4ed8;

            padding: 10px 16px;

            border-radius: 20px;

            font-size: 13px;

            font-weight: bold;
        }


        /* ================= INFO BOX ================= */

        .info-box {

            background: #fff7ed;

            border: 1px solid #fed7aa;

            color: #9a3412;

            padding: 18px 20px;

            border-radius: 12px;

            margin-bottom: 25px;

            line-height: 1.6;
        }


        .info-box strong {

            display: block;

            margin-bottom: 4px;
        }


        /* ================= TABLE ================= */

        .table-box {

            background: white;

            border-radius: 14px;

            box-shadow:
                0 4px 15px rgba(0,0,0,0.05);

            overflow: hidden;
        }


        .table-header {

            padding: 20px;

            border-bottom:
                1px solid #e5e7eb;

            display: flex;

            justify-content: space-between;

            align-items: center;
        }


        .table-header h2 {

            font-size: 19px;
        }


        .back-btn {

            text-decoration: none;

            background: #e5e7eb;

            color: #374151;

            padding: 10px 15px;

            border-radius: 8px;

            font-size: 13px;

            font-weight: bold;
        }


        .back-btn:hover {

            background: #d1d5db;
        }


        .table-wrapper {

            overflow-x: auto;
        }


        table {

            width: 100%;

            border-collapse: collapse;

            min-width: 900px;
        }


        th {

            background: #f8fafc;

            color: #6b7280;

            font-size: 12px;

            text-transform: uppercase;

            padding: 15px;

            text-align: left;

            white-space: nowrap;
        }


        td {

            padding: 15px;

            border-top:
                1px solid #f0f0f0;

            font-size: 13px;

            vertical-align: middle;
        }


        tr:hover {

            background: #f8fafc;
        }


        /* ================= DELETED BADGE ================= */

        .deleted-badge {

            display: inline-block;

            background: #fee2e2;

            color: #b91c1c;

            padding: 6px 10px;

            border-radius: 15px;

            font-size: 11px;

            font-weight: bold;
        }


        /* ================= ACTIONS ================= */

        .action-buttons {

            display: flex;

            gap: 8px;

            flex-wrap: wrap;
        }


        .action-btn {

            border: none;

            padding: 9px 13px;

            border-radius: 7px;

            font-size: 12px;

            cursor: pointer;

            font-weight: 600;
        }


        .restore-btn {

            background: #16a34a;

            color: white;
        }


        .restore-btn:hover {

            background: #15803d;
        }


        .permanent-btn {

            background: #dc2626;

            color: white;
        }


        .permanent-btn:hover {

            background: #b91c1c;
        }


        /* ================= EMPTY ================= */

        .empty {

            text-align: center;

            padding: 60px 30px;

            color: #6b7280;
        }


        .empty-icon {

            font-size: 55px;

            margin-bottom: 15px;
        }


        .empty h3 {

            color: #374151;

            margin-bottom: 8px;
        }


        .empty p {

            font-size: 14px;
        }


        /* ================= RESPONSIVE ================= */

        @media(max-width: 700px) {

            .sidebar {

                position: relative;

                width: 100%;

                height: auto;
            }


            .main {

                margin-left: 0;

                padding: 25px;
            }


            .header {

                flex-direction: column;

                align-items: flex-start;

                gap: 15px;
            }


            .logout {

                position: static;

                margin-top: 20px;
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


    <div class="admin-info">

        <h3>
            <%= userName %>
        </h3>

        <p>
            System Administrator
        </p>

    </div>


    <div class="menu">


        <a href="adminDashboard.jsp">

            🏠 Dashboard

        </a>


        <a href="adminUsers.jsp">

            👥 Manage Users

        </a>


        <a href="adminComplaints.jsp">

            📋 All Complaints

        </a>


        <a href="adminBin.jsp"
           class="active">

            🗑️ Recycle Bin

        </a>


        <a href="profile.jsp">

            👤 My Profile

        </a>


    </div>


    <div class="logout">

        <a href="logout">

            🚪 Logout

        </a>

    </div>

</div>



<!-- ================= MAIN ================= -->

<div class="main">


    <!-- HEADER -->

    <div class="header">


        <div>

            <h1>
                Recycle Bin
            </h1>

            <p>
                Manage deleted users and restore them when required.
            </p>

        </div>


        <div class="admin-badge">

            ADMINISTRATOR

        </div>


    </div>



    <!-- INFO -->

    <div class="info-box">

        <strong>
            🗑️ Deleted Data is Safe
        </strong>

        Deleted users are not immediately removed from the
        database. You can restore them or permanently delete
        them from here.

    </div>



    <!-- ================= TABLE ================= -->

    <div class="table-box">


        <div class="table-header">


            <h2>
                Deleted Users
            </h2>


            <a
                href="adminUsers.jsp"
                class="back-btn">

                ← Manage Users

            </a>


        </div>



        <div class="table-wrapper">


            <table>


                <thead>

                    <tr>

                        <th>ID</th>

                        <th>Name</th>

                        <th>Email</th>

                        <th>Role</th>

                        <th>Deleted At</th>

                        <th>Status</th>

                        <th>Action</th>

                    </tr>

                </thead>


                <tbody>

<%

    Connection con = null;

    PreparedStatement ps = null;

    ResultSet rs = null;

    boolean hasDeletedUsers = false;


    try {

        con =
            DBConnection.getConnection();


        String sql =

            "SELECT id, name, email, role, " +
            "deleted_at " +
            "FROM users " +
            "WHERE deleted_at IS NOT NULL " +
            "ORDER BY deleted_at DESC";


        ps =
            con.prepareStatement(sql);


        rs =
            ps.executeQuery();


        while (rs.next()) {

            hasDeletedUsers = true;


            long id =
                rs.getLong("id");


            String name =
                rs.getString("name");


            String email =
                rs.getString("email");


            String role =
                rs.getString("role");


            String deletedAt =
                rs.getString("deleted_at");

%>


                    <tr>


                        <td>

                            #<%= id %>

                        </td>


                        <td>

                            <strong>

                                <%= name %>

                            </strong>

                        </td>


                        <td>

                            <%= email %>

                        </td>


                        <td>

                            <%= role %>

                        </td>


                        <td>

                            <%= deletedAt %>

                        </td>


                        <td>

                            <span
                                class="deleted-badge">

                                🗑️ In Bin

                            </span>

                        </td>


                        <td>


                            <div
                                class="action-buttons">


                                <!-- RESTORE -->

                                <form
                                    method="post"
                                    action="binUser"
                                    style="display:inline;"
                                    onsubmit="return confirm(
                                        'Restore <%= name.replace("'", "\\'") %>?'
                                    );">


                                    <input
                                        type="hidden"
                                        name="action"
                                        value="restore">


                                    <input
                                        type="hidden"
                                        name="userId"
                                        value="<%= id %>">


                                    <button
                                        type="submit"
                                        class="action-btn restore-btn">

                                        ♻️ Restore

                                    </button>


                                </form>



                                <!-- PERMANENT DELETE -->

                                <form
                                    method="post"
                                    action="binUser"
                                    style="display:inline;"
                                    onsubmit="return confirm(
                                        'WARNING! This will permanently delete <%= name.replace("'", "\\'") %> from the database. Continue?'
                                    );">


                                    <input
                                        type="hidden"
                                        name="action"
                                        value="permanentDelete">


                                    <input
                                        type="hidden"
                                        name="userId"
                                        value="<%= id %>">


                                    <button
                                        type="submit"
                                        class="action-btn permanent-btn">

                                        ❌ Delete Permanently

                                    </button>


                                </form>


                            </div>


                        </td>


                    </tr>


<%

        }


        if (!hasDeletedUsers) {

%>


                    <tr>

                        <td
                            colspan="7"
                            class="empty">


                            <div class="empty-icon">

                                🗑️

                            </div>


                            <h3>

                                Recycle Bin is Empty

                            </h3>


                            <p>

                                No deleted users are currently in the bin.

                            </p>


                        </td>

                    </tr>


<%

        }


    } catch (Exception e) {

        e.printStackTrace();

%>


                    <tr>

                        <td
                            colspan="7"
                            class="empty">

                            ❌ Unable to load deleted users.

                        </td>

                    </tr>


<%

    } finally {


        try {

            if (rs != null) {

                rs.close();

            }

        } catch (Exception ignored) {}


        try {

            if (ps != null) {

                ps.close();

            }

        } catch (Exception ignored) {}


        try {

            if (con != null) {

                con.close();

            }

        } catch (Exception ignored) {}

    }

%>


                </tbody>


            </table>


        </div>

    </div>


</div>


</body>

</html>