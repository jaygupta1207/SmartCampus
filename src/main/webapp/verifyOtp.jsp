<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Verify Email - SmartCampus</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    background: linear-gradient(135deg, #eef2ff, #f8fafc);
    min-height: 100vh;

    display: flex;
    justify-content: center;
    align-items: center;
}

.verify-card {
    width: 450px;
    background: white;
    padding: 45px 40px;
    border-radius: 22px;

    box-shadow:
        0 20px 50px rgba(0, 0, 0, 0.12);

    text-align: center;
}

.logo {
    width: 65px;
    height: 65px;
    margin: 0 auto 20px;

    border-radius: 18px;

    background: linear-gradient(
        135deg,
        #4f46e5,
        #7c3aed
    );

    color: white;

    display: flex;
    justify-content: center;
    align-items: center;

    font-size: 30px;
    font-weight: bold;
}

h1 {
    color: #1e293b;
    font-size: 27px;
    margin-bottom: 10px;
}

.subtitle {
    color: #64748b;
    font-size: 15px;
    line-height: 1.6;
    margin-bottom: 28px;
}

.email-box {
    background: #f1f5f9;
    border-radius: 12px;

    padding: 13px;
    margin-bottom: 25px;

    color: #334155;
    font-size: 14px;
}

.otp-input {
    width: 100%;
    padding: 15px;

    border: 2px solid #e2e8f0;
    border-radius: 12px;

    outline: none;

    text-align: center;
    font-size: 24px;
    letter-spacing: 8px;
    font-weight: bold;

    color: #1e293b;

    transition: 0.3s;
}

.otp-input:focus {
    border-color: #6366f1;

    box-shadow:
        0 0 0 4px rgba(99, 102, 241, 0.1);
}

.verify-btn {
    width: 100%;

    margin-top: 20px;
    padding: 15px;

    border: none;
    border-radius: 12px;

    background: linear-gradient(
        135deg,
        #4f46e5,
        #7c3aed
    );

    color: white;

    font-size: 16px;
    font-weight: bold;

    cursor: pointer;

    transition: 0.3s;
}

.verify-btn:hover {
    transform: translateY(-2px);

    box-shadow:
        0 8px 20px rgba(79, 70, 229, 0.3);
}


/* Resend OTP Button */

.resend-btn {
    width: 100%;

    margin-top: 12px;
    padding: 13px;

    border: 2px solid #6366f1;
    border-radius: 12px;

    background: white;
    color: #4f46e5;

    font-size: 15px;
    font-weight: bold;

    cursor: pointer;

    transition: 0.3s;
}

.resend-btn:hover {
    background: #eef2ff;
}


/* Information */

.info {
    margin-top: 22px;

    font-size: 13px;
    color: #64748b;

    line-height: 1.6;
}


/* Back Button */

.back {
    display: inline-block;

    margin-top: 20px;

    color: #4f46e5;

    text-decoration: none;

    font-size: 14px;
    font-weight: 600;
}

.back:hover {
    text-decoration: underline;
}

</style>

</head>

<body>

<div class="verify-card">

    <div class="logo">
        SC
    </div>

    <h1>Verify Your Email</h1>

    <p class="subtitle">
        We've sent a 6-digit verification code to your
        Poornima Institute email address.
    </p>

    <div class="email-box">
        📧 Check your Poornima email inbox
    </div>


    <!-- Verify OTP -->

    <form action="verifyOtp" method="post">

        <input
            type="text"
            name="otp"
            class="otp-input"
            placeholder="000000"
            maxlength="6"
            pattern="[0-9]{6}"
            inputmode="numeric"
            required
        >

        <button
            type="submit"
            class="verify-btn">

            Verify OTP

        </button>

    </form>


    <!-- Resend OTP -->

    <form action="resendOtp" method="post">

        <button
            type="submit"
            class="resend-btn">

            ↻ Resend OTP

        </button>

    </form>


    <p class="info">

        🔐 OTP is valid for 5 minutes.<br>
        Please do not share your OTP with anyone.

    </p>


    <a href="register.jsp" class="back">
        ← Back to Registration
    </a>

</div>

</body>
</html>