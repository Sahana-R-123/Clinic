<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String patientIdStr = request.getParameter("patientId");
    String doctorIdStr = request.getParameter("doctorId");

    if (patientIdStr == null) {
        out.println("<h3 style='color: red; text-align: center;'>Patient ID is missing.</h3>");
        return;
    }

    // Store doctorId in session if it comes from URL
    if (doctorIdStr != null) {
        session.setAttribute("doctorId", doctorIdStr);
    } else {
        // If not in URL, try retrieving from session
    	doctorIdStr = String.valueOf(session.getAttribute("doctorId"));

    }

    int patientId = Integer.parseInt(patientIdStr);

    String url = "jdbc:mysql://localhost:3306/clinic";
    String dbUser = "root";
    String dbPass = "Mysql@123";

    Connection conn = null;
    PreparedStatement patientStmt = null;
    PreparedStatement historyStmt = null;
    ResultSet patientRs = null;
    ResultSet historyRs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Patient Details & Medical History</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f5f9ff;
            margin: 0;
            padding: 0;
        }

        .container {
            max-width: 900px;
            margin: 50px auto;
            background-color: white;
            padding: 30px 40px;
            border-radius: 10px;
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.08);
            display: flex;
            flex-direction: column;
            min-height: 90vh;
        }

        h2, h3 {
            text-align: center;
            color: #2c3e50;
            margin-bottom: 30px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 30px;
        }

        .profile-table td:first-child {
            font-weight: bold;
            color: #555;
            width: 25%;
        }

        .profile-table td {
            padding: 14px;
            border-bottom: 1px solid #ddd;
            font-size: 16px;
        }

        .history-table th, .history-table td {
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #ddd;
            font-size: 16px;
        }

        .history-table th {
            background-color: #007bff;
            color: white;
        }

        .history-table tr:nth-child(even) td {
            background-color: #f9f9f9;
        }

        .no-history {
            text-align: center;
            font-weight: bold;
            color: #dc3545;
            padding: 10px;
            margin-bottom: 30px;
        }

        .back-button {
            text-align: center;
            margin-top: auto;
        }

        .back-button a {
            padding: 12px 28px;
            background-color: #007bff;
            color: white;
            font-weight: bold;
            text-decoration: none;
            border-radius: 6px;
            transition: background-color 0.3s ease;
        }

        .back-button a:hover {
            background-color: #0056b3;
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

            String patientSql = "SELECT * FROM patients WHERE id = ?";
            patientStmt = conn.prepareStatement(patientSql);
            patientStmt.setInt(1, patientId);
            patientRs = patientStmt.executeQuery();

            if (patientRs.next()) {
    %>
    <table class="profile-table">
        <tr><td>Name:</td><td><%= patientRs.getString("name") %></td></tr>
        <tr><td>Age:</td><td><%= patientRs.getInt("age") %></td></tr>
        <tr><td>Height:</td><td><%= patientRs.getBigDecimal("height") %> cm</td></tr>
        <tr><td>Weight:</td><td><%= patientRs.getBigDecimal("weight") %> kg</td></tr>
        <tr><td>Email:</td><td><%= patientRs.getString("email") %></td></tr>
        <tr><td>Phone:</td><td><%= patientRs.getString("phone") %></td></tr>
    </table>
    <%
            } else {
    %>
    <p style="color: red; text-align: center;">Patient details not found .</p>
    <%
            }
        } catch (Exception e) {
            out.println("<p style='color:red; text-align:center;'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace(new java.io.PrintWriter(out));
        }
    %>

    <h3>Medical History</h3>
    <%
        try {
            String historySql = "SELECT medical_condition, description FROM medical_history WHERE patient_id = ?";
            historyStmt = conn.prepareStatement(historySql);
            historyStmt.setInt(1, patientId);
            historyRs = historyStmt.executeQuery();

            boolean hasHistory = false;
            if (historyRs.isBeforeFirst()) {
    %>
    <table class="history-table">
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
    %>
    </table>
    <%
            }

            if (!hasHistory) {
    %>
        <div class="no-history">No medical history found for this patient.</div>
    <%
            }
        } catch (Exception e) {
            out.println("<p style='color:red; text-align:center;'>Error loading history: " + e.getMessage() + "</p>");
        } finally {
            if (historyRs != null) historyRs.close();
            if (patientRs != null) patientRs.close();
            if (patientStmt != null) patientStmt.close();
            if (historyStmt != null) historyStmt.close();
            if (conn != null) conn.close();
        }
    %>

    <div class="back-button">
        <a href="patientActionsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorIdStr != null ? doctorIdStr : "" %>">
            ← Back to Patient Actions
        </a>
    </div>
</div>

</body>
</html>
