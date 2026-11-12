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

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // =========================
        // CLEAN INPUT
        // =========================

        if (email != null) {
            email = email.trim().toLowerCase();
        }

        if (role != null) {
            role = role.trim().toUpperCase();
        }

        // =========================
        // BASIC VALIDATION
        // =========================

        if (email == null ||
            email.isEmpty() ||
            password == null ||
            password.isEmpty() ||
            role == null ||
            role.isEmpty()) {

            response.sendRedirect("loginFailed.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        PreparedStatement updatePs = null;
        PreparedStatement clearSuspensionPs = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // =========================
            // GET USER
            // =========================

            String sql =
                    "SELECT id, name, email, password, role, " +
                    "suspension_start, suspension_end, suspension_until, " +
                    "deleted_at " +
                    "FROM users " +
                    "WHERE email=? " +
                    "AND role=? " +
                    "AND email_verified=TRUE";

            ps = con.prepareStatement(sql);

            ps.setString(1, email);
            ps.setString(2, role);

            rs = ps.executeQuery();

            if (!rs.next()) {

                response.sendRedirect("loginFailed.jsp");
                return;
            }

            long userId = rs.getLong("id");

            String name = rs.getString("name");
            String userEmail = rs.getString("email");
            String storedPassword = rs.getString("password");
            String userRole = rs.getString("role");

            Timestamp suspensionStart =
                    rs.getTimestamp("suspension_start");

            Timestamp suspensionEnd =
                    rs.getTimestamp("suspension_end");

            Timestamp suspensionUntil =
                    rs.getTimestamp("suspension_until");

            Timestamp deletedAt =
                    rs.getTimestamp("deleted_at");


            // =========================
            // CHECK RECYCLE BIN
            // =========================

            if (deletedAt != null) {

                response.sendRedirect(
                        "loginFailed.jsp?deleted=true"
                );

                return;
            }


            // =========================
            // PASSWORD CHECK
            // =========================

            boolean passwordCorrect = false;

            if (storedPassword != null &&
                (storedPassword.startsWith("$2a$") ||
                 storedPassword.startsWith("$2b$") ||
                 storedPassword.startsWith("$2y$"))) {

                passwordCorrect =
                        BCrypt.checkpw(
                                password,
                                storedPassword
                        );

            } else {

                // Old plain-text password support

                passwordCorrect =
                        password.equals(storedPassword);

                // Automatically upgrade to BCrypt

                if (passwordCorrect) {

                    String newHashedPassword =
                            BCrypt.hashpw(
                                    password,
                                    BCrypt.gensalt(12)
                            );

                    String updateSql =
                            "UPDATE users SET password=? WHERE id=?";

                    updatePs =
                            con.prepareStatement(updateSql);

                    updatePs.setString(
                            1,
                            newHashedPassword
                    );

                    updatePs.setLong(
                            2,
                            userId
                    );

                    updatePs.executeUpdate();
                }
            }


            // =========================
            // WRONG PASSWORD
            // =========================

            if (!passwordCorrect) {

                response.sendRedirect(
                        "loginFailed.jsp"
                );

                return;
            }


            // =========================
            // CHECK SUSPENSION
            // =========================

            boolean isSuspended = false;

            Timestamp activeSuspensionEnd = null;

            long currentTime =
                    System.currentTimeMillis();


            /*
             * Priority:
             * suspension_start + suspension_end
             */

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

                    activeSuspensionEnd =
                            suspensionEnd;
                }
            }


            /*
             * Fallback:
             * suspension_until
             */

            if (!isSuspended &&
                suspensionEnd == null &&
                suspensionUntil != null) {

                if (suspensionUntil.getTime()
                        > currentTime) {

                    isSuspended = true;

                    activeSuspensionEnd =
                            suspensionUntil;

                } else {

                    // Suspension expired

                    clearSuspensionPs =
                            con.prepareStatement(
                                    "UPDATE users SET " +
                                    "suspension_until=NULL " +
                                    "WHERE id=?"
                            );

                    clearSuspensionPs.setLong(
                            1,
                            userId
                    );

                    clearSuspensionPs.executeUpdate();
                }
            }


            // =========================
            // SESSION FIXATION PROTECTION
            // =========================

            HttpSession oldSession =
                    request.getSession(false);

            if (oldSession != null) {

                oldSession.invalidate();
            }

            HttpSession session =
                    request.getSession(true);


            // =========================
            // STORE USER SESSION
            // =========================

            session.setAttribute(
                    "userId",
                    userId
            );

            session.setAttribute(
                    "userName",
                    name
            );

            session.setAttribute(
                    "userEmail",
                    userEmail
            );

            session.setAttribute(
                    "userRole",
                    userRole
            );


            // =========================
            // SUSPENSION INFORMATION
            // =========================

            session.setAttribute(
                    "isSuspended",
                    isSuspended
            );


            if (isSuspended &&
                activeSuspensionEnd != null) {

                session.setAttribute(
                        "suspensionEnd",
                        activeSuspensionEnd
                );

            } else {

                session.removeAttribute(
                        "suspensionEnd"
                );
            }


            // =========================
            // REDIRECT BY ROLE
            // =========================

            if (userRole.equals("STUDENT")) {

                response.sendRedirect(
                        "studentDashboard.jsp"
                );

            } else if (userRole.equals("FACULTY")) {

                response.sendRedirect(
                        "facultyDashboard.jsp"
                );

            } else if (userRole.equals("ADMIN")) {

                response.sendRedirect(
                        "adminDashboard.jsp"
                );

            } else if (userRole.equals("MANAGEMENT")) {

                response.sendRedirect(
                        "managementDashboard.jsp"
                );

            } else {

                response.sendRedirect(
                        "loginFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "loginDatabaseError.jsp"
            );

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
                if (updatePs != null)
                    updatePs.close();
            } catch (Exception ignored) {}

            try {
                if (clearSuspensionPs != null)
                    clearSuspensionPs.close();
            } catch (Exception ignored) {}

            try {
                if (con != null)
                    con.close();
            } catch (Exception ignored) {}
        }
    }
}