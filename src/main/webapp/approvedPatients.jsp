<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String doctorIdStr = request.getParameter("doctorId");

    if (doctorIdStr == null || doctorIdStr.trim().isEmpty()) {
        out.println("<h3 style='color: red; text-align: center;'>Doctor ID is missing. Please login again.</h3>");
        return;
    }

    int doctorId = 0;
    try {
        doctorId = Integer.parseInt(doctorIdStr);
    } catch (NumberFormatException e) {
        out.println("<h3 style='color: red; text-align: center;'>Invalid Doctor ID.</h3>");
        return;
    }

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
    <title>Approved Patients</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f0f2f5;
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
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        th, td {
            border: 1px solid #ccc;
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
            font-size: 18px;
            margin-top: 20px;
        }
        .back-link {
            display: block;
            width: fit-content;
            margin: 30px auto;
            text-align: center;
            padding: 10px 20px;
            background: #28a745;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }
        .back-link:hover {
            background-color: #218838;
        }
        .view-link {
            color: #007bff;
            text-decoration: none;
            font-weight: bold;
            font-size: 16px;
        }
        .view-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>

<h2>Approved Patients</h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql = "SELECT DISTINCT u.id AS patientId, u.name, u.email " +
                     "FROM appointments a " +
                     "JOIN users u ON a.patient_id = u.id " +
                     "WHERE a.status = 'approved' AND a.doctor_id = ? AND u.role = 'patient'";

        stmt = conn.prepareStatement(sql);
        stmt.setInt(1, doctorId);
        rs = stmt.executeQuery();

        boolean hasPatients = false;
%>
    <table>
        <tr>
            <th>Name</th>
            <th>Email</th>
            <th>Options</th>
        </tr>
<%
        while (rs.next()) {
            hasPatients = true;
            int patientId = rs.getInt("patientId");
            String patientName = rs.getString("name");
            String email = rs.getString("email");
%>
        <tr>
            <td><%= patientName %></td>
            <td><%= email %></td>
            <td>
                <a class="view-link" href="patientActionsDoctor.jsp?patientId=<%= patientId %>&doctorId=<%= doctorId %>">🔍 View</a>
            </td>
        </tr>
<%
        }
%>
    </table>
<%
        if (!hasPatients) {
%>
    <div class="no-data">No approved patients found for this doctor.</div>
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

<a class="back-link" href="doctorDashboard.jsp">← Back to Dashboard</a>

</body>
</html>
