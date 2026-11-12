package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.smartcampus.dao.DBConnection;

@WebServlet("/submitComplaint")
public class SubmitComplaintServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        // =========================
        // GET LOGGED-IN USER
        // =========================

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect("login.jsp");
            return;
        }

        Long userId;

        try {

            userId = (Long) session.getAttribute("userId");

        } catch (Exception e) {

            response.sendRedirect("login.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement suspensionPs = null;
        PreparedStatement clearSuspensionPs = null;
        PreparedStatement ps = null;
        ResultSet suspensionRs = null;

        try {

            con = DBConnection.getConnection();

            // =========================
            // CHECK USER SUSPENSION
            // =========================

            String suspensionSql =
                    "SELECT suspension_start, suspension_end, " +
                    "suspension_until " +
                    "FROM users " +
                    "WHERE id=?";

            suspensionPs =
                    con.prepareStatement(suspensionSql);

            suspensionPs.setLong(1, userId);

            suspensionRs =
                    suspensionPs.executeQuery();

            if (!suspensionRs.next()) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );
                return;
            }

            Timestamp suspensionStart =
                    suspensionRs.getTimestamp("suspension_start");

            Timestamp suspensionEnd =
                    suspensionRs.getTimestamp("suspension_end");

            Timestamp suspensionUntil =
                    suspensionRs.getTimestamp("suspension_until");

            long currentTime =
                    System.currentTimeMillis();

            boolean isSuspended = false;

            // =========================
            // CHECK START + END
            // =========================

            if (suspensionEnd != null) {

                boolean started = true;

                if (suspensionStart != null) {

                    started =
                            suspensionStart.getTime()
                            <= currentTime;
                }

                boolean notExpired =
                        suspensionEnd.getTime()
                        > currentTime;

                if (started && notExpired) {

                    isSuspended = true;
                }
            }

            // =========================
            // FALLBACK suspension_until
            // =========================

            if (!isSuspended &&
                suspensionEnd == null &&
                suspensionUntil != null) {

                if (suspensionUntil.getTime()
                        > currentTime) {

                    isSuspended = true;

                } else {

                    // Suspension expired
                    clearSuspensionPs =
                            con.prepareStatement(
                                "UPDATE users SET " +
                                "suspension_until=NULL, " +
                                "suspension_start=NULL, " +
                                "suspension_end=NULL " +
                                "WHERE id=?"
                            );

                    clearSuspensionPs.setLong(1, userId);
                    clearSuspensionPs.executeUpdate();
                }
            }

            // =========================
            // BLOCK SUSPENDED USER
            // =========================

            if (isSuspended) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp?suspended=true"
                );

                return;
            }

            // =========================
            // GET COMPLAINT DETAILS
            // =========================

            String title =
                    request.getParameter("title");

            String category =
                    request.getParameter("category");

            String priority =
                    request.getParameter("priority");

            String location =
                    request.getParameter("location");

            String description =
                    request.getParameter("description");

            // =========================
            // TRIM INPUT
            // =========================

            if (title != null) {
                title = title.trim();
            }

            if (category != null) {
                category =
                        category.trim().toUpperCase();
            }

            if (priority != null) {
                priority =
                        priority.trim().toUpperCase();
            }

            if (location != null) {
                location = location.trim();
            }

            if (description != null) {
                description = description.trim();
            }

            // =========================
            // REQUIRED FIELD VALIDATION
            // =========================

            if (title == null || title.isEmpty() ||

                category == null || category.isEmpty() ||

                priority == null || priority.isEmpty() ||

                location == null || location.isEmpty() ||

                description == null || description.isEmpty()) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );

                return;
            }

            // =========================
            // TITLE LENGTH
            // =========================

            if (title.length() > 150) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );

                return;
            }

            // =========================
            // LOCATION LENGTH
            // =========================

            if (location.length() > 200) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );

                return;
            }

            // =========================
            // CATEGORY VALIDATION
            // =========================

            if (!category.equals("ELECTRICAL") &&

                !category.equals("PLUMBING") &&

                !category.equals("CLEANLINESS") &&

                !category.equals("IT") &&

                !category.equals("HOSTEL") &&

                !category.equals("ACADEMIC") &&

                !category.equals("OTHER")) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );

                return;
            }

            // =========================
            // PRIORITY VALIDATION
            // =========================

            if (!priority.equals("LOW") &&

                !priority.equals("MEDIUM") &&

                !priority.equals("HIGH") &&

                !priority.equals("URGENT")) {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );

                return;
            }

            // =========================
            // INSERT COMPLAINT
            // =========================

            String sql =
                    "INSERT INTO complaints " +
                    "(user_id, title, description, category, " +
                    "priority, location) " +
                    "VALUES (?, ?, ?, ?, ?, ?)";

            ps = con.prepareStatement(sql);

            ps.setLong(1, userId);
            ps.setString(2, title);
            ps.setString(3, description);
            ps.setString(4, category);
            ps.setString(5, priority);
            ps.setString(6, location);

            int result =
                    ps.executeUpdate();

            // =========================
            // SUCCESS
            // =========================

            if (result > 0) {

                response.sendRedirect(
                        "complaintSubmittedSuccessfully.jsp"
                );

            } else {

                response.sendRedirect(
                        "complaintSubmissionFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "complaintDatabaseError.jsp"
            );

        } finally {

            try {
                if (suspensionRs != null)
                    suspensionRs.close();
            } catch (Exception ignored) {}

            try {
                if (suspensionPs != null)
                    suspensionPs.close();
            } catch (Exception ignored) {}

            try {
                if (clearSuspensionPs != null)
                    clearSuspensionPs.close();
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
    }
}