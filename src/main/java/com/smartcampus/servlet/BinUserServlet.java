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

@WebServlet("/binUser")
public class BinUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // =====================================================
        // ADMIN SESSION CHECK
        // =====================================================

        HttpSession session = request.getSession(false);

        if (session == null ||
            !"ADMIN".equals(session.getAttribute("userRole"))) {

            response.sendRedirect("login.jsp");
            return;
        }


        // =====================================================
        // GET PARAMETERS
        // =====================================================

        String action = request.getParameter("action");
        String userIdParam = request.getParameter("userId");


        if (action == null ||
            userIdParam == null ||
            userIdParam.trim().isEmpty()) {

            response.sendRedirect(
                "adminBin.jsp?error=invalidRequest"
            );

            return;
        }


        long userId;

        try {

            userId = Long.parseLong(userIdParam);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                "adminBin.jsp?error=invalidUser"
            );

            return;
        }


        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement actionPs = null;
        ResultSet rs = null;


        try {

            con = DBConnection.getConnection();


            // =================================================
            // CHECK USER
            // =================================================

            String checkSql =
                "SELECT id, role, deleted_at " +
                "FROM users " +
                "WHERE id=?";

            checkPs =
                con.prepareStatement(checkSql);

            checkPs.setLong(1, userId);

            rs = checkPs.executeQuery();


            if (!rs.next()) {

                response.sendRedirect(
                    "adminBin.jsp?error=userNotFound"
                );

                return;
            }


            String role =
                rs.getString("role");

            java.sql.Timestamp deletedAt =
                rs.getTimestamp("deleted_at");


            // =================================================
            // ADMIN PROTECTION
            // =================================================

            if ("ADMIN".equals(role)) {

                response.sendRedirect(
                    "adminBin.jsp?error=protected"
                );

                return;
            }


            // =================================================
            // RESTORE USER
            // =================================================

            if ("restore".equals(action)) {


                if (deletedAt == null) {

                    response.sendRedirect(
                        "adminBin.jsp?error=notInBin"
                    );

                    return;
                }


                String restoreSql =
                    "UPDATE users " +
                    "SET deleted_at=NULL " +
                    "WHERE id=?";


                actionPs =
                    con.prepareStatement(restoreSql);

                actionPs.setLong(1, userId);


                int rows =
                    actionPs.executeUpdate();


                if (rows > 0) {

                    response.sendRedirect(
                        "adminBin.jsp?success=restored"
                    );

                } else {

                    response.sendRedirect(
                        "adminBin.jsp?error=restoreFailed"
                    );
                }


                return;
            }


            // =================================================
            // PERMANENT DELETE
            // =================================================

            if ("permanentDelete".equals(action)) {


                if (deletedAt == null) {

                    response.sendRedirect(
                        "adminBin.jsp?error=notInBin"
                    );

                    return;
                }


                // Start transaction
                con.setAutoCommit(false);


                // =================================================
                // 1. DELETE COMPLAINT UPDATES
                // =================================================

                String deleteUpdatesSql =
                    "DELETE FROM complaint_updates " +
                    "WHERE complaint_id IN " +
                    "(SELECT id FROM complaints WHERE user_id=?)";


                actionPs =
                    con.prepareStatement(
                        deleteUpdatesSql
                    );

                actionPs.setLong(1, userId);

                actionPs.executeUpdate();

                actionPs.close();
                actionPs = null;


                // =================================================
                // 2. DELETE COMPLAINTS
                // =================================================

                String deleteComplaintsSql =
                    "DELETE FROM complaints " +
                    "WHERE user_id=?";


                actionPs =
                    con.prepareStatement(
                        deleteComplaintsSql
                    );

                actionPs.setLong(1, userId);

                actionPs.executeUpdate();

                actionPs.close();
                actionPs = null;


                // =================================================
                // 3. DELETE USER
                // =================================================

                String deleteUserSql =
                    "DELETE FROM users " +
                    "WHERE id=? " +
                    "AND deleted_at IS NOT NULL";


                actionPs =
                    con.prepareStatement(
                        deleteUserSql
                    );

                actionPs.setLong(1, userId);


                int rows =
                    actionPs.executeUpdate();


                if (rows > 0) {

                    // Everything successful
                    con.commit();

                    response.sendRedirect(
                        "adminBin.jsp?success=permanentlyDeleted"
                    );

                } else {

                    // User deletion failed
                    con.rollback();

                    response.sendRedirect(
                        "adminBin.jsp?error=permanentDeleteFailed"
                    );
                }


                return;
            }


            // =================================================
            // INVALID ACTION
            // =================================================

            response.sendRedirect(
                "adminBin.jsp?error=invalidAction"
            );


        } catch (Exception e) {

            e.printStackTrace();


            // =================================================
            // ROLLBACK
            // =================================================

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception rollbackError) {

                rollbackError.printStackTrace();
            }


            response.sendRedirect(
                "adminBin.jsp?error=database"
            );


        } finally {


            try {

                if (rs != null) {
                    rs.close();
                }

            } catch (Exception ignored) {}


            try {

                if (checkPs != null) {
                    checkPs.close();
                }

            } catch (Exception ignored) {}


            try {

                if (actionPs != null) {
                    actionPs.close();
                }

            } catch (Exception ignored) {}


            try {

                if (con != null) {

                    try {
                        con.setAutoCommit(true);
                    } catch (Exception ignored) {}

                    con.close();
                }

            } catch (Exception ignored) {}
        }
    }
}