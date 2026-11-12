<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>SmartCampus - Login</title>

<style>

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
    font-family: Arial, sans-serif;
}

body {
    min-height: 100vh;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(135deg, #17124f, #4338ca);
}

.login-container {
    width: 900px;
    min-height: 570px;
    display: flex;
    background: white;
    border-radius: 28px;
    overflow: hidden;
    box-shadow: 0 20px 50px rgba(0,0,0,0.3);
}

/* LEFT SIDE */

.left-panel {
    width: 45%;
    padding: 60px 50px;
    color: white;
    background: linear-gradient(160deg, #4f46e5, #7c3aed);
}

.logo {
    font-size: 32px;
    font-weight: bold;
    margin-bottom: 60px;
}

.logo span {
    color: #c4b5fd;
}

.left-panel h1 {
    font-size: 38px;
    line-height: 1.2;
    margin-bottom: 20px;
}

.left-panel p {
    font-size: 17px;
    line-height: 1.7;
    color: #eee;
}

.features {
    margin-top: 45px;
}

.feature {
    display: flex;
    align-items: center;
    margin: 22px 0;
    font-size: 16px;
}

.icon {
    width: 42px;
    height: 42px;
    border-radius: 50%;
    background: rgba(255,255,255,0.2);
    display: flex;
    justify-content: center;
    align-items: center;
    margin-right: 15px;
    font-size: 20px;
}

/* RIGHT SIDE */

.right-panel {
    width: 55%;
    padding: 60px 65px;
}

.right-panel h2 {
    font-size: 34px;
    color: #111827;
    margin-bottom: 10px;
}

.subtitle {
    color: #6b7280;
    margin-bottom: 40px;
}

.form-group {
    margin-bottom: 25px;
}

.form-group label {
    display: block;
    margin-bottom: 9px;
    font-weight: bold;
    color: #374151;
}

.form-group input,
.form-group select {
    width: 100%;
    padding: 15px;
    border: 1px solid #d1d5db;
    border-radius: 12px;
    font-size: 15px;
    outline: none;
}

.form-group input:focus,
.form-group select:focus {
    border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.15);
}

/* PASSWORD */

.password-wrapper {
    position: relative;
    width: 100%;
}

.password-wrapper input {
    padding-right: 50px;
}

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

/* LOGIN BUTTON */

.login-btn {
    width: 100%;
    padding: 16px;
    border: none;
    border-radius: 12px;
    background: linear-gradient(90deg, #4f46e5, #7c3aed);
    color: white;
    font-size: 17px;
    font-weight: bold;
    cursor: pointer;
    margin-top: 10px;
}

.login-btn:hover {
    opacity: 0.9;
}

/* FORGOT PASSWORD */

.forgot-password {
    text-align: right;
    margin-top: 12px;
}

.forgot-password a {
    color: #4f46e5;
    text-decoration: none;
    font-size: 14px;
    font-weight: bold;
}

.forgot-password a:hover {
    text-decoration: underline;
}

/* REGISTER */

.register-text {
    text-align: center;
    margin-top: 25px;
    color: #6b7280;
}

.register-text a {
    color: #4f46e5;
    text-decoration: none;
    font-weight: bold;
}

.register-text a:hover {
    text-decoration: underline;
}

/* RESPONSIVE */

@media(max-width: 750px) {

    .login-container {
        width: 95%;
        flex-direction: column;
    }

    .left-panel,
    .right-panel {
        width: 100%;
    }

}

</style>

</head>

<body>

<div class="login-container">

    <!-- LEFT PANEL -->

    <div class="left-panel">

        <div class="logo">
            Smart<span>Campus</span>
        </div>

        <h1>Welcome Back!</h1>

        <p>
            Login to access your Smart Campus Complaint
            Management System.
        </p>

        <div class="features">

            <div class="feature">
                <div class="icon">🎓</div>
                Student Services
            </div>

            <div class="feature">
                <div class="icon">👨‍🏫</div>
                Faculty Management
            </div>

            <div class="feature">
                <div class="icon">🛡️</div>
                Secure Login
            </div>

            <div class="feature">
                <div class="icon">⚡</div>
                Fast Complaint Tracking
            </div>

        </div>

    </div>


    <!-- RIGHT PANEL -->

    <div class="right-panel">

        <h2>Sign In</h2>

        <p class="subtitle">
            Enter your credentials to continue
        </p>


        <form action="login" method="post">

            <!-- EMAIL -->

            <div class="form-group">

                <label>Email Address</label>

                <input
                    type="email"
                    name="email"
                    placeholder="Enter your email"
                    required>

            </div>


            <!-- PASSWORD -->

            <div class="form-group">

                <label>Password</label>

                <div class="password-wrapper">

                    <input
                        type="password"
                        id="loginPassword"
                        name="password"
                        placeholder="Enter your password"
                        required>

                    <button
                        type="button"
                        class="toggle-password"
                        onclick="togglePassword('loginPassword', this)"
                        aria-label="Show password">
                        👁️
                    </button>

                </div>

            </div>


            <!-- FORGOT PASSWORD -->

            <div class="forgot-password">

                <a href="forgotPassword.jsp">
                    Forgot Password?
                </a>

            </div>


            <!-- ROLE -->

            <div class="form-group">

                <label>Login As</label>

                <select name="role" required>

                    <option value="">
                        Select Role
                    </option>

                    <option value="STUDENT">
                        Student
                    </option>

                    <option value="FACULTY">
                        Faculty
                    </option>

                    <option value="MANAGEMENT">
                        Management
                    </option>

                    <option value="ADMIN">
                        Admin
                    </option>

                </select>

            </div>


            <!-- LOGIN BUTTON -->

            <button type="submit" class="login-btn">
                Login →
            </button>

        </form>


        <!-- REGISTER -->

        <div class="register-text">

            Don't have an account?

            <a href="register.jsp">
                Create Account
            </a>

        </div>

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