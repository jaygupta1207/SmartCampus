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

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/resetPassword")
public class ResetPasswordServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // ==========================================
        // GET RESET SESSION
        // ==========================================

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("resetUserId") == null ||
            session.getAttribute("resetOtpVerified") == null ||
            !(Boolean) session.getAttribute("resetOtpVerified")) {

            response.sendRedirect("verificationSessionExpired.jsp");
            return;
        }

        // ==========================================
        // GET PASSWORDS
        // ==========================================

        String newPassword =
                request.getParameter("newPassword");

        String confirmPassword =
                request.getParameter("confirmPassword");

        if (newPassword == null ||
            confirmPassword == null ||
            newPassword.trim().isEmpty() ||
            confirmPassword.trim().isEmpty()) {

            response.sendRedirect("passwordChangeFailed.jsp");
            return;
        }

        // ==========================================
        // CHECK PASSWORD MATCH
        // ==========================================

        if (!newPassword.equals(confirmPassword)) {

            response.sendRedirect(
                    "resetPassword.jsp?error=mismatch"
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

            response.sendRedirect("passwordChangeFailed.jsp");
            return;
        }

        // ==========================================
        // GET USER ID
        // ==========================================

        long userId =
                (Long) session.getAttribute("resetUserId");

        Connection con = null;
        PreparedStatement ps = null;

        try {

            con = DBConnection.getConnection();

            // ==========================================
            // HASH NEW PASSWORD USING BCRYPT
            // ==========================================

            String hashedPassword =
                    BCrypt.hashpw(
                            newPassword,
                            BCrypt.gensalt(12)
                    );

            // ==========================================
            // UPDATE PASSWORD
            // CLEAR RESET OTP
            // ==========================================

            String sql =
                    "UPDATE users SET " +
                    "password=?, " +
                    "reset_otp=NULL, " +
                    "reset_otp_expiry=NULL " +
                    "WHERE id=?";

            ps = con.prepareStatement(sql);

            ps.setString(1, hashedPassword);
            ps.setLong(2, userId);

            int updated = ps.executeUpdate();

            // ==========================================
            // PASSWORD UPDATED SUCCESSFULLY
            // ==========================================

            if (updated > 0) {

                // Clear reset session
                session.removeAttribute("resetUserId");
                session.removeAttribute("resetEmail");
                session.removeAttribute("resetOtpVerified");

                response.sendRedirect(
                        "passwordChangedSuccessfully.jsp"
                );

            } else {

                response.sendRedirect(
                        "passwordChangeFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "passwordDatabaseError.jsp"
            );

        } finally {

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception ignored) {
            }

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception ignored) {
            }
        }
    }
}