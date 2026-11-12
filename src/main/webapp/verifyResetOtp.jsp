<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>SmartCampus - Verify OTP</title>

<style>

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(135deg, #1e1b4b, #4f46e5);
    padding: 20px;
}

.otp-container {
    width: 450px;
    background: white;
    border-radius: 24px;
    padding: 45px 40px;
    text-align: center;
    box-shadow: 0 20px 50px rgba(0,0,0,0.30);
}

.logo {
    font-size: 30px;
    font-weight: 700;
    color: #111827;
    margin-bottom: 35px;
}

.logo span {
    color: #6366f1;
}

.icon {
    width: 80px;
    height: 80px;
    margin: 0 auto 25px;
    border-radius: 50%;
    background: #eef2ff;
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 40px;
}

h1 {
    font-size: 28px;
    color: #111827;
    margin-bottom: 12px;
}

.description {
    color: #6b7280;
    font-size: 15px;
    line-height: 1.6;
    margin-bottom: 28px;
}

.form-group {
    text-align: left;
    margin-bottom: 22px;
}

label {
    display: block;
    color: #374151;
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 8px;
}

input {
    width: 100%;
    padding: 15px;
    border: 1px solid #d1d5db;
    border-radius: 12px;
    font-size: 18px;
    text-align: center;
    letter-spacing: 5px;
    outline: none;
}

input:focus {
    border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.12);
}

.verify-btn {
    width: 100%;
    padding: 15px 20px;
    border: none;
    border-radius: 12px;
    background: linear-gradient(90deg, #4f46e5, #7c3aed);
    color: white;
    font-size: 16px;
    font-weight: 600;
    cursor: pointer;
    transition: 0.2s;
}

.verify-btn:hover {
    transform: translateY(-1px);
    box-shadow: 0 8px 20px rgba(79,70,229,0.30);
}

.back-link {
    display: inline-block;
    margin-top: 22px;
    color: #6366f1;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
}

.back-link:hover {
    text-decoration: underline;
}

.help-text {
    margin-top: 18px;
    color: #9ca3af;
    font-size: 13px;
}

@media (max-width: 500px) {

    .otp-container {
        width: 100%;
        padding: 35px 25px;
    }

    h1 {
        font-size: 24px;
    }
}

</style>

</head>

<body>

<div class="otp-container">

    <div class="logo">
        Smart<span>Campus</span>
    </div>

    <div class="icon">
        🔐
    </div>

    <h1>Verify OTP</h1>

    <p class="description">
        Enter the 6-digit OTP sent to your
        registered Poornima email address.
    </p>

    <form action="verifyResetOtp" method="post">

        <div class="form-group">

            <label for="otp">Enter OTP</label>

            <input
                type="text"
                id="otp"
                name="otp"
                placeholder="Enter OTP"
                maxlength="6"
                pattern="[0-9]{6}"
                inputmode="numeric"
                required>

        </div>

        <button type="submit" class="verify-btn">
            Verify OTP
        </button>

    </form>

    <a href="forgotPassword.jsp" class="back-link">
        ← Back
    </a>

    <div class="help-text">
        OTP is valid for 5 minutes.
    </div>

</div>

</body>
</html>