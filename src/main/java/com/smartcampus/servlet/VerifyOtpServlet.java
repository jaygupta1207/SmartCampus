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

@WebServlet("/verifyOtp")
public class VerifyOtpServlet extends HttpServlet {

    private static final int MAX_OTP_ATTEMPTS = 5;

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String enteredOtp = request.getParameter("otp");

        HttpSession session = request.getSession(false);

        // ==========================================
        // CHECK VERIFICATION SESSION
        // ==========================================

        if (session == null ||
            session.getAttribute("pendingEmail") == null) {

            response.sendRedirect(
                "verificationSessionExpired.jsp"
            );

            return;
        }

        // ==========================================
        // CHECK OTP ATTEMPTS
        // ==========================================

        Integer otpAttempts =
            (Integer) session.getAttribute("otpAttempts");

        if (otpAttempts == null) {
            otpAttempts = 0;
        }

        if (otpAttempts >= MAX_OTP_ATTEMPTS) {

            response.sendRedirect(
                "invalidOtp.jsp"
            );

            return;
        }

        // ==========================================
        // GET PENDING EMAIL
        // ==========================================

        String email =
            (String) session.getAttribute("pendingEmail");

        Connection con = null;
        PreparedStatement ps = null;
        PreparedStatement updatePs = null;
        ResultSet rs = null;

        try {

            // ==========================================
            // DATABASE CONNECTION
            // ==========================================

            con = DBConnection.getConnection();

            // ==========================================
            // GET OTP DETAILS
            // ==========================================

            String sql =
                "SELECT id, verification_otp, otp_expiry " +
                "FROM users " +
                "WHERE email=? AND email_verified=FALSE";

            ps = con.prepareStatement(sql);

            ps.setString(1, email);

            rs = ps.executeQuery();

            // ==========================================
            // INVALID VERIFICATION REQUEST
            // ==========================================

            if (!rs.next()) {

                response.sendRedirect(
                    "invalidVerificationRequest.jsp"
                );

                return;
            }

            long userId =
                rs.getLong("id");

            String databaseOtp =
                rs.getString("verification_otp");

            Timestamp expiry =
                rs.getTimestamp("otp_expiry");

            // ==========================================
            // CHECK OTP EXPIRY
            // ==========================================

            if (expiry == null ||
                expiry.before(
                    new Timestamp(
                        System.currentTimeMillis()
                    )
                )) {

                response.sendRedirect(
                    "otpExpired.jsp"
                );

                return;
            }

            // ==========================================
            // CHECK OTP
            // ==========================================

            if (enteredOtp == null ||
                enteredOtp.trim().isEmpty() ||
                databaseOtp == null ||
                !enteredOtp.trim().equals(databaseOtp)) {

                otpAttempts++;

                session.setAttribute(
                    "otpAttempts",
                    otpAttempts
                );

                response.sendRedirect(
                    "invalidOtp.jsp"
                );

                return;
            }

            // ==========================================
            // VERIFY EMAIL
            // ==========================================

            String updateSql =
                "UPDATE users SET " +
                "email_verified=TRUE, " +
                "verification_otp=NULL, " +
                "otp_expiry=NULL " +
                "WHERE id=?";

            updatePs =
                con.prepareStatement(updateSql);

            updatePs.setLong(1, userId);

            int result =
                updatePs.executeUpdate();

            // ==========================================
            // VERIFICATION SUCCESSFUL
            // ==========================================

            if (result > 0) {

                session.removeAttribute(
                    "pendingEmail"
                );

                session.removeAttribute(
                    "pendingRole"
                );

                session.removeAttribute(
                    "otpAttempts"
                );

                response.sendRedirect(
                    "emailVerified.jsp"
                );

            }

            // ==========================================
            // VERIFICATION FAILED
            // ==========================================

            else {

                response.sendRedirect(
                    "verificationFailed.jsp"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            // ==========================================
            // DATABASE / SYSTEM ERROR
            // ==========================================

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
            } catch (Exception ignored) {}

            // ==========================================
            // CLOSE SELECT STATEMENT
            // ==========================================

            try {
                if (ps != null) {
                    ps.close();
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