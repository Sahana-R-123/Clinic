<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String doctorIdStr = request.getParameter("doctorId");
    String patientIdStr = request.getParameter("patientId");

    if (doctorIdStr == null || patientIdStr == null) {
        out.println("<h3 style='color: red; text-align: center;'>Doctor ID or Patient ID missing.</h3>");
        return;
    }

    int doctorId = Integer.parseInt(doctorIdStr);
    int patientId = Integer.parseInt(patientIdStr);

    String url = "jdbc:mysql://localhost:3306/clinic";
    String dbUser = "root";
    String dbPass = "Mysql@123";

    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Patient Prescriptions</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f7f9fc;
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
            background-color: #fff;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        th, td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: center;
        }
        th {
            background-color: #007bff;
            color: white;
        }
        .no-data {
            text-align: center;
            color: red;
            font-size: 16px;
            margin-top: 20px;
        }
        .back-link {
            display: block;
            width: fit-content;
            margin: 30px auto;
            padding: 10px 20px;
            background-color: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 5px;
        }
        .back-link:hover {
            background-color: #218838;
        }
    </style>
</head>
<body>

<h2>Prescription Records </h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql = "SELECT p.medicine_name, p.dosage, p.days, p.timings, p.created_at " +
                     "FROM prescriptions p " +
                     "JOIN appointments a ON p.appointment_id = a.id " +
                     "WHERE p.patient_id = ? AND a.doctor_id = ?";

        stmt = conn.prepareStatement(sql);
        stmt.setInt(1, patientId);
        stmt.setInt(2, doctorId);
        rs = stmt.executeQuery();

        boolean hasData = false;
%>

<table>
    <tr>
        <th>Medicine Name</th>
        <th>Dosage</th>
        <th>Days</th>
        <th>Timings</th>
        <th>Created At</th>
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
        <td><%= rs.getTimestamp("created_at") %></td>
    </tr>
<%
        }

        if (!hasData) {
%>
    <tr>
        <td colspan="5" class="no-data">No prescriptions given by this doctor to the selected patient.</td>
    </tr>
<%
        }
    } catch (Exception e) {
        out.println("<div class='no-data'>Error: " + e.getMessage() + "</div>");
        e.printStackTrace(new java.io.PrintWriter(out));
    } finally {
        if (rs != null) rs.close();
        if (stmt != null) stmt.close();
        if (conn != null) conn.close();
    }
%>
</table>

<a class="back-link" href="patientActionsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorId %>">← Back to Patient Actions</a>

</body>
</html>
