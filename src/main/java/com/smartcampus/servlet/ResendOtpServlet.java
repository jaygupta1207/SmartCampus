package com.smartcampus.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDateTime;

import com.smartcampus.dao.DBConnection;
import com.smartcampus.service.EmailService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/resendOtp")
public class ResendOtpServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // ==========================================
        // SESSION CHECK
        // ==========================================

        if (session == null) {
            response.sendRedirect("verificationSessionExpired.jsp");
            return;
        }

        String pendingEmail =
                (String) session.getAttribute("pendingEmail");

        // ==========================================
        // PENDING EMAIL CHECK
        // ==========================================

        if (pendingEmail == null ||
            pendingEmail.trim().isEmpty()) {

            response.sendRedirect(
                    "verificationSessionExpired.jsp"
            );

            return;
        }

        pendingEmail =
                pendingEmail.trim().toLowerCase();

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {

            // ==========================================
            // DATABASE CONNECTION
            // ==========================================

            con = DBConnection.getConnection();

            // ==========================================
            // CHECK UNVERIFIED USER
            // ==========================================

            String checkSql =
                    "SELECT id FROM users " +
                    "WHERE email=? AND email_verified=FALSE";

            checkPs = con.prepareStatement(checkSql);

            checkPs.setString(1, pendingEmail);

            rs = checkPs.executeQuery();

            if (!rs.next()) {

                response.sendRedirect(
                        "invalidVerificationRequest.jsp"
                );

                return;
            }

            // ==========================================
            // GENERATE NEW OTP
            // ==========================================

            String newOtp =
                    EmailService.generateOTP();

            // ==========================================
            // OTP EXPIRY = 5 MINUTES
            // ==========================================

            LocalDateTime expiry =
                    LocalDateTime.now().plusMinutes(5);

            Timestamp otpExpiry =
                    Timestamp.valueOf(expiry);

            // ==========================================
            // UPDATE OTP IN DATABASE
            // ==========================================

            String updateSql =
                    "UPDATE users SET " +
                    "verification_otp=?, " +
                    "otp_expiry=? " +
                    "WHERE email=? " +
                    "AND email_verified=FALSE";

            updatePs =
                    con.prepareStatement(updateSql);

            updatePs.setString(1, newOtp);
            updatePs.setTimestamp(2, otpExpiry);
            updatePs.setString(3, pendingEmail);

            int updated =
                    updatePs.executeUpdate();

            // ==========================================
            // OTP UPDATED
            // ==========================================

            if (updated > 0) {

                // ==========================================
                // SEND NEW OTP
                // ==========================================

                boolean emailSent =
                        EmailService.sendOTP(
                                pendingEmail,
                                newOtp
                        );

                // ==========================================
                // EMAIL SENT SUCCESSFULLY
                // ==========================================

                if (emailSent) {

                    // Reset wrong OTP attempts
                    session.setAttribute(
                            "otpAttempts",
                            0
                    );

                    // Keep pending email
                    session.setAttribute(
                            "pendingEmail",
                            pendingEmail
                    );

                    response.sendRedirect(
                            "verifyOtp.jsp"
                    );

                }

                // ==========================================
                // EMAIL SENDING FAILED
                // ==========================================

                else {

                    response.sendRedirect(
                            "otpSendingFailed.jsp"
                    );
                }

            }

            // ==========================================
            // OTP DATABASE UPDATE FAILED
            // ==========================================

            else {

                response.sendRedirect(
                        "verificationFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    "verificationDatabaseError.jsp"
            );

        } finally {

            // ==========================================
            // CLOSE RESULT SET
            // ==========================================

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception ignored) {
            }

            // ==========================================
            // CLOSE CHECK STATEMENT
            // ==========================================

            try {
                if (checkPs != null) {
                    checkPs.close();
                }
            } catch (Exception ignored) {
            }

            // ==========================================
            // CLOSE UPDATE STATEMENT
            // ==========================================

            try {
                if (updatePs != null) {
                    updatePs.close();
                }
            } catch (Exception ignored) {
            }

            // ==========================================
            // CLOSE DATABASE CONNECTION
            // ==========================================

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception ignored) {
            }
        }
    }
}