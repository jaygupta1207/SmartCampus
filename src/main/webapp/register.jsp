<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<meta name="viewport"
    content="width=device-width, initial-scale=1.0">

<title>Smart Campus | Create Account</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: "Segoe UI", Arial, sans-serif;
}

body {
    min-height: 100vh;

    background:
        linear-gradient(
            135deg,
            #0f172a,
            #1e1b4b,
            #312e81
        );

    display: flex;
    justify-content: center;
    align-items: center;

    padding: 30px;
}


/* =========================
   MAIN CARD
========================= */

.register-card {

    width: 900px;
    max-width: 100%;
    min-height: 570px;

    background: rgba(255,255,255,0.97);

    border-radius: 25px;

    overflow: hidden;

    display: flex;

    box-shadow:
        0 25px 60px rgba(0,0,0,0.35);
}


/* =========================
   LEFT SECTION
========================= */

.left-section {

    width: 42%;

    background:
        linear-gradient(
            160deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    padding: 55px 40px;

    display: flex;
    flex-direction: column;
    justify-content: center;
}

.logo {

    font-size: 32px;
    font-weight: 700;

    margin-bottom: 12px;

    white-space: nowrap;
}

.logo span {
    color: #c4b5fd;
}

.left-section h2 {

    font-size: 30px;
    margin-bottom: 15px;
}

.left-section p {

    color: #e0e7ff;

    line-height: 1.7;

    font-size: 15px;
}

.features {
    margin-top: 35px;
}

.feature {

    display: flex;
    align-items: center;

    margin: 18px 0;

    font-size: 14px;
}

.feature-icon {

    width: 38px;
    height: 38px;

    border-radius: 50%;

    background:
        rgba(255,255,255,0.18);

    display: flex;

    align-items: center;
    justify-content: center;

    margin-right: 12px;

    font-size: 18px;
}


/* =========================
   RIGHT SECTION
========================= */

.right-section {

    width: 58%;

    padding: 45px 50px;
}

.right-section h1 {

    color: #111827;

    font-size: 28px;

    margin-bottom: 7px;
}

.subtitle {

    color: #6b7280;

    font-size: 14px;

    margin-bottom: 28px;
}


/* =========================
   FORM
========================= */

.form-row {

    display: flex;

    gap: 18px;
}

.form-group {

    width: 100%;

    margin-bottom: 18px;
}

.form-group label {

    display: block;

    font-size: 13px;

    font-weight: 600;

    color: #374151;

    margin-bottom: 7px;
}

.input-box {

    position: relative;
}

.input-box span {

    position: absolute;

    left: 14px;
    top: 13px;

    font-size: 16px;

    z-index: 2;
}

input,
select {

    width: 100%;

    padding:
        13px
        14px
        13px
        42px;

    border:
        1px solid #d1d5db;

    border-radius: 10px;

    outline: none;

    font-size: 14px;

    background: #f9fafb;

    transition: 0.3s;
}

select {

    padding-left: 42px;

    cursor: pointer;
}

input:focus,
select:focus {

    border-color: #6366f1;

    background: white;

    box-shadow:
        0 0 0 3px
        rgba(99,102,241,0.12);
}


/* =========================
   PASSWORD SHOW/HIDE
========================= */

.password-toggle {

    position: absolute;

    right: 12px;
    top: 50%;

    transform: translateY(-50%);

    border: none;

    background: transparent;

    cursor: pointer;

    font-size: 19px;

    padding: 3px;

    z-index: 3;
}

.password-toggle:hover {
    opacity: 0.7;
}


/* =========================
   REGISTER BUTTON
========================= */

.register-btn {

    width: 100%;

    border: none;

    padding: 14px;

    margin-top: 5px;

    border-radius: 10px;

    background:
        linear-gradient(
            90deg,
            #4f46e5,
            #7c3aed
        );

    color: white;

    font-size: 15px;

    font-weight: 600;

    cursor: pointer;

    transition: 0.3s;
}

.register-btn:hover {

    transform: translateY(-2px);

    box-shadow:
        0 8px 20px
        rgba(79,70,229,0.35);
}


/* =========================
   LOGIN
========================= */

.login-text {

    text-align: center;

    margin-top: 20px;

    color: #6b7280;

    font-size: 13px;
}

.login-text a {

    color: #4f46e5;

    text-decoration: none;

    font-weight: 600;
}

.login-text a:hover {
    text-decoration: underline;
}


/* =========================
   MOBILE
========================= */

@media (max-width: 750px) {

    .register-card {
        flex-direction: column;
    }

    .left-section,
    .right-section {
        width: 100%;
    }

    .left-section {
        padding: 35px;
    }

    .features {
        display: none;
    }

    .right-section {
        padding: 35px;
    }

    .form-row {
        flex-direction: column;
        gap: 0;
    }

}

</style>

</head>


<body>


<div class="register-card">


    <!-- =========================
         LEFT SIDE
    ========================== -->

    <div class="left-section">

        <div class="logo">
            Smart<span>Campus</span>
        </div>


        <h2>
            Welcome to Smart Campus
        </h2>


        <p>
            Create your account and become a part of
            our smart campus complaint management system.
        </p>


        <div class="features">


            <div class="feature">

                <div class="feature-icon">
                    🎓
                </div>

                <span>
                    Student & Faculty platform
                </span>

            </div>


            <div class="feature">

                <div class="feature-icon">
                    🛡️
                </div>

                <span>
                    Secure account management
                </span>

            </div>


            <div class="feature">

                <div class="feature-icon">
                    ⚡
                </div>

                <span>
                    Fast complaint tracking
                </span>

            </div>


            <div class="feature">

                <div class="feature-icon">
                    📊
                </div>

                <span>
                    Smart campus services
                </span>

            </div>


        </div>

    </div>


    <!-- =========================
         RIGHT SIDE
    ========================== -->

    <div class="right-section">


        <h1>
            Create Account
        </h1>


        <p class="subtitle">
            Fill in your details to get started
        </p>


        <form action="register" method="post">


            <!-- NAME + EMAIL -->

            <div class="form-row">


                <div class="form-group">

                    <label>
                        Full Name
                    </label>

                    <div class="input-box">

                        <span>👤</span>

                        <input
                            type="text"
                            name="name"
                            placeholder="Enter your name"
                            required>

                    </div>

                </div>


                <div class="form-group">

                    <label>
                        Email Address
                    </label>

                    <div class="input-box">

                        <span>✉️</span>

                        <input
                            type="email"
                            name="email"
                            placeholder="Enter your Poornima email"
                            required>

                    </div>

                </div>


            </div>


            <!-- PHONE + DEPARTMENT -->

            <div class="form-row">


                <div class="form-group">

                    <label>
                        Phone Number
                    </label>

                    <div class="input-box">

                        <span>📱</span>

                        <input
                            type="tel"
                            name="phone"
                            placeholder="Enter 10-digit mobile number"
                            maxlength="10"
                            minlength="10"
                            pattern="[6-9][0-9]{9}"
                            inputmode="numeric"
                            required>

                    </div>

                </div>


                <div class="form-group">

                    <label>
                        Department
                    </label>

                    <div class="input-box">

                        <span>🏫</span>

                        <select name="department" required>

                            <option value="">
                                Select Department
                            </option>

                            <option value="CSE">
                                CSE
                            </option>

                            <option value="AD">
                                AI & DS
                            </option>

                            <option value="IoT">
                                IoT
                            </option>

                            <option value="ECE">
                                Electronics
                            </option>

                            <option value="ME">
                                Mechanical
                            </option>

                            <option value="CE">
                                Civil
                            </option>

                            <option value="EE">
                                Electrical
                            </option>

                        </select>

                    </div>

                </div>


            </div>


            <!-- ACCOUNT TYPE -->

            <div class="form-group">

                <label>
                    Account Type
                </label>

                <div class="input-box">

                    <span>👥</span>

                    <select
                        name="role"
                        required>

                        <option value="">
                            Select Account Type
                        </option>

                        <option value="STUDENT">
                            Student
                        </option>

                        <option value="FACULTY">
                            Faculty
                        </option>

                    </select>

                </div>

            </div>


            <!-- PASSWORD -->

            <div class="form-group">

                <label>
                    Password
                </label>

                <div class="input-box">

                    <span>🔒</span>

                    <input
                        type="password"
                        id="registerPassword"
                        name="password"
                        placeholder="Create a strong password"
                        required>

                    <button
                        type="button"
                        class="password-toggle"
                        onclick="togglePassword('registerPassword', this)"
                        aria-label="Show password">

                        👁️

                    </button>

                </div>

            </div>


            <!-- BUTTON -->

            <button
                type="submit"
                class="register-btn">

                Create Account →

            </button>


            <!-- LOGIN -->

            <div class="login-text">

                Already have an account?

                <a href="login.jsp">
                    Login here
                </a>

            </div>


        </form>


    </div>

</div>


<script>

function togglePassword(inputId, button) {

    const input =
        document.getElementById(inputId);

    if (input.type === "password") {

        input.type = "text";

        button.textContent = "🙈";

        button.setAttribute(
            "aria-label",
            "Hide password"
        );

    } else {

        input.type = "password";

        button.textContent = "👁️";

        button.setAttribute(
            "aria-label",
            "Show password"
        );

    }

}

</script>


</body>
</html>