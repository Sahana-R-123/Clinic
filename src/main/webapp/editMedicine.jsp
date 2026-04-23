<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    int id = (Integer) request.getAttribute("id");
    String name = (String) request.getAttribute("name");
    String type = (String) request.getAttribute("type");
    String dosage = (String) request.getAttribute("dosage");
    double cost = (Double) request.getAttribute("cost");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Medicine</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f4f6f8;
            margin: 0;
            padding: 40px;
            display: flex;
            justify-content: center;
            align-items: center;
            flex-direction: column;
        }

        h2 {
            color: #2c3e50;
            margin-bottom: 20px;
        }

        .form-container {
            background: #fff;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 12px rgba(0, 0, 0, 0.1);
            width: 100%;
            max-width: 500px;
        }

        label {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
            color: #333;
        }

        input[type="text"], input[type="number"], select {
            width: 100%;
            padding: 10px;
            margin-bottom: 18px;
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
        }

        input[type="submit"]:hover, .back-button:hover {
            background-color: #1f618d;
        }

        .button-container {
            text-align: center;
            margin-top: 20px;
        }
    </style>
</head>
<body>

    <div class="form-container">
        <h2>Edit Medicine</h2>
        <form action="UpdateMedicineServlet" method="post">
            <input type="hidden" name="id" value="<%= id %>">

            <label>Name:</label>
            <input type="text" name="name" value="<%= name %>" required>

            <label>Type:</label>
            <select name="type" required>
                <option value="Tablet" <%= "Tablet".equals(type) ? "selected" : "" %>>Tablet</option>
                <option value="Syrup" <%= "Syrup".equals(type) ? "selected" : "" %>>Syrup</option>
            </select>

            <label>Dosage:</label>
            <input type="text" name="dosage" value="<%= dosage %>" required>

            <label>Cost (₹):</label>
            <input type="number" step="0.01" name="cost" value="<%= cost %>" required>

            <div class="button-container">
                <input type="submit" value="Update">
            </div>
        </form>

        <div class="button-container" style="margin-top: 15px;">
            <a href="manageMedicines.jsp" class="back-button">Back to Medicine List</a>
        </div>
    </div>

</body>
</html>
