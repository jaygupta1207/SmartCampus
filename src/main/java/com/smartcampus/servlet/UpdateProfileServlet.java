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

@WebServlet("/updateProfile")
public class UpdateProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        // =========================
        // SESSION CHECK
        // =========================

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect("login.jsp");
            return;
        }

        Long sessionUserId =
                (Long) session.getAttribute("userId");

        long userId = sessionUserId;


        // =========================
        // GET UPDATED INFORMATION
        // =========================

        String name = request.getParameter("name");
        String phone = request.getParameter("phone");
        String department = request.getParameter("department");


        // =========================
        // NAME VALIDATION
        // =========================

        if (name == null || name.trim().isEmpty()) {

            response.sendRedirect("profileUpdateFailed.jsp");
            return;
        }

        name = name.trim();

        // Database column is VARCHAR(100)
        if (name.length() > 100) {

            response.sendRedirect("profileUpdateFailed.jsp");
            return;
        }


        // =========================
        // PHONE VALIDATION
        // =========================

        if (phone != null) {
            phone = phone.trim();
        }

        /*
         * Must be exactly 10 digits.
         * First digit must be 6, 7, 8 or 9.
         */

        if (phone == null ||
            !phone.matches("[6-9][0-9]{9}")) {

            response.sendRedirect("profileUpdateFailed.jsp");
            return;
        }


        // =========================
        // DEPARTMENT VALIDATION
        // =========================

        if (department != null) {
            department = department.trim();
        }

        if (department == null ||
            department.isEmpty()) {

            response.sendRedirect("profileUpdateFailed.jsp");
            return;
        }

        /*
         * Allowed departments:
         * CSE
         * IoT
         * AI & DS
         * ECE
         * ME
         * CE
         * EE
         * Other
         */

        boolean validDepartment =
                "CSE".equals(department)
                || "IoT".equals(department)
                || "AI & DS".equals(department)
                || "ECE".equals(department)
                || "ME".equals(department)
                || "CE".equals(department)
                || "EE".equals(department)
                || "Other".equals(department);

        if (!validDepartment) {

            response.sendRedirect("profileUpdateFailed.jsp");
            return;
        }


        // =========================
        // DATABASE UPDATE
        // =========================

        Connection con = null;
        PreparedStatement ps = null;

        try {

            con = DBConnection.getConnection();

            String sql =
                    "UPDATE users " +
                    "SET name=?, phone=?, department=? " +
                    "WHERE id=?";

            ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, department);
            ps.setLong(4, userId);

            int result = ps.executeUpdate();


            // =========================
            // SUCCESS
            // =========================

            if (result > 0) {

                // Update session name
                session.setAttribute("userName", name);

                response.sendRedirect("profile.jsp");

            } else {

                response.sendRedirect(
                    "profileUpdateFailed.jsp"
                );
            }


        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                "profileUpdateDatabaseError.jsp"
            );


        } finally {

            // =========================
            // CLEANUP
            // =========================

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
    }
}