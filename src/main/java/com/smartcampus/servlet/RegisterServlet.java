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

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // ==========================================
        // GET FORM DATA
        // ==========================================

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String department = request.getParameter("department");
        String phone = request.getParameter("phone");
        String role = request.getParameter("role");


        // ==========================================
        // REMOVE EXTRA SPACES
        // ==========================================

        if (name != null) {
            name = name.trim();
        }

        if (email != null) {
            email = email.trim().toLowerCase();
        }

        if (department != null) {
            department = department.trim();
        }

        if (phone != null) {
            phone = phone.trim();
        }

        if (role != null) {
            role = role.trim().toUpperCase();
        }


        // ==========================================
        // COLLEGE EMAIL VALIDATION
        // ==========================================

        if (email == null ||
            email.isEmpty() ||
            !email.endsWith("@poornima.org")) {

            response.sendRedirect("invalidCollegeEmail.jsp");
            return;
        }


        // ==========================================
        // PASSWORD VALIDATION
        // ==========================================

        if (password == null ||
            password.trim().isEmpty()) {

            response.sendRedirect("registrationFailed.jsp");
            return;
        }


        // ==========================================
        // PHONE NUMBER VALIDATION
        // ==========================================

        if (phone == null ||
            !phone.matches("[6-9][0-9]{9}")) {

            response.sendRedirect("registrationFailed.jsp");
            return;
        }


        // ==========================================
        // ROLE VALIDATION
        // ==========================================

        if (role == null ||
            (!role.equals("STUDENT") &&
             !role.equals("FACULTY"))) {

            response.sendRedirect("invalidAccountType.jsp");
            return;
        }


        // ==========================================
        // DATABASE VARIABLES
        // ==========================================

        Connection con = null;

        PreparedStatement ps = null;
        PreparedStatement checkPs = null;
        PreparedStatement updateOtpPs = null;
        PreparedStatement deletePs = null;

        ResultSet rs = null;


        try {

            con = DBConnection.getConnection();


            // ==========================================
            // CHECK EMAIL ALREADY EXISTS
            // ==========================================

            String checkSql =
                    "SELECT id, email_verified " +
                    "FROM users " +
                    "WHERE email=?";

            checkPs = con.prepareStatement(checkSql);

            checkPs.setString(1, email);

            rs = checkPs.executeQuery();


            // ==========================================
            // EMAIL ALREADY EXISTS
            // ==========================================

            if (rs.next()) {

                long userId = rs.getLong("id");

                boolean verified =
                        rs.getBoolean("email_verified");


                // ==========================================
                // EMAIL ALREADY VERIFIED
                // ==========================================

                if (verified) {

                    response.sendRedirect(
                            "emailAlreadyRegistered.jsp"
                    );

                    return;
                }


                // ==========================================
                // EMAIL EXISTS BUT NOT VERIFIED
                // GENERATE NEW OTP
                // ==========================================

                String newOtp =
                        EmailService.generateOTP();


                LocalDateTime newExpiry =
                        LocalDateTime.now().plusMinutes(5);


                Timestamp newOtpExpiry =
                        Timestamp.valueOf(newExpiry);


                // ==========================================
                // UPDATE OTP IN DATABASE
                // ==========================================

                String updateOtpSql =
                        "UPDATE users SET " +
                        "verification_otp=?, " +
                        "otp_expiry=? " +
                        "WHERE id=?";

                updateOtpPs =
                        con.prepareStatement(updateOtpSql);

                updateOtpPs.setString(1, newOtp);

                updateOtpPs.setTimestamp(
                        2,
                        newOtpExpiry
                );

                updateOtpPs.setLong(3, userId);


                int updated =
                        updateOtpPs.executeUpdate();


                // ==========================================
                // OTP UPDATED SUCCESSFULLY
                // ==========================================

                if (updated > 0) {

                    boolean emailSent =
                            EmailService.sendOTP(
                                    email,
                                    newOtp
                            );


                    // ==========================================
                    // NEW OTP SENT SUCCESSFULLY
                    // ==========================================

                    if (emailSent) {

                        HttpSession session =
                                request.getSession();


                        session.setAttribute(
                                "pendingEmail",
                                email
                        );


                        session.setAttribute(
                                "pendingRole",
                                role
                        );


                        // Reset OTP attempts
                        session.setAttribute(
                                "otpAttempts",
                                0
                        );


                        response.sendRedirect(
                                "verifyOtp.jsp"
                        );
                    }


                    // ==========================================
                    // OTP SENDING FAILED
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
                            "registrationFailed.jsp"
                    );
                }

                return;
            }


            // ==========================================
            // HASH PASSWORD USING BCRYPT
            // ==========================================

            String hashedPassword =
                    BCrypt.hashpw(
                            password,
                            BCrypt.gensalt(12)
                    );


            // ==========================================
            // NEW USER
            // GENERATE OTP
            // ==========================================

            String otp =
                    EmailService.generateOTP();


            // ==========================================
            // OTP EXPIRY = 5 MINUTES
            // ==========================================

            LocalDateTime expiry =
                    LocalDateTime.now().plusMinutes(5);


            Timestamp otpExpiry =
                    Timestamp.valueOf(expiry);


            // ==========================================
            // INSERT NEW USER WITH HASHED PASSWORD
            // ==========================================

            String sql =
                    "INSERT INTO users " +
                    "(name, email, password, role, department, phone, " +
                    "verification_otp, otp_expiry, email_verified) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, FALSE)";


            ps = con.prepareStatement(sql);

            ps.setString(1, name);

            ps.setString(2, email);

            // Store BCrypt HASH
            ps.setString(3, hashedPassword);

            ps.setString(4, role);

            ps.setString(5, department);

            ps.setString(6, phone);

            ps.setString(7, otp);

            ps.setTimestamp(8, otpExpiry);


            int result =
                    ps.executeUpdate();


            // ==========================================
            // USER INSERTED
            // ==========================================

            if (result > 0) {

                boolean emailSent =
                        EmailService.sendOTP(
                                email,
                                otp
                        );


                // ==========================================
                // OTP SENT SUCCESSFULLY
                // ==========================================

                if (emailSent) {

                    HttpSession session =
                            request.getSession();


                    session.setAttribute(
                            "pendingEmail",
                            email
                    );


                    session.setAttribute(
                            "pendingRole",
                            role
                    );


                    // Reset OTP attempts
                    session.setAttribute(
                            "otpAttempts",
                            0
                    );


                    response.sendRedirect(
                            "verifyOtp.jsp"
                    );
                }


                // ==========================================
                // OTP SENDING FAILED
                // ==========================================

                else {

                    deletePs =
                            con.prepareStatement(
                                    "DELETE FROM users WHERE email=?"
                            );

                    deletePs.setString(1, email);

                    deletePs.executeUpdate();


                    response.sendRedirect(
                            "otpSendingFailed.jsp"
                    );
                }
            }


            // ==========================================
            // USER INSERT FAILED
            // ==========================================

            else {

                response.sendRedirect(
                        "registrationFailed.jsp"
                );
            }


        } catch (Exception e) {

            e.printStackTrace();


            // ==========================================
            // DATABASE / SYSTEM ERROR
            // ==========================================

            response.sendRedirect(
                    "registrationFailed.jsp"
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
            // CLOSE INSERT STATEMENT
            // ==========================================

            try {

                if (ps != null) {
                    ps.close();
                }

            } catch (Exception ignored) {
            }


            // ==========================================
            // CLOSE OTP UPDATE STATEMENT
            // ==========================================

            try {

                if (updateOtpPs != null) {
                    updateOtpPs.close();
                }

            } catch (Exception ignored) {
            }


            // ==========================================
            // CLOSE DELETE STATEMENT
            // ==========================================

            try {

                if (deletePs != null) {
                    deletePs.close();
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