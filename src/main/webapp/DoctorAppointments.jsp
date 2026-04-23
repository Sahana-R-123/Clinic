<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.http.*, javax.servlet.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Check doctor login session
    Integer doctorId = (session != null) ? (Integer) session.getAttribute("doctorId") : null;
    String doctorName = (session != null) ? (String) session.getAttribute("name") : null;

    if (doctorId == null || doctorName == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // DB connection details
    String url = "jdbc:mysql://localhost:3306/clinic";
    String username = "root";
    String password = "Mysql@123";

    Class.forName("com.mysql.cj.jdbc.Driver");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Doctor Dashboard - Approved Appointments</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f8f9fa;
            padding: 40px;
        }
        h2 {
            color: #333;
            margin-bottom: 20px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
            background: white;
            box-shadow: 0 0 5px rgba(0,0,0,0.1);
        }
        th, td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: center;
        }
        th {
            background: #007bff;
            color: white;
        }
        tr:nth-child(even) {
            background: #f2f2f2;
        }
        .status-approved {
            color: #28a745;
            font-weight: bold;
        }
        .back {
            margin-top: 20px;
            display: inline-block;
            text-decoration: none;
            background: #007bff;
            color: white;
            padding: 10px 18px;
            border-radius: 4px;
        }
        .back:hover {
            background: #0056b3;
        }
        .prescribe-button, .view-button {
            background-color: #28a745;
            color: white;
            padding: 5px 10px;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
        .view-button {
            background-color: #17a2b8;
        }
        .prescribe-button:hover {
            background-color: #218838;
        }
        .view-button:hover {
            background-color: #138496;
        }
    </style>
</head>
<body>

<h2>Welcome Dr. <%= doctorName %>, Here are your Approved Appointments</h2>

<table>
    <tr>
        <th>Appointment ID</th>
        <th>Patient Name</th>
        <th>Date</th>
        <th>Time Slot</th>
        <th>Reason</th>
        <th>Token Number</th>
        <th>Add Prescription</th>
        <th>View Prescription</th>
    </tr>

<%
    try (Connection conn = DriverManager.getConnection(url, username, password)) {
        String sql = "SELECT a.id, u.id AS patient_id, u.name AS patient_name, a.appointment_date, a.time_slot, " +
                     "a.reason, a.token_number " +
                     "FROM appointments a " +
                     "JOIN users u ON a.patient_id = u.id " +
                     "WHERE a.doctor_id = ? AND LOWER(a.status) = 'approved' " +
                     "ORDER BY a.appointment_date DESC";

        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, doctorId);
            try (ResultSet rs = stmt.executeQuery()) {
                boolean hasData = false;
                while (rs.next()) {
                    hasData = true;
                    int appointmentId = rs.getInt("id");
                    int patientId = rs.getInt("patient_id");
                    int token = rs.getInt("token_number");
                    boolean tokenNull = rs.wasNull();
%>
    <tr>
        <td><%= appointmentId %></td>
        <td><%= rs.getString("patient_name") %></td>
        <td><%= new java.text.SimpleDateFormat("dd MMM yyyy").format(rs.getDate("appointment_date")) %></td>
        <td><%= rs.getString("time_slot") %></td>
        <td><%= rs.getString("reason") %></td>
        <td><%= tokenNull ? "—" : token %></td>
        <td>
            <form action="addPrescription.jsp" method="get">
                <input type="hidden" name="appointmentId" value="<%= appointmentId %>">
                <input type="hidden" name="patientId" value="<%= patientId %>">
                <input type="submit" value="Prescribe" class="prescribe-button">
            </form>
        </td>
        <td>
            <a href="ViewPrescription.jsp?appointmentId=<%= appointmentId %>&patientId=<%= patientId %>" 
               class="view-button">View</a>
        </td>
    </tr>
<%
                }
                if (!hasData) {
%>
    <tr><td colspan="8">No approved appointments found.</td></tr>
<%
                }
            }
        }
    } catch (Exception e) {
%>
    <tr><td colspan="8" style="color:red;">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
</table>

<a href="doctorDashboard.jsp" class="back">⬅ Back to Dashboard</a>

</body>
</html>
