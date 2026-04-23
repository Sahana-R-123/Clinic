<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>My Appointments</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
        }
        h2 {
            color: #2c3e50;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        th, td {
            padding: 10px;
            border: 1px solid #ccc;
            text-align: center;
        }
        th {
            background-color: #f2f2f2;
        }
        a.button, input[type="submit"] {
            padding: 5px 10px;
            background-color: #3498db;
            color: white;
            border: none;
            border-radius: 4px;
            text-decoration: none;
        }
        a.button:hover, input[type="submit"]:hover {
            background-color: #2980b9;
        }
        .back-link {
            margin-top: 20px;
            display: inline-block;
        }
    </style>
</head>
<body>
<%
    // Use implicit session variable
    if (session == null || session.getAttribute("userId") == null) {
%>
    <h3 style="color:red;">You must be logged in to view appointments.</h3>
    <a href="login.jsp" class="button">Login</a>
<%
        return;
    }

    int userId = (Integer) session.getAttribute("userId");

    String url = "jdbc:mysql://localhost:3306/clinic";
    String username = "root";
    String password = "Mysql@123";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
    } catch (ClassNotFoundException e) {
%>
    <h3 style="color:red;">Database Driver not found: <%= e.getMessage() %></h3>
<%
        return;
    }

    try (
        Connection conn = DriverManager.getConnection(url, username, password);
        PreparedStatement stmt = conn.prepareStatement(
            "SELECT a.id AS appointment_id, d.full_name, a.appointment_date, a.time_slot, a.status, a.reason, a.token_number " +
            "FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id WHERE a.patient_id = ? ORDER BY a.appointment_date DESC, a.time_slot ASC"
        )
    ) {
        stmt.setInt(1, userId);
        try (ResultSet rs = stmt.executeQuery()) {
%>
    <h2>Your Appointments</h2>
    <table>
        <tr>
            <th>Doctor</th>
            <th>Date</th>
            <th>Time Slot</th>
            <th>Status</th>
            <th>Reason</th>
            <th>Token</th>
            <th>Actions</th>
        </tr>
<%
            boolean hasAppointments = false;
            while (rs.next()) {
                hasAppointments = true;
                int apptId = rs.getInt("appointment_id");
                String status = rs.getString("status");
                Integer token = rs.getInt("token_number");
                if (rs.wasNull()) token = null;
%>
        <tr>
            <td><%= rs.getString("full_name") %></td>
            <td><%= rs.getDate("appointment_date") %></td>
            <td><%= rs.getString("time_slot") %></td>
            <td><%= status %></td>
            <td><%= rs.getString("reason") %></td>
            <td><%= "approved".equals(status) && token != null ? token : "-" %></td>
            <td>
                <form action="editAppointment.jsp" method="get" style="display:inline;">
                    <input type="hidden" name="appointmentId" value="<%= apptId %>">
                    <input type="submit" value="Edit">
                </form>
<%
                if (!"cancelled".equals(status)) {
%>
                <form action="cancelAppointment" method="post" style="display:inline;" onsubmit="return confirm('Cancel this appointment?');">
                    <input type="hidden" name="appointmentId" value="<%= apptId %>">
                    <input type="hidden" name="userRole" value="patient">
                    <input type="submit" value="Cancel">
                </form>
<%
                } else {
%>
                <span style="color:gray;">Cancelled</span>
<%
                }
%>
            </td>
        </tr>
<%
            }
            if (!hasAppointments) {
%>
        <tr>
            <td colspan="7">No appointments found.</td>
        </tr>
<%
            }
        }
    } catch (SQLException e) {
%>
        <tr><td colspan="7" style="color:red;">Database Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
    </table>

    <a href="patientDashboard.jsp" class="back-link button">⬅ Back to Dashboard</a>
</body>
</html>
