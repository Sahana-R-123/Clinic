<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String name = (String) request.getAttribute("name");
    int age = (request.getAttribute("age") != null) ? (Integer) request.getAttribute("age") : 0;
    double height = (request.getAttribute("height") != null) ? (Double) request.getAttribute("height") : 0.0;
    double weight = (request.getAttribute("weight") != null) ? (Double) request.getAttribute("weight") : 0.0;
    String email = (String) request.getAttribute("email");
    String phone = (String) request.getAttribute("phone");
    int patientId = (request.getAttribute("patientId") != null) ? (Integer) request.getAttribute("patientId") : 0;
    List<Map<String, String>> historyList = (List<Map<String, String>>) request.getAttribute("historyList");
%>
<html>
<head>
    <title>Edit Patient Details</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            margin: 0;
            padding: 30px;
            background-color: #f8f9fa;
        }

        .container {
            max-width: 700px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 0 12px rgba(0, 0, 0, 0.08);
        }

        h2, h3 {
            text-align: center;
            color: #343a40;
            margin-bottom: 20px;
        }

        label {
            font-weight: bold;
            display: block;
            margin-top: 15px;
            color: #495057;
        }

        input[type="text"],
        input[type="number"],
        input[type="email"],
        textarea {
            width: 100%;
            padding: 8px 10px;
            margin-top: 5px;
            border-radius: 6px;
            border: 1px solid #ced4da;
            font-size: 14px;
            background-color: #ffffff;
        }

        input:focus, textarea:focus {
            outline: none;
            border-color: #007bff;
        }

        textarea {
            resize: vertical;
        }

        .history-entry {
            padding: 15px;
            background-color: #f1f3f5;
            border: 1px solid #ced4da;
            border-radius: 8px;
            margin-top: 20px;
            position: relative;
        }

        .remove-btn {
            position: absolute;
            top: 10px;
            right: 10px;
            background-color: #dc3545;
            color: white;
            border: none;
            padding: 5px 9px;
            border-radius: 5px;
            font-size: 11px;
            cursor: pointer;
        }

        .button-container {
            text-align: center;
            margin-top: 25px;
        }

        .add-btn, input[type="submit"] {
            background-color: #007bff;
            color: white;
            padding: 10px 18px;
            margin: 5px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 15px;
        }

        .add-btn:hover, input[type="submit"]:hover {
            background-color: #0056b3;
        }

        @media (max-width: 600px) {
            .container {
                padding: 20px;
            }

            .remove-btn {
                position: static;
                margin-top: 10px;
                display: block;
                width: 100%;
            }
        }
    </style>

    <script>
        function escapeHtml(str) {
            return str.replace(/"/g, '&quot;')
                      .replace(/'/g, '&#39;')
                      .replace(/</g, '&lt;')
                      .replace(/>/g, '&gt;');
        }

        function addHistoryField(condition = '', description = '', historyId = '') {
            const container = document.getElementById("medical-history-container");
            const div = document.createElement("div");
            div.className = "history-entry";

            let html = '';
            html += '<input type="hidden" name="historyId" value="' + escapeHtml(historyId) + '">';
            html += '<label>Condition:</label>';
            html += '<input type="text" name="condition" value="' + escapeHtml(condition) + '">';
            html += '<label>Description:</label>';
            html += '<textarea name="description" rows="3">' + escapeHtml(description) + '</textarea>';
            html += '<button type="button" class="remove-btn" onclick="removeHistoryField(this)">Remove</button>';

            div.innerHTML = html;
            container.appendChild(div);
        }

        function removeHistoryField(button) {
            const entry = button.parentElement;
            const historyIdInput = entry.querySelector('input[name="historyId"]');
            if (historyIdInput && historyIdInput.value !== "") {
                const deleteInput = document.createElement("input");
                deleteInput.type = "hidden";
                deleteInput.name = "deleteHistoryId";
                deleteInput.value = historyIdInput.value;
                document.querySelector("form").appendChild(deleteInput);
            }
            entry.remove();
        }

        window.onload = function () {
            <% if (historyList != null && !historyList.isEmpty()) {
                for (Map<String, String> entry : historyList) {
                    String cond = entry.get("condition") != null ? entry.get("condition") : "";
                    String desc = entry.get("description") != null ? entry.get("description") : "";
                    String id = entry.get("id") != null ? entry.get("id") : "";
            %>
                addHistoryField("<%= cond.replace("\"", "\\\"") %>", "<%= desc.replace("\"", "\\\"") %>", "<%= id %>");
            <%  } } else { %>
                addHistoryField();
            <% } %>
        };
    </script>
</head>
<body>
<div class="container">
    <h2>Edit Your Details</h2>
    <form action="EditPatientServlet" method="post">
        <input type="hidden" name="patientId" value="<%= patientId %>">

        <label for="name">Name:</label>
        <input type="text" id="name" name="name" value="<%= name %>" required>

        <label for="age">Age:</label>
        <input type="number" id="age" name="age" value="<%= age %>" required>

        <label for="height">Height (cm):</label>
        <input type="number" id="height" name="height" step="0.1" value="<%= height %>" required>

        <label for="weight">Weight (kg):</label>
        <input type="number" id="weight" name="weight" step="0.1" value="<%= weight %>" required>

        <label for="email">Email:</label>
        <input type="email" id="email" name="email" value="<%= email %>" required>

        <label for="phone">Phone:</label>
        <input type="text" id="phone" name="phone" value="<%= phone %>" required>

        <h3>Medical History</h3>
        <div id="medical-history-container"></div>

        <div class="button-container">
            <button type="button" class="add-btn" onclick="addHistoryField()">+ Add Medical History</button>
        </div>

        <div class="button-container">
            <input type="submit" value="Save Changes">
        </div>
    </form>
</div>
</body>
</html>
