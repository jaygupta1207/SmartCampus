<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>SmartCampus - Reset Password</title>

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

.reset-container {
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

/* ERROR MESSAGE */

.error-message {
    background: #fee2e2;
    color: #b91c1c;
    padding: 12px 15px;
    border-radius: 10px;
    margin-bottom: 20px;
    font-size: 14px;
    font-weight: 600;
    text-align: center;
}

.form-group {
    text-align: left;
    margin-bottom: 20px;
}

label {
    display: block;
    color: #374151;
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 8px;
}

/* PASSWORD FIELD */

.password-wrapper {
    position: relative;
    width: 100%;
}

.password-wrapper input {
    width: 100%;
    padding: 14px 48px 14px 15px;
    border: 1px solid #d1d5db;
    border-radius: 12px;
    font-size: 15px;
    outline: none;
}

.password-wrapper input:focus {
    border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.12);
}

/* EYE BUTTON */

.toggle-password {
    position: absolute;
    right: 14px;
    top: 50%;
    transform: translateY(-50%);
    border: none;
    background: transparent;
    cursor: pointer;
    font-size: 20px;
    padding: 3px;
    color: #6b7280;
}

.toggle-password:hover {
    color: #4f46e5;
}

.reset-btn {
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
    margin-top: 5px;
}

.reset-btn:hover {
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

    .reset-container {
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

<div class="reset-container">

    <%
        String error = request.getParameter("error");

        if ("mismatch".equals(error)) {
    %>

        <div class="error-message">
            New Password and Confirm Password do not match.
        </div>

    <%
        }
    %>

    <div class="logo">
        Smart<span>Campus</span>
    </div>

    <div class="icon">
        🔑
    </div>

    <h1>Reset Password</h1>

    <p class="description">
        Create a new password for your SmartCampus account.
    </p>

    <form action="resetPassword" method="post">

        <!-- NEW PASSWORD -->

        <div class="form-group">

            <label for="newPassword">
                New Password
            </label>

            <div class="password-wrapper">

                <input
                    type="password"
                    id="newPassword"
                    name="newPassword"
                    placeholder="Enter new password"
                    required>

                <button
                    type="button"
                    class="toggle-password"
                    onclick="togglePassword('newPassword', this)"
                    aria-label="Show password">
                    👁️
                </button>

            </div>

        </div>

        <!-- CONFIRM PASSWORD -->

        <div class="form-group">

            <label for="confirmPassword">
                Confirm Password
            </label>

            <div class="password-wrapper">

                <input
                    type="password"
                    id="confirmPassword"
                    name="confirmPassword"
                    placeholder="Confirm new password"
                    required>

                <button
                    type="button"
                    class="toggle-password"
                    onclick="togglePassword('confirmPassword', this)"
                    aria-label="Show password">
                    👁️
                </button>

            </div>

        </div>

        <button type="submit" class="reset-btn">
            Reset Password
        </button>

    </form>

    <a href="login.jsp" class="back-link">
        ← Back to Login
    </a>

    <div class="help-text">
        Your new password will be securely encrypted.
    </div>

</div>

<script>

function togglePassword(inputId, button) {

    const input = document.getElementById(inputId);

    if (input.type === "password") {

        input.type = "text";
        button.textContent = "🙈";
        button.setAttribute("aria-label", "Hide password");

    } else {

        input.type = "password";
        button.textContent = "👁️";
        button.setAttribute("aria-label", "Show password");

    }
}

</script>

</body>
</html>