package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDateTime;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.smartcampus.dao.DBConnection;
import com.smartcampus.service.EmailService;

@WebServlet("/forgotPassword")
public class ForgotPasswordServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");

        // ==============================
        // EMAIL VALIDATION
        // ==============================

        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect("forgotPassword.jsp");
            return;
        }

        email = email.trim().toLowerCase();

        // Only Poornima email allowed
        if (!email.endsWith("@poornima.org")) {
            response.sendRedirect("invalidCollegeEmail.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // ==============================
            // CHECK EMAIL
            // ==============================

            String sql =
                    "SELECT id, email_verified " +
                    "FROM users " +
                    "WHERE email=?";

            ps = con.prepareStatement(sql);
            ps.setString(1, email);

            rs = ps.executeQuery();

            if (!rs.next()) {

                response.sendRedirect("emailNotRegistered.jsp");
                return;
            }

            long userId = rs.getLong("id");
            boolean verified = rs.getBoolean("email_verified");

            // ==============================
            // EMAIL MUST BE VERIFIED
            // ==============================

            if (!verified) {

                response.sendRedirect("emailVerificationPending.jsp");
                return;
            }

            // ==============================
            // GENERATE RESET OTP
            // ==============================

            String resetOtp = EmailService.generateOTP();

            LocalDateTime expiry =
                    LocalDateTime.now().plusMinutes(5);

            Timestamp resetOtpExpiry =
                    Timestamp.valueOf(expiry);

            // ==============================
            // SAVE RESET OTP
            // ==============================

            PreparedStatement updatePs = null;

            try {

                String updateSql =
                        "UPDATE users SET " +
                        "reset_otp=?, " +
                        "reset_otp_expiry=? " +
                        "WHERE id=?";

                updatePs = con.prepareStatement(updateSql);

                updatePs.setString(1, resetOtp);
                updatePs.setTimestamp(2, resetOtpExpiry);
                updatePs.setLong(3, userId);

                int updated = updatePs.executeUpdate();

                if (updated <= 0) {
                    response.sendRedirect("passwordResetFailed.jsp");
                    return;
                }

            } finally {

                if (updatePs != null) {
                    updatePs.close();
                }
            }

            // ==============================
            // SEND OTP
            // ==============================

            boolean emailSent =
                    EmailService.sendOTP(email, resetOtp);

            if (!emailSent) {

                response.sendRedirect("otpSendingFailed.jsp");
                return;
            }

            // ==============================
            // SAVE RESET SESSION
            // ==============================

            HttpSession session = request.getSession();

            session.setAttribute("resetEmail", email);
            session.setAttribute("resetUserId", userId);

            // ==============================
            // GO TO OTP PAGE
            // ==============================

            response.sendRedirect("verifyResetOtp.jsp");

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect("passwordResetDatabaseError.jsp");

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception ignored) {}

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