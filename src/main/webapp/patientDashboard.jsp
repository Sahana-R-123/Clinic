<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String name = (session != null) ? (String) session.getAttribute("name") : null;
    String role = (session != null) ? (String) session.getAttribute("role") : null;
    if (name == null || role == null || !"patient".equalsIgnoreCase(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Patient Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f0f4ff;
            margin: 0;
            padding: 0;
        }
        .container {
            padding: 40px;
            max-width: 700px;
            margin: auto;
        }
        h2 {
            color: #003366;
        }
        .button {
            display: block;
            margin: 20px 0;
            padding: 12px 20px;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            text-align: center;
        }
        .button:hover {
            background-color: #0056b3;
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
    <h2>Welcome, <%= name %>!</h2>
    <p>Choose an option below:</p>

	<a href="DoctorListServlet" class="button">👨‍⚕️ View Doctors</a>
    <a href="bookAppointment.jsp" class="button">📅 Book Appointment</a>
    <a href="viewAppointments.jsp" class="button">🗓️ View My Appointments</a>
    <a href="ViewMyPrescriptions.jsp" class="button">💊 View Prescriptions</a>
    <a href="patient-details" class="button">🧑‍⚕️ My Details</a>
    <a href="logout.jsp" class="button logout">🚪 Logout</a>
</div>

</body>
</html>
