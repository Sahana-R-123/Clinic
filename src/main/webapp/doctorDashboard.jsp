<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String name = (session != null) ? (String) session.getAttribute("name") : null;
    String role = (session != null) ? (String) session.getAttribute("role") : null;
    Integer userId = (session != null) ? (Integer) session.getAttribute("userId") : null;

    if (name == null || role == null || userId == null || !"doctor".equalsIgnoreCase(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    int doctorId = -1;

    // Fetch doctor_id from doctors table using user_id
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

        PreparedStatement stmt = conn.prepareStatement("SELECT doctor_id FROM doctors WHERE user_id = ?");
        stmt.setInt(1, userId);
        ResultSet rs = stmt.executeQuery();

        if (rs.next()) {
            doctorId = rs.getInt("doctor_id");
        }

        rs.close();
        stmt.close();
        conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }

    if (doctorId == -1) {
%>
        <h3 style="color: red; text-align: center;">Doctor ID not found. Please contact admin.</h3>
        <a href="logout.jsp" style="display: block; text-align: center; margin-top: 20px;">Logout</a>
<%
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Doctor Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #e9f7ef;
            margin: 0;
            padding: 0;
        }
        .container {
            padding: 40px;
            max-width: 700px;
            margin: auto;
        }
        h2 {
            color: #155724;
        }
        .button {
            display: block;
            margin: 20px 0;
            padding: 12px 20px;
            background-color: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            text-align: center;
            font-size: 16px;
        }
        .button:hover {
            background-color: #218838;
        }
        .logout {
            background-color: #dc3545;
        }
        .logout:hover {
            background-color: #c82333;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Welcome, Dr. <%= name %>!</h2>
    <p>Choose an option below:</p>

    <a href="DoctorAppointments.jsp" class="button">📅 View Appointments</a>
    <a href="approvedPatients.jsp?doctorId=<%= doctorId %>" class="button">🧑‍⚕️ View Patients</a>
    <a href="logout.jsp" class="button logout">🚪 Logout</a>
</div>

</body>
</html>
