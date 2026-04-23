<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String patientId = request.getParameter("patientId");
    if (patientId == null) {
        response.sendRedirect("listPatients.jsp");
        return;
    }

    String url = "jdbc:mysql://localhost:3306/clinic";
    String dbUser = "root";
    String dbPass = "Mysql@123";
%>

<!DOCTYPE html>
<html>
<head>
    <title>Patient Appointments</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f7f9fc;
            margin: 0;
            padding: 20px;
        }
        h2 {
            text-align: center;
            color: #333;
        }
        table {
            width: 90%;
            margin: 20px auto;
            border-collapse: collapse;
            background-color: white;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        th, td {
            border: 1px solid #ccc;
            padding: 12px 15px;
            text-align: left;
        }
        th {
            background: #007bff;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f2f2f2;
        }
        .no-data {
            text-align: center;
            margin: 40px auto;
            color: #dc3545;
            font-size: 18px;
        }
        .back-btn {
            display: block;
            width: 200px;
            margin: 30px auto 0;
            text-align: center;
            padding: 10px;
            background: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }
        .back-btn:hover {
            background: #218838;
        }
    </style>
</head>
<body>
    <h2>Appointments</h2>
    <%
        boolean hasAppointments = false;
        try (
            Connection conn = DriverManager.getConnection(url, dbUser, dbPass);
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT a.appointment_date, a.time_slot, a.status, a.token_number, d.full_name " +
                "FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id " +
                "WHERE a.patient_id = ? ORDER BY a.appointment_date DESC"
            )
        ) {
            Class.forName("com.mysql.cj.jdbc.Driver");
            stmt.setInt(1, Integer.parseInt(patientId));
            ResultSet rs = stmt.executeQuery();

            if (rs.isBeforeFirst()) {
    %>
    <table>
        <tr>
            <th>Date</th>
            <th>Time Slot</th>
            <th>Status</th>
            <th>Doctor</th>
            <th>Token No</th>
        </tr>
        <%
                while (rs.next()) {
                    hasAppointments = true;
        %>
        <tr>
            <td><%= rs.getDate("appointment_date") %></td>
            <td><%= rs.getString("time_slot") %></td>
            <td><%= rs.getString("status") %></td>
            <td><%= rs.getString("full_name") %></td>
            <td><%= rs.getInt("token_number") %></td>
        </tr>
        <%
                }
        %>
    </table>
    <%
            }

            if (!hasAppointments) {
    %>
        <p class="no-data">No appointments found for this patient.</p>
    <%
            }
        } catch (Exception e) {
            out.println("<p style='color:red;text-align:center;'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace(new java.io.PrintWriter(out));
        }
    %>

    <a href="patientActions.jsp?patientId=<%= patientId %>" class="back-btn">← Back to Patient Actions</a>
</body>
</html>
