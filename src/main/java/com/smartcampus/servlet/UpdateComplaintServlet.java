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

@WebServlet("/updateComplaint")
public class UpdateComplaintServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // Check logged-in user
        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null ||
            session.getAttribute("userRole") == null) {

            response.sendRedirect("login.jsp");
            return;
        }

        String userRole =
                session.getAttribute("userRole").toString();

        // Only MANAGEMENT and ADMIN can update complaints
        if (!"MANAGEMENT".equals(userRole) &&
            !"ADMIN".equals(userRole)) {

            response.sendRedirect("login.jsp");
            return;
        }

        long updatedBy;

        try {

            updatedBy =
                    (Long) session.getAttribute("userId");

        } catch (Exception e) {

            response.sendRedirect("login.jsp");
            return;
        }

        String complaintIdParam =
                request.getParameter("complaintId");

        String newStatus =
                request.getParameter("status");

        String responseText =
                request.getParameter("adminResponse");

        // Trim input
        if (newStatus != null) {
            newStatus = newStatus.trim().toUpperCase();
        }

        if (responseText != null) {
            responseText = responseText.trim();
        }

        // Validate complaint ID
        if (complaintIdParam == null ||
            complaintIdParam.trim().isEmpty()) {

            response.sendRedirect("manageComplaints.jsp");
            return;
        }

        long complaintId;

        try {

            complaintId =
                    Long.parseLong(complaintIdParam);

            // ID must be positive
            if (complaintId <= 0) {

                response.sendRedirect(
                    "manageComplaints.jsp"
                );
                return;
            }

        } catch (NumberFormatException e) {

            response.sendRedirect("manageComplaints.jsp");
            return;
        }

        // Validate status
        if (newStatus == null ||
            newStatus.isEmpty()) {

            response.sendRedirect(
                "complaintDetails.jsp?id=" + complaintId
            );
            return;
        }

        // Allow only valid database status values
        if (!newStatus.equals("PENDING") &&
            !newStatus.equals("IN_PROGRESS") &&
            !newStatus.equals("RESOLVED") &&
            !newStatus.equals("REJECTED")) {

            response.sendRedirect(
                "complaintDetails.jsp?id=" + complaintId
            );
            return;
        }

        Connection con = null;
        PreparedStatement selectPs = null;
        PreparedStatement updatePs = null;
        PreparedStatement historyPs = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // Start transaction
            con.setAutoCommit(false);

            /*
             * Get current complaint status
             */
            String selectSql =
                    "SELECT status " +
                    "FROM complaints " +
                    "WHERE id=?";

            selectPs = con.prepareStatement(selectSql);

            selectPs.setLong(1, complaintId);

            rs = selectPs.executeQuery();

            if (!rs.next()) {

                con.rollback();

                response.sendRedirect(
                    "manageComplaints.jsp"
                );

                return;
            }

            String oldStatus =
                    rs.getString("status");

            /*
             * Update complaint
             */
            String updateSql =
                    "UPDATE complaints " +
                    "SET status=?, admin_response=? " +
                    "WHERE id=?";

            updatePs = con.prepareStatement(updateSql);

            updatePs.setString(1, newStatus);
            updatePs.setString(2, responseText);
            updatePs.setLong(3, complaintId);

            int updated =
                    updatePs.executeUpdate();

            if (updated == 0) {

                con.rollback();

                response.sendRedirect(
                    "complaintUpdateFailed.jsp"
                );

                return;
            }

            /*
             * Save status history
             */
            if (!oldStatus.equals(newStatus)) {

                String historySql =
                        "INSERT INTO complaint_updates " +
                        "(complaint_id, updated_by, old_status, " +
                        "new_status, comment) " +
                        "VALUES (?, ?, ?, ?, ?)";

                historyPs =
                        con.prepareStatement(historySql);

                historyPs.setLong(1, complaintId);
                historyPs.setLong(2, updatedBy);
                historyPs.setString(3, oldStatus);
                historyPs.setString(4, newStatus);
                historyPs.setString(5, responseText);

                historyPs.executeUpdate();
            }

            // Commit transaction
            con.commit();

            // Return to complaint details
            response.sendRedirect(
                "complaintDetails.jsp?id=" + complaintId
            );

        } catch (Exception e) {

            e.printStackTrace();

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception ignored) {}

            response.sendRedirect(
                "complaintUpdateFailed.jsp"
            );

        } finally {

            try {
                if (rs != null)
                    rs.close();
            } catch (Exception ignored) {}

            try {
                if (selectPs != null)
                    selectPs.close();
            } catch (Exception ignored) {}

            try {
                if (updatePs != null)
                    updatePs.close();
            } catch (Exception ignored) {}

            try {
                if (historyPs != null)
                    historyPs.close();
            } catch (Exception ignored) {}

            try {

                if (con != null) {

                    con.setAutoCommit(true);
                    con.close();
                }

            } catch (Exception ignored) {}
        }
    }
}