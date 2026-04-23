<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.clinic.servlets.DoctorListServlet.Doctor" %>

<%
    List<Doctor> doctors = (List<Doctor>) request.getAttribute("doctors");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Available Doctors</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f0f2f5;
            padding: 30px;
        }
        h2 {
            color: #333;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
            margin-top: 20px;
        }
        th, td {
            padding: 12px;
            border: 1px solid #ddd;
            text-align: left;
        }
        th {
            background: #007bff;
            color: white;
        }
        tr:hover {
            background: #f1f1f1;
        }
        .back-btn {
            margin-top: 20px;
            display: inline-block;
            padding: 10px 18px;
            background: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
        .back-btn:hover {
            background: #218838;
        }
    </style>
</head>
<body>

<h2>List of Available Doctors</h2>

<table>
    <tr>
        <th>Doctor Name</th>
        <th>Specialization</th>
        <th>Availability</th>
    </tr>

    <%
        if (doctors != null && !doctors.isEmpty()) {
            for (Doctor doc : doctors) {
    %>
        <tr>
            <td><%= doc.name %></td>
            <td><%= doc.specialization %></td>
            <td><%= doc.availability %></td>
        </tr>
    <%
            }
        } else {
    %>
        <tr><td colspan="3">No doctors found.</td></tr>
    <%
        }
    %>
</table>

<a href="patientDashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>

</body>
</html>
