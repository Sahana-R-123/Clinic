<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Session check
    Integer patientId = (session != null) ? (Integer) session.getAttribute("userId") : null;
    String patientName = (session != null) ? (String) session.getAttribute("name") : null;

    if (patientId == null || patientName == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String url = "jdbc:mysql://localhost:3306/clinic";
    String username = "root";
    String password = "Mysql@123";

    Class.forName("com.mysql.cj.jdbc.Driver");
%>

<!DOCTYPE html>
<html>
<head>
    <title>My Prescriptions</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            padding: 30px;
            background: #f0f2f5;
        }
        h2 {
            color: #333;
        }
        .appointment {
            background: #fff;
            padding: 15px;
            margin-bottom: 20px;
            border-left: 5px solid #007bff;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .appointment h3 {
            margin: 0 0 10px 0;
            color: #007bff;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            margin-top: 10px;
        }
        th, td {
            padding: 10px;
            border: 1px solid #ddd;
            text-align: center;
        }
        th {
            background: #007bff;
            color: white;
        }
        tr:nth-child(even) {
            background: #f9f9f9;
        }
        .back {
            margin-top: 20px;
            display: inline-block;
            text-decoration: none;
            background: #007bff;
            color: white;
            padding: 10px 16px;
            border-radius: 4px;
            font-weight: bold;
        }
        .back:hover {
            background: #0056b3;
        }

        .btn-bill {
            margin-top: 10px;
            display: inline-block;
            background: #28a745;
            color: white;
            padding: 8px 12px;
            text-decoration: none;
            border-radius: 4px;
            font-size: 14px;
        }
        .btn-bill:hover {
            background: #218838;
        }
    </style>
</head>
<body>

<h2>Welcome <%= patientName %>, here are your prescriptions</h2>

<%
    try (Connection conn = DriverManager.getConnection(url, username, password)) {
        String sql = "SELECT p.appointment_id, p.medicine_name, p.dosage, p.days, p.timings, p.created_at, " +
                     "d.full_name AS doctor_name, a.appointment_date " +
                     "FROM prescriptions p " +
                     "JOIN appointments a ON p.appointment_id = a.id " +
                     "JOIN doctors d ON a.doctor_id = d.doctor_id " +
                     "WHERE p.patient_id = ? " +
                     "ORDER BY a.appointment_date DESC, p.appointment_id";

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, patientId);
            try (ResultSet rs = stmt.executeQuery()) {

                int currentAppointmentId = -1;
                boolean hasData = false;

                while (rs.next()) {
                    hasData = true;
                    int appointmentId = rs.getInt("appointment_id");

                    if (appointmentId != currentAppointmentId) {
                        if (currentAppointmentId != -1) {
%>
        </table>
        <a class="btn-bill" href="ViewBill.jsp?appointmentId=<%= currentAppointmentId %>">💳 View Bill</a>
    </div>
<%
                        }
                        currentAppointmentId = appointmentId;
%>
    <div class="appointment">
        <h3>Appointment with Dr. <%= rs.getString("doctor_name") %> on 
            <%= new java.text.SimpleDateFormat("dd MMM yyyy").format(rs.getDate("appointment_date")) %></h3>
        <table>
            <tr>
                <th>Medicine</th>
                <th>Dosage</th>
                <th>Days</th>
                <th>Timings</th>
            </tr>
<%
                    }
%>
            <tr>
                <td><%= rs.getString("medicine_name") %></td>
                <td><%= rs.getString("dosage") %></td>
                <td><%= rs.getInt("days") %></td>
                <td><%= rs.getString("timings") %></td>
            </tr>
<%
                }

                if (hasData) {
%>
        </table>
        <a class="btn-bill" href="ViewBill.jsp?appointmentId=<%= currentAppointmentId %>">💳 View Bill</a>
    </div>
<%
                } else {
%>
    <p>No prescriptions found.</p>
<%
                }
            }
        }
    } catch (Exception e) {
%>
    <p style="color:red;">Error: <%= e.getMessage() %></p>
<%
    }
%>

<a href="patientDashboard.jsp" class="back">⬅ Back to Dashboard</a>

</body>
</html>
