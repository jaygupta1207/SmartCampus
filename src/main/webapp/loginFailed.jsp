<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>

<head>

<meta charset="UTF-8">

<title>SmartCampus - Login</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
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

.error-container {

    width: 450px;

    background: white;

    border-radius: 24px;

    padding: 45px 40px;

    text-align: center;

    box-shadow: 0 20px 50px rgba(0, 0, 0, 0.30);
}

/* Logo */

.logo {

    font-size: 30px;

    font-weight: 700;

    color: #111827;

    margin-bottom: 35px;
}

.logo span {

    color: #6366f1;
}

/* Error Icon */

.error-icon {

    width: 80px;

    height: 80px;

    margin: 0 auto 25px;

    border-radius: 50%;

    background: #fee2e2;

    display: flex;

    justify-content: center;

    align-items: center;

    font-size: 40px;
}

/* Heading */

.error-container h1 {

    font-size: 28px;

    color: #111827;

    margin-bottom: 15px;
}

/* Message */

.error-message {

    color: #6b7280;

    font-size: 16px;

    line-height: 1.6;

    margin-bottom: 30px;
}

/* Try Again Button */

.try-again-btn {

    display: inline-block;

    width: 100%;

    padding: 15px 20px;

    border-radius: 12px;

    background: linear-gradient(90deg, #4f46e5, #7c3aed);

    color: white;

    text-decoration: none;

    font-size: 16px;

    font-weight: 600;

    transition: 0.2s;
}

.try-again-btn:hover {

    transform: translateY(-1px);

    box-shadow: 0 8px 20px rgba(79, 70, 229, 0.30);
}

/* Help Text */

.help-text {

    margin-top: 22px;

    color: #9ca3af;

    font-size: 13px;
}

/* Responsive */

@media (max-width: 500px) {

    .error-container {

        width: 100%;

        padding: 35px 25px;
    }

    .error-container h1 {

        font-size: 24px;
    }
}

</style>

</head>


<body>

<%

    String deleted =
        request.getParameter("deleted");

    boolean isDeleted =
        "true".equals(deleted);

%>


<div class="error-container">

    <div class="logo">

        Smart<span>Campus</span>

    </div>


    <% if (isDeleted) { %>

        <!-- =========================
             DELETED ACCOUNT
        ========================== -->

        <div class="error-icon">

            🗑️

        </div>


        <h1>

            Account Deleted

        </h1>


        <p class="error-message">

            Your account has been moved to the

            <strong>Recycle Bin</strong>.

            <br>

            Please contact the administrator

            if you want to restore your account.

        </p>


        <a
            href="${pageContext.request.contextPath}/login.jsp"
            class="try-again-btn">

            ← Back to Login

        </a>


        <p class="help-text">

            Your account cannot be used while it is in the Recycle Bin.

        </p>


    <% } else { %>


        <!-- =========================
             NORMAL LOGIN FAILURE
        ========================== -->

        <div class="error-icon">

            ❌

        </div>


        <h1>

            Login Failed!

        </h1>


        <p class="error-message">

            Invalid email, password, role, or your email

            has not been verified.

        </p>


        <a
            href="${pageContext.request.contextPath}/login.jsp"
            class="try-again-btn">

            ← Try Again

        </a>


        <p class="help-text">

            Please check your credentials and try again.

        </p>


    <% } %>


</div>


</body>

</html>