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

    Connection conn = null;
    PreparedStatement stmt = null;
    ResultSet rs = null;
    boolean hasPrescriptions = false;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Patient Prescriptions</title>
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
        .appointment-block {
            width: 90%;
            margin: 30px auto;
            padding: 20px;
            background-color: white;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        h3 {
            color: #007bff;
            margin-bottom: 10px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }
        th, td {
            border: 1px solid #ccc;
            padding: 12px 15px;
            text-align: left;
        }
        th {
            background: #17a2b8;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f2f2f2;
        }
        .bill {
            margin-top: 10px;
            font-weight: bold;
            color: #28a745;
        }
        .no-data {
            text-align: center;
            margin-top: 40px;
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
    <h2>Prescriptions</h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        stmt = conn.prepareStatement("SELECT DISTINCT appointment_id FROM prescriptions WHERE patient_id = ? ORDER BY appointment_id DESC");
        stmt.setInt(1, Integer.parseInt(patientId));
        rs = stmt.executeQuery();

        while (rs.next()) {
            hasPrescriptions = true;
            int appointmentId = rs.getInt("appointment_id");

            // Get doctor's name
            String doctorName = "Unknown";
            PreparedStatement dStmt = conn.prepareStatement(
                "SELECT d.full_name FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id WHERE a.id = ?"
            );
            dStmt.setInt(1, appointmentId);
            ResultSet dRs = dStmt.executeQuery();
            if (dRs.next()) {
                doctorName = dRs.getString("full_name");
            }
            dRs.close();
            dStmt.close();

            // Get prescriptions and calculate cost
            PreparedStatement pStmt = conn.prepareStatement(
                "SELECT p.medicine_name, p.dosage, p.days, p.timings, p.created_at, m.cost_per_unit " +
                "FROM prescriptions p JOIN medicines m ON p.medicine_name = m.name WHERE p.appointment_id = ?"
            );
            pStmt.setInt(1, appointmentId);
            ResultSet pRs = pStmt.executeQuery();

            int consultationFee = 500;
            int medicineBill = 0;
%>
    <div class="appointment-block">
        <h3>Doctor: <%= doctorName %></h3>
        <table>
            <tr>
                <th>Medicine Name</th>
                <th>Dosage</th>
                <th>Days</th>
                <th>Timings</th>
                <th>Cost (Rs.)</th>
                <th>Created At</th>
            </tr>
<%
            while (pRs.next()) {
                String medName = pRs.getString("medicine_name");
                String dosage = pRs.getString("dosage");
                int days = pRs.getInt("days");
                String timings = pRs.getString("timings");
                int costPerUnit = pRs.getInt("cost_per_unit");
                Timestamp createdAt = pRs.getTimestamp("created_at");

                // Count timings (comma-separated)
                int numTimings = timings != null && !timings.trim().isEmpty() ? timings.split(",").length : 1;

                // Calculate cost
                int price = days * numTimings * costPerUnit;
                medicineBill += price;
%>
            <tr>
                <td><%= medName %></td>
                <td><%= dosage %></td>
                <td><%= days %></td>
                <td><%= timings %></td>
                <td><%= price %></td>
                <td><%= createdAt %></td>
            </tr>
<%
            }
            pRs.close();
            pStmt.close();

            int totalBill = consultationFee + medicineBill;
%>
        </table>
        <p class="bill"><strong>Total Bill: ₹<%= totalBill %></strong></p>
    </div>
<%
        }

        if (!hasPrescriptions) {
%>
    <p class="no-data">No prescriptions found for this patient.</p>
<%
        }

    } catch (Exception e) {
        out.println("<p style='color:red;text-align:center;'>Error: " + e.getMessage() + "</p>");
        e.printStackTrace(new java.io.PrintWriter(out));
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignored) {}
        try { if (stmt != null) stmt.close(); } catch (Exception ignored) {}
        try { if (conn != null) conn.close(); } catch (Exception ignored) {}
    }
%>

<a href="patientActions.jsp?patientId=<%= patientId %>" class="back-btn">← Back to Patient Actions</a>
</body>
</html>
