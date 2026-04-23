<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String appointmentId = request.getParameter("appointmentId");
    String url = "jdbc:mysql://localhost:3306/clinic";
    String user = "root";
    String pass = "Mysql@123";
%>

<!DOCTYPE html>
<html>
<head>
    <title>Prescription Details</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8f9fa;
            margin: 40px;
            color: #343a40;
        }

        h2 {
            color: black;
            margin-bottom: 30px;
            text-align: center;
        }

        table {
            width: 90%;
            margin: auto;
            border-collapse: collapse;
            background-color: #fff;
            box-shadow: 0 4px 8px rgba(0,0,0,0.05);
        }

        th, td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #dee2e6;
        }

        th {
            background-color: #007bff;
            color: white;
            font-weight: bold;
        }

        tr:hover {
            background-color: #f1f3f5;
        }

        .actions {
            text-align: center;
            margin-top: 30px;
        }

        .btn {
            display: inline-block;
            background-color: #28a745;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            border: none;
            cursor: pointer;
            font-size: 15px;
            margin-right: 10px;
            text-decoration: none;
        }

        .btn:hover {
            background-color: #218838;
        }

        .btn-secondary {
            background-color: #007bff;
        }

        .btn-secondary:hover {
            background-color: #0056b3;
        }

        .error {
            color: red;
            text-align: center;
            margin-top: 20px;
        }
    </style>
</head>
<body>

<h2>Prescription Details</h2>

<table>
    <tr>
        <th>Medicine</th>
        <th>Dosage</th>
        <th>Days</th>
        <th>Timings</th>
    </tr>
<%
    boolean hasData = false;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             PreparedStatement stmt = conn.prepareStatement("SELECT * FROM prescriptions WHERE appointment_id = ?")) {
            stmt.setInt(1, Integer.parseInt(appointmentId));
            ResultSet rs = stmt.executeQuery();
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
        }
    } catch (Exception e) {
%>
    <tr><td colspan="4" class="error">Error: <%= e.getMessage() %></td></tr>
<%
    }

    if (!hasData) {
%>
    <tr><td colspan="4" style="text-align:center;">No prescription found for this appointment.</td></tr>
<%
    }
%>
</table>

<div class="actions">
    <form action="GenerateBill.jsp" method="get" style="display:inline;">
        <input type="hidden" name="appointmentId" value="<%= appointmentId %>">
        <button type="submit" class="btn">Generate Bill</button>
    </form>

    <a href="AdminAppointments.jsp" class="btn btn-secondary">⬅ Back to Dashboard</a>
</div>

</body>
</html>
