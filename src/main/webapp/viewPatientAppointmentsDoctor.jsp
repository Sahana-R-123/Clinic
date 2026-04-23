<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String patientIdStr = request.getParameter("patientId");
    String doctorIdStr = request.getParameter("doctorId");

    if (patientIdStr == null || doctorIdStr == null) {
        out.println("<h3 style='color: red; text-align: center;'>Missing patient or doctor ID.</h3>");
        return;
    }

    int patientId = Integer.parseInt(patientIdStr);
    int doctorId = Integer.parseInt(doctorIdStr);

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
    <title>Approved Appointments - Patient</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f6f8;
            padding: 30px;
        }

        h2 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }

        table {
            width: 90%;
            margin: 0 auto;
            border-collapse: collapse;
            background-color: #fff;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        th, td {
            padding: 12px 15px;
            border: 1px solid #ccc;
            text-align: center;
        }

        th {
            background-color: #007bff;
            color: white;
        }

        tr:nth-child(even) {
            background-color: #f9f9f9;
        }

        .no-data {
            text-align: center;
            color: red;
            font-size: 18px;
            margin-top: 20px;
        }

        .back-btn {
            display: block;
            width: fit-content;
            margin: 30px auto;
            padding: 10px 20px;
            background-color: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }

        .back-btn:hover {
            background-color: #1e7e34;
        }
    </style>
</head>
<body>
    <h2>Approved Appointments of Patient</h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql = "SELECT appointment_date, time_slot, status, reason, token_number " +
                     "FROM appointments " +
                     "WHERE status = 'approved' AND patient_id = ? AND doctor_id = ? " +
                     "ORDER BY appointment_date DESC";

        stmt = conn.prepareStatement(sql);
        stmt.setInt(1, patientId);
        stmt.setInt(2, doctorId);
        rs = stmt.executeQuery();

        boolean hasData = false;
%>

    <table>
        <tr>
            <th>Date</th>
            <th>Time Slot</th>
            <th>Status</th>
            <th>Reason</th>
            <th>Token Number</th>
        </tr>

<%
        while (rs.next()) {
            hasData = true;
%>
        <tr>
            <td><%= rs.getDate("appointment_date") %></td>
            <td><%= rs.getString("time_slot") %></td>
            <td><%= rs.getString("status") %></td>
            <td><%= rs.getString("reason") != null ? rs.getString("reason") : "N/A" %></td>
            <td><%= rs.getInt("token_number") %></td>
        </tr>
<%
        }
%>
    </table>

<%
        if (!hasData) {
%>
    <div class="no-data">No approved appointments found for this patient under this doctor.</div>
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

    <a class="back-btn" href="patientActionsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorId %>">← Back to Patient Actions</a>
</body>
</html>
