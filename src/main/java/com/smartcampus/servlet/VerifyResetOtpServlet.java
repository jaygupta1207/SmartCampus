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

@WebServlet("/verifyResetOtp")
public class VerifyResetOtpServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // ==========================================
        // GET SESSION
        // ==========================================

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("resetUserId") == null ||
            session.getAttribute("resetEmail") == null) {

            response.sendRedirect("verificationSessionExpired.jsp");
            return;
        }

        // ==========================================
        // GET OTP
        // ==========================================

        String enteredOtp = request.getParameter("otp");

        if (enteredOtp == null || enteredOtp.trim().isEmpty()) {

            response.sendRedirect("invalidOtp.jsp");
            return;
        }

        enteredOtp = enteredOtp.trim();

        // ==========================================
        // GET USER ID
        // ==========================================

        long userId =
                (Long) session.getAttribute("resetUserId");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            // ==========================================
            // GET RESET OTP
            // ==========================================

            String sql =
                    "SELECT reset_otp, reset_otp_expiry " +
                    "FROM users " +
                    "WHERE id=?";

            ps = con.prepareStatement(sql);
            ps.setLong(1, userId);

            rs = ps.executeQuery();

            if (!rs.next()) {

                response.sendRedirect("verificationFailed.jsp");
                return;
            }

            String storedOtp =
                    rs.getString("reset_otp");

            Timestamp expiry =
                    rs.getTimestamp("reset_otp_expiry");

            // ==========================================
            // OTP DOES NOT EXIST
            // ==========================================

            if (storedOtp == null || expiry == null) {

                response.sendRedirect("invalidOtp.jsp");
                return;
            }

            // ==========================================
            // CHECK OTP EXPIRY
            // ==========================================

            LocalDateTime expiryTime =
                    expiry.toLocalDateTime();

            if (LocalDateTime.now().isAfter(expiryTime)) {

                response.sendRedirect("otpExpired.jsp");
                return;
            }

            // ==========================================
            // CHECK OTP
            // ==========================================

            if (!storedOtp.equals(enteredOtp)) {

                response.sendRedirect("invalidOtp.jsp");
                return;
            }

            // ==========================================
            // OTP VERIFIED
            // ==========================================

            session.setAttribute("resetOtpVerified", true);

            response.sendRedirect("resetPassword.jsp");

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect("verificationDatabaseError.jsp");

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