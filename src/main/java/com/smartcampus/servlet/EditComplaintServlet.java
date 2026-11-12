package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.smartcampus.dao.DBConnection;


@WebServlet("/editComplaint")
public class EditComplaintServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;


    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {


        // =====================================================
        // SESSION CHECK
        // =====================================================

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect("login.jsp");
            return;
        }


        // =====================================================
        // GET USER ID SAFELY
        // =====================================================

        Object userIdObject =
                session.getAttribute("userId");

        long userId;

        try {

            if (userIdObject instanceof Number) {

                userId =
                        ((Number) userIdObject).longValue();

            } else {

                userId =
                        Long.parseLong(
                                String.valueOf(userIdObject)
                        );
            }

        } catch (Exception e) {

            response.sendRedirect("login.jsp");
            return;
        }


        // =====================================================
        // GET FORM DATA
        // =====================================================

        String complaintIdParam =
                request.getParameter("complaintId");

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


        // =====================================================
        // VALIDATE COMPLAINT ID
        // =====================================================

        long complaintId;

        try {

            complaintId =
                    Long.parseLong(
                            complaintIdParam
                    );

        } catch (Exception e) {

            response.sendRedirect(
                    "myComplaints.jsp?error=invalidComplaint"
            );

            return;
        }


        // =====================================================
        // TRIM INPUT
        // =====================================================

        if (title != null) {
            title = title.trim();
        }

        if (category != null) {
            category = category.trim().toUpperCase();
        }

        if (priority != null) {
            priority = priority.trim().toUpperCase();
        }

        if (location != null) {
            location = location.trim();
        }

        if (description != null) {
            description = description.trim();
        }


        // =====================================================
        // BASIC VALIDATION
        // =====================================================

        if (title == null ||
            title.isEmpty() ||
            category == null ||
            category.isEmpty() ||
            priority == null ||
            priority.isEmpty() ||
            location == null ||
            location.isEmpty() ||
            description == null ||
            description.isEmpty()) {

            response.sendRedirect(
                    "editComplaint.jsp?id=" +
                    complaintId +
                    "&error=empty"
            );

            return;
        }


        // =====================================================
        // DATABASE UPDATE
        // =====================================================

        Connection con = null;
        PreparedStatement ps = null;

        try {

            con = DBConnection.getConnection();


            /*
             * SECURITY:
             *
             * 1. Complaint ID must match.
             * 2. Complaint must belong to logged-in user.
             * 3. Complaint must still be PENDING.
             */

            String sql =
                    "UPDATE complaints SET " +
                    "title = ?, " +
                    "category = ?, " +
                    "priority = ?, " +
                    "location = ?, " +
                    "description = ? " +
                    "WHERE id = ? " +
                    "AND user_id = ? " +
                    "AND UPPER(TRIM(status)) = 'PENDING'";


            ps = con.prepareStatement(sql);


            ps.setString(1, title);

            ps.setString(2, category);

            ps.setString(3, priority);

            ps.setString(4, location);

            ps.setString(5, description);

            ps.setLong(6, complaintId);

            ps.setLong(7, userId);


            int rowsUpdated =
                    ps.executeUpdate();


            // =================================================
            // SUCCESS
            // =================================================

            if (rowsUpdated > 0) {

                response.sendRedirect(
                        "myComplaints.jsp?updated=success"
                );

            }

            // =================================================
            // NOT UPDATED
            // =================================================

            else {

                response.sendRedirect(
                        "myComplaints.jsp?error=notAllowed"
                );
            }


        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "myComplaints.jsp?error=database"
            );


        } finally {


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
    }


    // =========================================================
    // GET REQUEST
    // =========================================================

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect("myComplaints.jsp");
    }
}