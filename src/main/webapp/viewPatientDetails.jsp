<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String patientId = request.getParameter("id");
    if (patientId == null) {
        response.sendRedirect("listPatients.jsp");
        return;
    }

    String url = "jdbc:mysql://localhost:3306/clinic";
    String dbUser = "root";
    String dbPass = "Mysql@123";

    Connection conn = null;
    PreparedStatement stmt = null;
    PreparedStatement historyStmt = null;
    ResultSet rs = null;
    ResultSet historyRs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Patient Profile</title>
    <style>
        body {
            background-color: #f0f4f8;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
        }

        .container {
            max-width: 900px;
            margin: 40px auto;
            background: white;
            padding: 30px 40px;
            border-radius: 12px;
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.1);
        }

        h2, h3 {
            text-align: center;
            color: #2c3e50;
            margin-bottom: 25px;
        }

        .info-section {
            margin-bottom: 30px;
        }

        .info-row {
            display: flex;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid #e0e0e0;
        }

        .label {
            font-weight: 600;
            color: #555;
            flex: 1;
        }

        .value {
            flex: 2;
            text-align: left;
            color: #333;
        }

        .history {
            margin-top: 30px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
            background: #fff;
        }

        th, td {
            padding: 14px;
            border: 1px solid #ccc;
            text-align: left;
        }

        th {
            background-color: #007bff;
            color: white;
        }

        tr:nth-child(even) {
            background-color: #f8f9fa;
        }

        .no-history {
            text-align: center;
            padding: 15px;
            font-weight: bold;
            color: #ff4444;
        }

        .back-button {
            margin-top: 40px;
            text-align: center;
        }

        .back-button a {
            padding: 12px 24px;
            background-color: #007bff;
            color: white;
            text-decoration: none;
            font-weight: 600;
            border-radius: 6px;
            transition: background-color 0.3s ease;
        }

        .back-button a:hover {
            background-color: #0056b3;
        }

        @media (max-width: 600px) {
            .info-row {
                flex-direction: column;
                text-align: left;
            }
            .value {
                text-align: left;
                margin-top: 5px;
            }
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Patient Profile</h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        stmt = conn.prepareStatement("SELECT * FROM patients WHERE id = ?");
        stmt.setInt(1, Integer.parseInt(patientId));
        rs = stmt.executeQuery();

        if (rs.next()) {
%>
    <div class="info-section">
        <div class="info-row"><div class="label">Name:</div><div class="value"><%= rs.getString("name") %></div></div>
        <div class="info-row"><div class="label">Age:</div><div class="value"><%= rs.getInt("age") %></div></div>
        <div class="info-row"><div class="label">Height:</div><div class="value"><%= rs.getBigDecimal("height") %> cm</div></div>
        <div class="info-row"><div class="label">Weight:</div><div class="value"><%= rs.getBigDecimal("weight") %> kg</div></div>
        <div class="info-row"><div class="label">Email:</div><div class="value"><%= rs.getString("email") %></div></div>
        <div class="info-row"><div class="label">Phone:</div><div class="value"><%= rs.getString("phone") %></div></div>
    </div>

    <div class="history">
        <h3>Medical History</h3>
<%
            historyStmt = conn.prepareStatement("SELECT medical_condition, description FROM medical_history WHERE patient_id = ?");
            historyStmt.setInt(1, Integer.parseInt(patientId));
            historyRs = historyStmt.executeQuery();

            boolean hasHistory = false;
%>
        <table>
            <tr>
                <th>Medical Condition</th>
                <th>Description</th>
            </tr>
<%
            while (historyRs.next()) {
                hasHistory = true;
%>
            <tr>
                <td><%= historyRs.getString("medical_condition") %></td>
                <td><%= historyRs.getString("description") %></td>
            </tr>
<%
            }

            if (!hasHistory) {
%>
            <tr>
                <td colspan="2" class="no-history">No medical history available for this patient.</td>
            </tr>
<%
            }
%>
        </table>
    </div>
<%
        } else {
%>
        <p style="color:red; text-align:center; font-weight:bold;">Patient details not found.</p>
<%
        }
    } catch (Exception e) {
        out.println("<p style='color:red; text-align:center;'>Error: " + e.getMessage() + "</p>");
        e.printStackTrace(new java.io.PrintWriter(out));
    } finally {
        if (historyRs != null) historyRs.close();
        if (historyStmt != null) historyStmt.close();
        if (rs != null) rs.close();
        if (stmt != null) stmt.close();
        if (conn != null) conn.close();
    }
%>

    <div class="back-button">
        <a href="patientActions.jsp?patientId=<%= patientId %>">← Back to Dashboard</a>
    </div>
</div>

</body>
</html>
