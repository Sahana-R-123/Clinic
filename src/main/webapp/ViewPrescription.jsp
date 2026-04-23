<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String appointmentId = request.getParameter("appointmentId");
    String patientId = request.getParameter("patientId");
%>
<!DOCTYPE html>
<html>
<head>
    <title>View Prescription</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f1f5f9;
            padding: 30px;
        }

        h2 {
            text-align: center;
            color: #1d4ed8;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 25px;
        }

        th, td {
            padding: 12px;
            border-bottom: 1px solid #ccc;
            text-align: left;
        }

        th {
            background-color: #2563eb;
            color: white;
        }

        td {
            background-color: #ffffff;
        }

        a.back {
            display: inline-block;
            margin-top: 20px;
            text-decoration: none;
            background-color: #10b981;
            color: white;
            padding: 10px 16px;
            border-radius: 6px;
        }
    </style>
</head>
<body>

<h2>Prescription Details</h2>

<%
    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

        String sql = "SELECT * FROM prescriptions WHERE appointment_id = ? AND patient_id = ?";
        stmt = conn.prepareStatement(sql);
        stmt.setInt(1, Integer.parseInt(appointmentId));
        stmt.setInt(2, Integer.parseInt(patientId));
        rs = stmt.executeQuery();

        boolean hasData = false;
%>

<table>
    <tr>
        <th>Medicine</th>
        <th>Dosage</th>
        <th>Days</th>
        <th>Timings</th>
    </tr>

<%
        while (rs.next()) {
            hasData = true;
%>
    <tr>
        <td><%= rs.getString("medicine_name") %></td>
        <td><%= rs.getString("dosage") %></td>
        <td><%= rs.getInt("days") %></td>
        <td><%= rs.getString("timings") %></td>
    </tr>
<%
        }
        if (!hasData) {
%>
    <tr>
        <td colspan="4">No prescription available for this appointment.</td>
    </tr>
<%
        }
    } catch (Exception e) {
%>
    <p style="color:red;">Error: <%= e.getMessage() %></p>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (stmt != null) stmt.close(); } catch (Exception e) {}
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>
</table>

<a href="DoctorAppointments.jsp" class="back">← Back to Appointments</a>

</body>
</html>
