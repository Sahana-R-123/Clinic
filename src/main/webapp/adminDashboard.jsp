<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String name = (session != null) ? (String) session.getAttribute("name") : null;
    if (name == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Clinic Admin Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f8f9fa;
            margin: 0;
            padding: 0;
        }
        .container {
            padding: 40px;
            max-width: 700px;
            margin: auto;
        }
        h2 {
            color: #333;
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
    <h2>Welcome, <%= name %>!</h2>
    <p>Choose an option below:</p>

    
    <a href="listDoctors.jsp" class="button">✏️ Edit Doctor</a>
    <!--<a href="listDoctors.jsp" class="button">🗑️ Delete Doctor</a>-->
    <a href="AdminAppointments.jsp" class="button">📅 Manage Appointments</a>
    <a href="listPatients.jsp" class="button">🧑‍⚕️ View Patients</a>
    <a href="manageMedicines.jsp" class="button">💊 Manage Medicine List</a>
    <a href="logout.jsp" class="button logout">🚪 Logout</a>
</div>

</body>
</html>
