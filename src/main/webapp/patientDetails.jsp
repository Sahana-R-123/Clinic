<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>My Details</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: #f4f4f4;
            padding: 30px;
        }
        .container {
            width: 60%;
            margin: auto;
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 0 15px rgba(0,0,0,0.1);
            position: relative;
        }
        h2 {
            color: #2c3e50;
            text-align: center;
            margin-bottom: 10px;
        }
        .edit-button {
            position: absolute;
            top: 20px;
            right: 20px;
            background-color: #2980b9;
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 5px;
            text-decoration: none;
            font-size: 14px;
            cursor: pointer;
        }
        .edit-button:hover {
            background-color: #1f6391;
        }
        table {
            width: 100%;
            font-size: 16px;
            margin-bottom: 30px;
        }
        td {
            padding: 10px;
        }
        td.label {
            font-weight: bold;
            color: #34495e;
        }
        .history-table th, .history-table td {
            border: 1px solid #ccc;
            padding: 8px;
            text-align: left;
        }
        .history-table {
            border-collapse: collapse;
            width: 100%;
        }
        .section-title {
            font-size: 18px;
            margin-top: 20px;
            color: #2c3e50;
            border-bottom: 1px solid #ccc;
            padding-bottom: 5px;
        }
        .back-button {
            display: block;
            width: 200px;
            margin: 30px auto 0;
            padding: 10px;
            background-color: #27ae60;
            color: white;
            text-align: center;
            text-decoration: none;
            border-radius: 5px;
            font-size: 16px;
        }
        .back-button:hover {
            background-color: #1e8449;
        }
    </style>
</head>
<body>
<div class="container">

    <!-- Edit Details Button: now sends a POST request to the servlet -->
    <form action="EditPatientLoaderServlet" method="post" style="position:absolute; top:20px; right:20px;">
        <input type="submit" value="✏️ Edit Details" class="edit-button"/>
    </form>

    <h2>Patient Profile</h2>
    <table>
        <tr><td class="label">Name:</td><td>${name}</td></tr>
        <tr><td class="label">Age:</td><td>${age}</td></tr>
        <tr><td class="label">Height (cm):</td><td>${height}</td></tr>
        <tr><td class="label">Weight (kg):</td><td>${weight}</td></tr>
        <tr><td class="label">Email:</td><td>${email}</td></tr>
        <tr><td class="label">Phone:</td><td>${phone}</td></tr>
    </table>

    <div class="section-title">Medical History</div>
    <table class="history-table">
        <tr>
            <th>Condition</th>
            <th>Description</th>
        </tr>
        <%
            List<Map<String, String>> historyList = (List<Map<String, String>>) request.getAttribute("historyList");
            if (historyList != null && !historyList.isEmpty()) {
                for (Map<String, String> history : historyList) {
        %>
        <tr>
            <td><%= history.get("condition") %></td>
            <td><%= history.get("description") %></td>
        </tr>
        <%
                }
            } else {
        %>
        <tr><td colspan="2">No medical history found.</td></tr>
        <% } %>
    </table>

    <!-- Back to Dashboard Button -->
    <a href="patientDashboard.jsp" class="back-button">⬅️ Back to Dashboard</a>
</div>
</body>
</html>
