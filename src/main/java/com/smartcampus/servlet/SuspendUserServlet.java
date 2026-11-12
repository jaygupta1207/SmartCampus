package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.smartcampus.dao.DBConnection;

@WebServlet("/suspendUser")
public class SuspendUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        // =====================================================
        // ADMIN SESSION CHECK
        // =====================================================

        HttpSession session =
                request.getSession(false);

        if (session == null ||
            !"ADMIN".equals(session.getAttribute("userRole"))) {

            response.sendRedirect("login.jsp");
            return;
        }

        // =====================================================
        // GET PARAMETERS
        // =====================================================

        String action =
                request.getParameter("action");

        String userIdParam =
                request.getParameter("userId");

        // =====================================================
        // BASIC VALIDATION
        // =====================================================

        if (action == null ||
            userIdParam == null ||
            userIdParam.trim().isEmpty()) {

            response.sendRedirect("adminUsers.jsp");
            return;
        }

        long userId;

        try {

            userId =
                    Long.parseLong(userIdParam);

        } catch (NumberFormatException e) {

            response.sendRedirect("adminUsers.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement ps = null;
        java.sql.ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // =================================================
            // CHECK TARGET USER
            // =================================================

            String checkSql =
                    "SELECT role FROM users WHERE id=?";

            checkPs =
                    con.prepareStatement(checkSql);

            checkPs.setLong(1, userId);

            rs =
                    checkPs.executeQuery();

            if (!rs.next()) {

                response.sendRedirect(
                        "adminUsers.jsp?error=userNotFound"
                );

                return;
            }

            String targetRole =
                    rs.getString("role");

            // Admin account cannot be suspended
            if ("ADMIN".equals(targetRole)) {

                response.sendRedirect(
                        "adminUsers.jsp?error=adminProtected"
                );

                return;
            }

            // =================================================
            // ACTIVATE USER
            // =================================================

            if ("activate".equalsIgnoreCase(action)) {

                String activateSql =
                        "UPDATE users SET " +
                        "is_active=TRUE, " +
                        "suspension_start=NULL, " +
                        "suspension_end=NULL, " +
                        "suspension_until=NULL, " +
                        "suspension_reason=NULL " +
                        "WHERE id=?";

                ps =
                        con.prepareStatement(activateSql);

                ps.setLong(1, userId);

                ps.executeUpdate();

                response.sendRedirect(
                        "adminUsers.jsp?success=activated"
                );

                return;
            }

            // =================================================
            // SUSPEND USER
            // =================================================

            if ("suspend".equalsIgnoreCase(action)) {

                String startDate =
                        request.getParameter("startDate");

                String endDate =
                        request.getParameter("endDate");

                String reason =
                        request.getParameter("reason");

                // -----------------------------
                // Validate dates
                // -----------------------------

                if (startDate == null ||
                    startDate.trim().isEmpty() ||
                    endDate == null ||
                    endDate.trim().isEmpty()) {

                    response.sendRedirect(
                            "adminUsers.jsp?error=invalidDates"
                    );

                    return;
                }

                // -----------------------------
                // Parse date/time
                // -----------------------------

                DateTimeFormatter formatter =
                        DateTimeFormatter.ofPattern(
                                "yyyy-MM-dd'T'HH:mm"
                        );

                LocalDateTime startDateTime;

                LocalDateTime endDateTime;

                try {

                    startDateTime =
                            LocalDateTime.parse(
                                    startDate,
                                    formatter
                            );

                    endDateTime =
                            LocalDateTime.parse(
                                    endDate,
                                    formatter
                            );

                } catch (Exception e) {

                    response.sendRedirect(
                            "adminUsers.jsp?error=invalidDates"
                    );

                    return;
                }

                // =================================================
                // CHECK DATE ORDER
                // =================================================

                if (!endDateTime.isAfter(startDateTime)) {

                    response.sendRedirect(
                            "adminUsers.jsp?error=endBeforeStart"
                    );

                    return;
                }

                // =================================================
                // CHECK START IS NOT TOO OLD
                // =================================================

                LocalDateTime now =
                        LocalDateTime.now();

                if (endDateTime.isBefore(now)) {

                    response.sendRedirect(
                            "adminUsers.jsp?error=expiredSuspension"
                    );

                    return;
                }

                // =================================================
                // REASON
                // =================================================

                if (reason == null) {
                    reason = "";
                }

                reason =
                        reason.trim();

                if (reason.length() > 255) {

                    reason =
                            reason.substring(0, 255);
                }

                // =================================================
                // SAVE SUSPENSION
                // =================================================

                String suspendSql =
                        "UPDATE users SET " +
                        "is_active=FALSE, " +
                        "suspension_start=?, " +
                        "suspension_end=?, " +
                        "suspension_until=?, " +
                        "suspension_reason=? " +
                        "WHERE id=?";

                ps =
                        con.prepareStatement(
                                suspendSql
                        );

                Timestamp startTimestamp =
                        Timestamp.valueOf(
                                startDateTime
                        );

                Timestamp endTimestamp =
                        Timestamp.valueOf(
                                endDateTime
                        );

                ps.setTimestamp(
                        1,
                        startTimestamp
                );

                ps.setTimestamp(
                        2,
                        endTimestamp
                );

                // suspension_until same as suspension_end
                ps.setTimestamp(
                        3,
                        endTimestamp
                );

                ps.setString(
                        4,
                        reason
                );

                ps.setLong(
                        5,
                        userId
                );

                int result =
                        ps.executeUpdate();

                if (result > 0) {

                    response.sendRedirect(
                            "adminUsers.jsp?success=suspended"
                    );

                } else {

                    response.sendRedirect(
                            "adminUsers.jsp?error=suspendFailed"
                    );
                }

                return;
            }

            // =================================================
            // INVALID ACTION
            // =================================================

            response.sendRedirect(
                    "adminUsers.jsp?error=invalidAction"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "adminUsers.jsp?error=database"
            );

        } finally {

            try {
                if (rs != null)
                    rs.close();
            } catch (Exception ignored) {}

            try {
                if (checkPs != null)
                    checkPs.close();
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