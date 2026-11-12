<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String suspended = request.getParameter("suspended");
    boolean isSuspended = "true".equalsIgnoreCase(suspended);

    String title;
    String message;
    String subMessage;

    if (isSuspended) {
        title = "Complaint Submission Restricted";
        message = "Your account is currently suspended.";
        subMessage = "You cannot submit new complaints during the suspension period.";
    } else {
        title = "Complaint Submission Failed!";
        message = "We were unable to submit your complaint.";
        subMessage = "Please check your details and try again.";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>
        <%= isSuspended ? "Complaint Submission Restricted" : "Complaint Submission Failed" %>
    </title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #312e81, #4f46e5, #4338ca);
            padding: 20px;
        }

        .container {
            width: 100%;
            max-width: 620px;
            background: #ffffff;
            border-radius: 28px;
            padding: 55px 45px;
            text-align: center;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.25);
        }

        .logo {
            font-size: 38px;
            font-weight: 800;
            color: #111827;
            margin-bottom: 35px;
        }

        .logo span {
            color: #6366f1;
        }

        .icon {
            width: 105px;
            height: 105px;
            margin: 0 auto 30px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 55px;
            background: <%= isSuspended ? "#fff3cd" : "#ffe4e6" %>;
        }

        h1 {
            font-size: 32px;
            color: #111827;
            margin-bottom: 18px;
        }

        .message {
            font-size: 19px;
            font-weight: 600;
            color: #374151;
            margin-bottom: 10px;
        }

        .sub-message {
            font-size: 16px;
            line-height: 1.6;
            color: #6b7280;
            margin-bottom: 28px;
        }

        .notice {
            background: #fff7ed;
            border: 1px solid #fed7aa;
            border-radius: 14px;
            padding: 18px;
            margin-bottom: 28px;
            color: #9a3412;
            font-size: 15px;
            line-height: 1.6;
        }

        .notice strong {
            display: block;
            margin-bottom: 5px;
        }

        .btn {
            display: inline-block;
            width: 100%;
            padding: 16px 25px;
            border-radius: 14px;
            text-decoration: none;
            color: white;
            font-size: 17px;
            font-weight: 700;
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            transition: 0.25s ease;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px rgba(79, 70, 229, 0.3);
        }

        .footer {
            margin-top: 25px;
            color: #9ca3af;
            font-size: 14px;
        }

        @media (max-width: 600px) {
            .container {
                padding: 40px 25px;
            }

            .logo {
                font-size: 32px;
            }

            h1 {
                font-size: 27px;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="logo">
        Smart<span>Campus</span>
    </div>

    <div class="icon">
        <%= isSuspended ? "🔒" : "❌" %>
    </div>

    <h1>
        <%= title %>
    </h1>

    <p class="message">
        <%= message %>
    </p>

    <p class="sub-message">
        <%= subMessage %>
    </p>

    <% if (isSuspended) { %>

        <div class="notice">
            <strong>🔒 Account Temporarily Suspended</strong>
            Your account access to complaint submission has been
            temporarily restricted by the administration.
        </div>

    <% } %>

    <a href="studentDashboard.jsp" class="btn">
        ← Back to Dashboard
    </a>

    <div class="footer">
        <% if (isSuspended) { %>
            You can submit complaints again after your suspension period ends.
        <% } else { %>
            If the problem continues, please try again later.
        <% } %>
    </div>

</div>

</body>
</html>