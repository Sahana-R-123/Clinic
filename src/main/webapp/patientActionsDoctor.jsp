<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String patientId = request.getParameter("patientId");
    String doctorId = request.getParameter("doctorId");

    if (patientId == null || doctorId == null) {
        out.println("<h3 style='color: red; text-align: center;'>Missing patient or doctor ID.</h3>");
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
            background-color: #f7f7f7;
            display: flex;
            flex-direction: column;
            align-items: center;
            padding-top: 50px;
        }

        .action-btn {
            width: 320px;
            height: 55px;
            margin: 10px 0;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            font-size: 18px;
            font-weight: 500;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 8px;
            transition: background-color 0.3s ease;
        }

        .action-btn:hover {
            background-color: #0056b3;
        }

        .back-btn {
            background-color: #28a745;
        }

        .back-btn:hover {
            background-color: #1e7e34;
        }

        h2 {
            color: #333;
            margin-bottom: 30px;
        }
    </style>
</head>
<body>

    

    <a class="action-btn" href="viewPatientDetailsDoctor.jsp?patientId=<%= patientId %>">📋 View Profile</a>
    <a class="action-btn" href="viewPatientAppointmentsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorId %>">🗓️ View Appointments</a>
    <a class="action-btn" href="viewPatientPrescriptionsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorId %>">💊 View Prescriptions</a>
    <a class="action-btn back-btn" href="approvedPatients.jsp?doctorId=<%= doctorId %>">← Back to View Patients</a>

</body>
</html>
