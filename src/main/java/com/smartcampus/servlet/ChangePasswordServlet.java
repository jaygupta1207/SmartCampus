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

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/changePassword")
public class ChangePasswordServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ==========================================
        // SESSION CHECK
        // ==========================================

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                "changePasswordSessionExpired.jsp"
            );

            return;
        }

        Long userId =
            (Long) session.getAttribute("userId");

        String currentPassword =
            request.getParameter("currentPassword");

        String newPassword =
            request.getParameter("newPassword");

        String confirmPassword =
            request.getParameter("confirmPassword");

        // ==========================================
        // PASSWORD INPUT CHECK
        // ==========================================

        if (currentPassword == null ||
            currentPassword.trim().isEmpty() ||

            newPassword == null ||
            newPassword.trim().isEmpty() ||

            confirmPassword == null ||
            confirmPassword.trim().isEmpty()) {

            response.sendRedirect(
                "passwordChangeFailed.jsp"
            );

            return;
        }

        // ==========================================
        // PASSWORD CONFIRMATION CHECK
        // ==========================================

        if (!newPassword.equals(confirmPassword)) {

            response.sendRedirect(
                "passwordChangeFailed.jsp"
            );

            return;
        }

        // ==========================================
        // PASSWORD STRENGTH VALIDATION
        // ==========================================

        if (newPassword.length() < 8 ||
            !newPassword.matches(".*[A-Z].*") ||
            !newPassword.matches(".*[a-z].*") ||
            !newPassword.matches(".*[0-9].*") ||
            !newPassword.matches(".*[^A-Za-z0-9].*")) {

            response.sendRedirect(
                "passwordChangeFailed.jsp"
            );

            return;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // ==========================================
            // GET STORED PASSWORD
            // ==========================================

            String checkSql =
                "SELECT id, password " +
                "FROM users " +
                "WHERE id=?";

            checkPs =
                con.prepareStatement(checkSql);

            checkPs.setLong(1, userId);

            rs = checkPs.executeQuery();

            // ==========================================
            // USER FOUND
            // ==========================================

            if (!rs.next()) {

                response.sendRedirect(
                    "incorrectCurrentPassword.jsp"
                );

                return;
            }

            String storedPassword =
                rs.getString("password");

            boolean currentPasswordCorrect = false;

            // ==========================================
            // CHECK CURRENT PASSWORD
            // ==========================================

            if (storedPassword != null &&
                (storedPassword.startsWith("$2a$") ||
                 storedPassword.startsWith("$2b$") ||
                 storedPassword.startsWith("$2y$"))) {

                // ======================================
                // BCrypt PASSWORD
                // ======================================

                currentPasswordCorrect =
                    BCrypt.checkpw(
                        currentPassword,
                        storedPassword
                    );

            } else {

                // ======================================
                // OLD PLAINTEXT PASSWORD
                // ======================================

                currentPasswordCorrect =
                    currentPassword.equals(storedPassword);
            }

            // ==========================================
            // CURRENT PASSWORD INCORRECT
            // ==========================================

            if (!currentPasswordCorrect) {

                response.sendRedirect(
                    "incorrectCurrentPassword.jsp"
                );

                return;
            }

            // ==========================================
            // HASH NEW PASSWORD
            // ==========================================

            String hashedNewPassword =
                BCrypt.hashpw(
                    newPassword,
                    BCrypt.gensalt(12)
                );

            // ==========================================
            // UPDATE PASSWORD
            // ==========================================

            String updateSql =
                "UPDATE users SET password=? " +
                "WHERE id=?";

            updatePs =
                con.prepareStatement(updateSql);

            updatePs.setString(
                1,
                hashedNewPassword
            );

            updatePs.setLong(
                2,
                userId
            );

            int result =
                updatePs.executeUpdate();

            // ==========================================
            // PASSWORD UPDATED SUCCESSFULLY
            // ==========================================

            if (result > 0) {

                response.sendRedirect(
                    "passwordChangedSuccessfully.jsp"
                );

            } else {

                // ======================================
                // PASSWORD UPDATE FAILED
                // ======================================

                response.sendRedirect(
                    "passwordChangeFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            // ==========================================
            // DATABASE ERROR
            // ==========================================

            response.sendRedirect(
                "passwordDatabaseError.jsp"
            );

        } finally {

            // ==========================================
            // CLOSE RESULT SET
            // ==========================================

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception ignored) {}

            // ==========================================
            // CLOSE CHECK STATEMENT
            // ==========================================

            try {
                if (checkPs != null) {
                    checkPs.close();
                }
            } catch (Exception ignored) {}

            // ==========================================
            // CLOSE UPDATE STATEMENT
            // ==========================================

            try {
                if (updatePs != null) {
                    updatePs.close();
                }
            } catch (Exception ignored) {}

            // ==========================================
            // CLOSE DATABASE CONNECTION
            // ==========================================

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception ignored) {}
        }
    }
}