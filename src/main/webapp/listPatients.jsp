<%@ page import="java.sql.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>All Patients</title>
    <link href="https://fonts.googleapis.com/css2?family=Roboto&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f0f2f5;
            margin: 0;
            padding: 20px;
        }
        h2 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }
        table {
            width: 90%;
            margin: auto;
            border-collapse: collapse;
            background-color: white;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        }
        th, td {
            padding: 15px;
            border: 1px solid #ddd;
            text-align: left;
        }
        th {
            background-color: #007bff;
            color: white;
        }
        tr:hover {
            background-color: #f1f1f1;
        }
        a.view-link {
            color: #007bff;
            text-decoration: none;
            font-weight: bold;
        }
        a.view-link:hover {
            text-decoration: underline;
        }
        .back-button {
            margin-top: 30px;
            text-align: center;
        }
        .back-button a {
            display: inline-block;
            padding: 12px 25px;
            background-color: #28a745;
            color: white;
            text-decoration: none;
            font-size: 16px;
            border-radius: 6px;
            transition: background-color 0.3s ease;
        }
        .back-button a:hover {
            background-color: #218838;
        }
    </style>
</head>
<body>

<h2>All Patients</h2>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

        PreparedStatement ps = conn.prepareStatement("SELECT * FROM users WHERE role='patient'");
        ResultSet rs = ps.executeQuery();
%>

<table>
    <tr>
        
        <th>Name</th>
        <th>Email</th>
        <th>Options</th>
    </tr>
<%
    while (rs.next()) {
        int id = rs.getInt("id");
%>
    <tr>
        
        <td><%= rs.getString("name") %></td>
        <td><%= rs.getString("email") %></td>
        <td>
            <a class="view-link" href="patientActions.jsp?patientId=<%= id %>">🔍 View</a>
        </td>
    </tr>
<%
    }
        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
        out.println("<p style='color:red; text-align:center;'>Error: " + e.getMessage() + "</p>");
    }
%>
</table>

<div class="back-button">
    <a href="adminDashboard.jsp">← Back to Dashboard</a>
</div>

</body>
</html>
