<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session != null) {
        session.invalidate();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Logged Out</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f8f9fa;
            text-align: center;
            padding-top: 100px;
        }
        a {
            display: inline-block;
            margin: 15px 20px;
            padding: 12px 25px;
            text-decoration: none;
            color: white;
            border-radius: 6px;
            font-size: 16px;
        }
        .login-btn {
            background-color: #28a745;
        }
        .login-btn:hover {
            background-color: #218838;
        }
        .signup-btn {
            background-color: #007bff;
        }
        .signup-btn:hover {
            background-color: #0056b3;
        }
    </style>
</head>
<body>
    <h2>You have been successfully logged out.</h2>
    <a href="login.jsp" class="login-btn">Login Again</a>
    <a href="signup.jsp" class="signup-btn">Sign Up</a>
</body>
</html>
