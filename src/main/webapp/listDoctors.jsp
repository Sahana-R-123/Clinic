<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Doctor List</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 30px;
            background-color: #f9f9f9;
        }
        h2 {
            color: #2c3e50;
            margin-bottom: 20px;
            border-bottom: 2px solid #2980b9;
            padding-bottom: 5px;
        }
        table {
            border-collapse: collapse;
            width: 100%;
            background-color: #fff;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
        }
        th, td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #ddd;
            vertical-align: top;
        }
        th {
            background-color: #2980b9;
            color: white;
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }
        tr:hover {
            background-color: #f1f8ff;
        }
        input[type="submit"] {
            background-color: #2980b9;
            color: white;
            border: none;
            padding: 7px 14px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: bold;
            transition: background-color 0.3s ease;
        }
        input[type="submit"]:hover {
            background-color: #1c5980;
        }
        td form {
            display: inline-block;
            margin-right: 8px;
        }
        a.back-link {
            display: inline-block;
            margin-top: 20px;
            text-decoration: none;
            color: #2980b9;
            font-weight: bold;
            transition: color 0.3s ease;
        }
        a.back-link:hover {
            color: #1c5980;
        }
        .message {
            margin-bottom: 15px;
            padding: 10px;
            border-radius: 4px;
            font-weight: bold;
        }
        .error {
            background-color: #f8d7da;
            color: #842029;
            border: 1px solid #f5c2c7;
        }
        .success {
            background-color: #d1e7dd;
            color: #0f5132;
            border: 1px solid #badbcc;
        }
    </style>
</head>
<body>

    <h2>List of Doctors</h2>

    <%
        String message = (String) request.getAttribute("message");
        String messageType = (String) request.getAttribute("messageType");
        if (message != null) {
    %>
        <div class="message <%= messageType %>"><%= message %></div>
    <%
        }
    %>

    <table>
        <thead>
            <tr>
                <th>ID</th><th>Name</th><th>Email</th><th>Specialization</th><th>Availability</th><th>Actions</th>
            </tr>
        </thead>
        <tbody>
        <%
            Connection conn = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

                String doctorSql = "SELECT d.doctor_id, d.full_name, d.email, d.specialization, u.id AS user_id " +
                                   "FROM doctors d JOIN users u ON d.email = u.email ORDER BY d.full_name ASC";

                Statement doctorStmt = conn.createStatement();
                ResultSet rs = doctorStmt.executeQuery(doctorSql);

                while (rs.next()) {
                    int doctorId = rs.getInt("doctor_id");
                    String fullName = rs.getString("full_name");
                    String email = rs.getString("email");
                    String specialization = rs.getString("specialization");
                    int userId = rs.getInt("user_id");

                    // Fetch availability for this doctor
                    StringBuilder availability = new StringBuilder();
                    String availSql = "SELECT day_of_week, start_time, end_time FROM doctor_availability WHERE doctor_id = ? ORDER BY FIELD(day_of_week, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')";
                    PreparedStatement availStmt = conn.prepareStatement(availSql);
                    availStmt.setInt(1, doctorId);
                    ResultSet availRs = availStmt.executeQuery();

                    while (availRs.next()) {
                        String day = availRs.getString("day_of_week");
                        Time startTime = availRs.getTime("start_time");
                        Time endTime = availRs.getTime("end_time");

                        availability.append("<strong>").append(day).append(":</strong> ")
                                   .append(startTime.toString().substring(0,5)).append(" - ")
                                   .append(endTime.toString().substring(0,5)).append("<br>");
                    }
                    availRs.close();
                    availStmt.close();
        %>
            <tr>
                <td><%= doctorId %></td>
                <td><%= fullName %></td>
                <td><%= email %></td>
                <td><%= specialization %></td>
                <td><%= availability.toString() %></td>
                <td>
                    <form action="editDoctor.jsp" method="get">
                        <input type="hidden" name="doctorId" value="<%= doctorId %>">
                        <input type="submit" value="Edit">
                    </form>
                    <form action="deleteDoctor" method="post" onsubmit="return confirm('Are you sure you want to delete Dr. <%= fullName %>?');">
                        <input type="hidden" name="userId" value="<%= userId %>">
                        <input type="hidden" name="email" value="<%= email %>">
                        <input type="submit" value="Delete" style="background-color:#e74c3c;" onmouseover="this.style.backgroundColor='#c0392b'" onmouseout="this.style.backgroundColor='#e74c3c'">
                    </form>
                </td>
            </tr>
        <%
                }

                rs.close();
                doctorStmt.close();
            } catch (Exception e) {
                out.println("<tr><td colspan='6' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
            } finally {
                if (conn != null) conn.close();
            }
        %>
        </tbody>
    </table>

    <br>
    <a href="adminDashboard.jsp" class="back-link">⬅ Back to Admin Dashboard</a>

</body>
</html>
