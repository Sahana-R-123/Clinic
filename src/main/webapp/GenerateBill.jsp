<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String appointmentId = request.getParameter("appointmentId");
    int consultationFee = 500;
    int totalMedicineCost = 0;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Final Bill</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8f9fa;
            padding: 40px;
            color: #343a40;
        }

        h2 {
            color: black;
            text-align: center;
            margin-bottom: 30px;
        }

        table {
            width: 60%;
            margin: auto;
            border-collapse: collapse;
            background-color: #fff;
            box-shadow: 0 4px 10px rgba(0,0,0,0.05);
        }

        th, td {
            border: 1px solid #dee2e6;
            padding: 12px 15px;
            text-align: left;
        }

        th {
            background-color: #007bff;
            color: white;
        }

        tr:hover {
            background-color: #f1f3f5;
        }

        .total {
            font-weight: bold;
            background-color: #d4edda;
        }

        .actions {
            text-align: center;
            margin-top: 30px;
        }

        .btn {
            display: inline-block;
            background-color: #007bff;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            border: none;
            font-size: 15px;
            cursor: pointer;
            text-decoration: none;
        }

        .btn:hover {
            background-color: #0056b3;
        }

        .error {
            color: red;
            text-align: center;
        }
    </style>
</head>
<body>

<h2>Final Bill</h2>

<table>
    <tr><th>Item</th><th>Cost (Rs.)</th></tr>
    <tr><td>Consultation Fee</td><td><%= consultationFee %></td></tr>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
             PreparedStatement stmt = conn.prepareStatement(
                     "SELECT p.medicine_name, p.days, p.timings, m.cost_per_unit " +
                     "FROM prescriptions p " +
                     "JOIN medicines m ON p.medicine_name = m.name " +
                     "WHERE p.appointment_id = ?")) {

            stmt.setInt(1, Integer.parseInt(appointmentId));
            ResultSet rs = stmt.executeQuery();

            while (rs.next()) {
                String med = rs.getString("medicine_name");
                int days = rs.getInt("days");
                int costPerUnit = rs.getInt("cost_per_unit");
                String timings = rs.getString("timings"); // e.g., "Morning,Evening"

                // Count number of timings (comma-separated)
                int numTimings = timings != null && !timings.trim().isEmpty() ? timings.split(",").length : 1;

                // Total price = days × timings per day × cost per unit
                int price = days * numTimings * costPerUnit;

                totalMedicineCost += price;
%>
    <tr>
        <td><%= med %> (for <%= days %> days × <%= numTimings %> times/day)</td>
        <td><%= price %></td>
    </tr>
<%
            }
        }
    } catch (Exception e) {
%>
    <tr><td colspan="2" class="error">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>

    <tr class="total">
        <td>Total</td>
        <td><%= consultationFee + totalMedicineCost %></td>
    </tr>
</table>

<div class="actions">
    <a href="ViewPrescriptionAdmin.jsp?appointmentId=<%= appointmentId %>" class="btn">⬅ Back to Prescription</a>
</div>

</body>
</html>
