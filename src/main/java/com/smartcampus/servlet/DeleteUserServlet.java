package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.smartcampus.dao.DBConnection;

@WebServlet("/deleteUser")
public class DeleteUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ADMIN CHECK
        if (session == null ||
            !"ADMIN".equals(session.getAttribute("userRole"))) {

            response.sendRedirect("login.jsp");
            return;
        }

        String userIdParam = request.getParameter("userId");

        if (userIdParam == null || userIdParam.trim().isEmpty()) {
            response.sendRedirect("adminUsers.jsp?error=invalidUser");
            return;
        }

        long userId;

        try {
            userId = Long.parseLong(userIdParam);
        } catch (NumberFormatException e) {
            response.sendRedirect("adminUsers.jsp?error=invalidUser");
            return;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement deletePs = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // Check user's role
            String checkSql =
                    "SELECT role, deleted_at " +
                    "FROM users " +
                    "WHERE id=?";

            checkPs = con.prepareStatement(checkSql);
            checkPs.setLong(1, userId);

            rs = checkPs.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(
                        "adminUsers.jsp?error=userNotFound"
                );
                return;
            }

            String role = rs.getString("role");

            // Already in Bin
            if (rs.getTimestamp("deleted_at") != null) {
                response.sendRedirect(
                        "adminUsers.jsp?error=alreadyDeleted"
                );
                return;
            }

            // ADMIN cannot be deleted
            if ("ADMIN".equals(role)) {
                response.sendRedirect(
                        "adminUsers.jsp?error=protected"
                );
                return;
            }

            /*
             * SOFT DELETE
             *
             * Data database se delete nahi hoga.
             * Sirf deleted_at mein current time save hoga.
             */
            String deleteSql =
                    "UPDATE users " +
                    "SET deleted_at=NOW() " +
                    "WHERE id=?";

            deletePs = con.prepareStatement(deleteSql);
            deletePs.setLong(1, userId);

            int rows = deletePs.executeUpdate();

            if (rows > 0) {

                response.sendRedirect(
                        "adminUsers.jsp?success=deleted"
                );

            } else {

                response.sendRedirect(
                        "adminUsers.jsp?error=deleteFailed"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "adminUsers.jsp?error=database"
            );

        } finally {

            try {
                if (rs != null) rs.close();
            } catch (Exception ignored) {}

            try {
                if (checkPs != null) checkPs.close();
            } catch (Exception ignored) {}

            try {
                if (deletePs != null) deletePs.close();
            } catch (Exception ignored) {}

            try {
                if (con != null) con.close();
            } catch (Exception ignored) {}
        }
    }
}