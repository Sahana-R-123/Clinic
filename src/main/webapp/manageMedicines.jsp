<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Medicines</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f8;
            margin: 0;
            padding: 20px;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        h2 {
            color: #2c3e50;
            text-align: center;
        }

        .form-container, .table-container {
            background: white;
            padding: 20px;
            margin-bottom: 30px;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0,0,0,0.1);
            max-width: 600px;
            width: 100%;
        }

        input[type="text"], input[type="number"], select {
            width: 100%;
            padding: 10px;
            margin-top: 5px;
            margin-bottom: 15px;
            border: 1px solid #ccc;
            border-radius: 6px;
            box-sizing: border-box;
        }

        input[type="submit"], .back-button {
            background-color: #2980b9;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 6px;
            cursor: pointer;
            transition: background-color 0.3s ease;
            text-decoration: none;
            display: inline-block;
            margin-top: 10px;
        }

        input[type="submit"]:hover, .back-button:hover {
            background-color: #1f618d;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
        }

        th, td {
            padding: 12px;
            border: 1px solid #ddd;
            text-align: center;
        }

        th {
            background-color: #3498db;
            color: white;
        }

        tr:nth-child(even) {
            background-color: #f9f9f9;
        }

        .actions form {
            display: inline-block;
            margin: 0 5px;
        }

        .actions input[type="submit"] {
            background-color: #27ae60;
        }

        .actions input[value="Delete"] {
            background-color: #e74c3c;
        }

        .actions input[type="submit"]:hover {
            opacity: 0.9;
        }

        .button-container {
            text-align: center;
            margin-top: 20px;
        }
    </style>
</head>
<body>

    <div class="form-container">
        <h2>Add New Medicine</h2>
        <form action="AddMedicineServlet" method="post">
            <label>Medicine Name:</label>
            <input type="text" name="name" required>

            <label>Type:</label>
            <select name="type" required>
                <option value="Tablet">Tablet</option>
                <option value="Syrup">Syrup</option>
            </select>

            <label>Dosage:</label>
            <input type="text" name="dosage" required>

            <label>Cost per Unit (₹):</label>
            <input type="number" step="0.01" name="cost" required>

            <input type="submit" value="Add Medicine">
        </form>
    </div>

    <div class="table-container">
        <h2>Available Medicines</h2>
        <table>
            <tr>
                <th>Name</th>
                <th>Type</th>
                <th>Dosage</th>
                <th>Cost (₹)</th>
                <th>Actions</th>
            </tr>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
                    Statement stmt = con.createStatement();
                    ResultSet rs = stmt.executeQuery("SELECT * FROM medicines");

                    while (rs.next()) {
            %>
            <tr>
                <td><%= rs.getString("name") %></td>
                <td><%= rs.getString("type") %></td>
                <td><%= rs.getString("dosage") %></td>
                <td>₹<%= rs.getDouble("cost_per_unit") %></td>
                <td class="actions">
                    <form action="EditMedicineLoaderServlet" method="get">
                        <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                        <input type="submit" value="Edit">
                    </form>
                    <form action="DeleteMedicineServlet" method="post" onsubmit="return confirm('Are you sure you want to delete this medicine?');">
                        <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                        <input type="submit" value="Delete">
                    </form>
                </td>
            </tr>
            <%
                    }
                    con.close();
                } catch (Exception e) {
                    out.println("<tr><td colspan='5'>Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>

    <div class="button-container">
        <a href="adminDashboard.jsp" class="back-button">Back to Dashboard</a>
    </div>

</body>
</html>
