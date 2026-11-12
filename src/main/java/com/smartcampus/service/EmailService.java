package com.smartcampus.service;

import java.io.InputStream;
import java.util.Properties;
import java.security.SecureRandom;

import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

public class EmailService {

    private static final String FROM_EMAIL = "smartcampus456@gmail.com";

    private static final String APP_PASSWORD =
            System.getenv("SMARTCAMPUS_EMAIL_PASSWORD");

    // Generate random 6-digit OTP
    public static String generateOTP() {

        SecureRandom random = new SecureRandom();

        int otp = 100000 + random.nextInt(900000);

        return String.valueOf(otp);
    }

    // Send OTP to user's email
    public static boolean sendOTP(String recipientEmail, String otp) {

        try {

            // Load SMTP configuration
            Properties props = new Properties();

            InputStream input = EmailService.class
                    .getClassLoader()
                    .getResourceAsStream("email.properties");

            if (input == null) {
                System.out.println("email.properties not found!");
                return false;
            }

            props.load(input);
            input.close();

            // Gmail authentication
            Session session = Session.getInstance(
                    props,
                    new Authenticator() {

                        protected PasswordAuthentication
                        getPasswordAuthentication() {

                            return new PasswordAuthentication(
                                    FROM_EMAIL,
                                    APP_PASSWORD
                            );
                        }
                    }
            );

            // Create email
            Message message = new MimeMessage(session);

            message.setFrom(
                    new InternetAddress(FROM_EMAIL)
            );

            message.setRecipients(
                    Message.RecipientType.TO,
                    InternetAddress.parse(recipientEmail)
            );

            message.setSubject(
                    "SmartCampus - Email Verification OTP"
            );

            String emailBody =
                    "Dear Student,\n\n"
                    + "Welcome to SmartCampus Complaint Management System.\n\n"
                    + "Your Email Verification OTP is:\n\n"
                    + "        " + otp + "\n\n"
                    + "This OTP is valid for 5 minutes.\n\n"
                    + "Please do not share this OTP with anyone.\n\n"
                    + "If you did not request this verification, "
                    + "please ignore this email.\n\n"
                    + "Regards,\n"
                    + "SmartCampus Team";

            message.setText(emailBody);

            // Send email
            Transport.send(message);

            System.out.println(
                    "OTP sent successfully to: "
                    + recipientEmail
            );

            return true;

        } catch (Exception e) {

            e.printStackTrace();

            return false;
        }
    }
}