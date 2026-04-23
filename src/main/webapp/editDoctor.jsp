<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="java.util.Set" %>
<%@ page import="java.util.Map.Entry" %>

<html>
<head>
    <title>Edit Doctor</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(to right, #ece9e6, #ffffff);
            margin: 0;
            padding: 0;
        }

        .container {
            max-width: 720px;
            margin: 50px auto;
            background: #ffffff;
            padding: 40px 30px;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.08);
        }

        h2 {
            text-align: center;
            color: #2c3e50;
            margin-bottom: 30px;
            font-weight: 600;
        }

        h3 {
            margin-top: 30px;
            color: #34495e;
            border-bottom: 2px solid #3498db;
            padding-bottom: 8px;
        }

        label {
            font-weight: 500;
            margin-top: 15px;
            display: block;
            color: #2c3e50;
        }

        input[type="text"],
        input[type="email"],
        input[type="time"] {
            width: 100%;
            padding: 10px 14px;
            margin-top: 5px;
            border-radius: 6px;
            border: 1px solid #ccc;
            font-size: 14px;
            transition: all 0.3s ease;
        }

        input[type="text"]:focus,
        input[type="email"]:focus,
        input[type="time"]:focus {
            border-color: #3498db;
            box-shadow: 0 0 5px rgba(52, 152, 219, 0.3);
            outline: none;
        }

        .day-group {
            margin-top: 12px;
            background-color: #f9f9f9;
            padding: 10px 15px;
            border-radius: 8px;
            border: 1px dashed #ccc;
        }

        .day-group label {
            font-weight: 600;
            margin-bottom: 6px;
        }

        input[type="submit"] {
            margin-top: 30px;
            width: 100%;
            background-color: #3498db;
            color: white;
            padding: 14px;
            font-size: 16px;
            font-weight: bold;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: background-color 0.3s ease;
        }

        input[type="submit"]:hover {
            background-color: #2980b9;
        }

        .back-link {
            display: block;
            text-align: center;
            margin-top: 25px;
            color: #2980b9;
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s;
        }

        .back-link:hover {
            color: #1a5f87;
        }
    </style>
</head>
<body>
<%
    String doctorIdStr = request.getParameter("doctorId");
    if (doctorIdStr == null || doctorIdStr.isEmpty()) {
%>
    <div class="container">
        <h3 style="color:red;">Missing doctor ID</h3>
        <a href="listDoctors.jsp" class="back-link">⬅ Back</a>
    </div>
<%
        return;
    }

    int doctorId = Integer.parseInt(doctorIdStr);
    int userId = -1;
    String name = "", email = "", specialization = "";
   

    Map<String, String[]> availabilityMap = new LinkedHashMap<>();
    for (String day : new String[]{"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"}) {
        availabilityMap.put(day, new String[]{"", ""});
    }

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

        PreparedStatement ps = conn.prepareStatement(
            "SELECT u.id, u.name, u.email, u.specialization FROM doctors d JOIN users u ON d.email = u.email WHERE d.doctor_id = ?"
        );
        ps.setInt(1, doctorId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            userId = rs.getInt("id");
            name = rs.getString("name");
            email = rs.getString("email");
            specialization = rs.getString("specialization");
           
        }
        rs.close();
        ps.close();

        ps = conn.prepareStatement("SELECT day_of_week, start_time, end_time FROM doctor_availability WHERE doctor_id = ?");
        ps.setInt(1, doctorId);
        rs = ps.executeQuery();
        while (rs.next()) {
            availabilityMap.put(rs.getString("day_of_week"),
                    new String[]{rs.getString("start_time"), rs.getString("end_time")});
        }

        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
%>
    <div class="container">
        <h3 style="color:red;">Error: <%= e.getMessage() %></h3>
    </div>
<%
        return;
    }
%>

<div class="container">
    <h2>Edit Doctor</h2>
    <form method="post" action="editDoctor">
        <input type="hidden" name="doctorId" value="<%= doctorId %>">
        <input type="hidden" name="userId" value="<%= userId %>">

        <label>Name:</label>
        <input type="text" name="name" value="<%= name %>" required>

        <label>Email:</label>
        <input type="email" name="email" value="<%= email %>" required>
        
        

        <label>Specialization:</label>
        <input type="text" name="specialization" value="<%= specialization %>" required>

        <h3>Availability</h3>
        <% for (Map.Entry<String, String[]> entry : availabilityMap.entrySet()) { %>
            <div class="day-group">
                <label><%= entry.getKey() %></label>
                From: <input type="time" name="<%= entry.getKey() %>_from" value="<%= entry.getValue()[0] %>">
                To: <input type="time" name="<%= entry.getKey() %>_to" value="<%= entry.getValue()[1] %>">
            </div>
        <% } %>

        <input type="submit" value="Update Doctor">
    </form>
    <a class="back-link" href="listDoctors.jsp">⬅ Back to list</a>
</div>
</body>
</html>
