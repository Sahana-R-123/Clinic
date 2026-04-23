<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String patientId = request.getParameter("patientId");
    if (patientId == null) {
        response.sendRedirect("listPatients.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Patient Actions</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f6f9;
            margin: 0;
            padding: 0;
        }
        .container {
            max-width: 500px;
            margin: 60px auto;
            padding: 40px;
            background-color: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            text-align: center;
        }
        h2 {
            color: #333;
            margin-bottom: 30px;
        }
        a {
            display: block;
            margin: 15px auto;
            padding: 12px;
            background: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            width: 80%;
            max-width: 300px;
            transition: background-color 0.3s ease;
        }
        a:hover {
            background: #0056b3;
        }
        .back-link {
            background: #28a745;
        }
        .back-link:hover {
            background: #218838;
        }
    </style>
</head>
<body>

<div class="container">
    

    <a href="viewPatientDetails.jsp?id=<%= patientId %>">🧾 View Profile</a>
    <a href="viewPatientAppointments.jsp?patientId=<%= patientId %>">📅 View Appointments</a>
    <a href="viewPatientPrescriptions.jsp?patientId=<%= patientId %>">💊 View Prescriptions</a>

    <a href="listPatients.jsp" class="back-link">← Back to View Patients</a>
</div>

</body>
</html>
