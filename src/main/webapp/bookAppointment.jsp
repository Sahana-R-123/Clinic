<%@ page import="java.sql.*, java.time.LocalDate" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Book Appointment</title>
    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f5f7fa;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: flex-start;
            min-height: 100vh;
            padding-top: 50px;
            color: #333;
        }

        .container {
            background: #fff;
            padding: 30px 40px;
            border-radius: 12px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.1);
            width: 400px;
        }

        h2 {
            margin-top: 0;
            margin-bottom: 25px;
            font-weight: 700;
            color: #007bff;
            text-align: center;
            letter-spacing: 1px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #444;
        }

        select, input[type="date"], input[type="text"] {
            width: 100%;
            padding: 10px 12px;
            border: 1.8px solid #ddd;
            border-radius: 8px;
            font-size: 15px;
            transition: border-color 0.3s ease;
            margin-bottom: 20px;
        }

        select:focus, input[type="date"]:focus, input[type="text"]:focus {
            border-color: #007bff;
            outline: none;
            box-shadow: 0 0 6px rgba(0, 123, 255, 0.3);
        }

        input[type="submit"] {
            background: #007bff;
            border: none;
            color: white;
            font-size: 17px;
            font-weight: 700;
            padding: 12px 0;
            border-radius: 10px;
            cursor: pointer;
            width: 100%;
            transition: background-color 0.3s ease;
        }

        input[type="submit"]:hover {
            background: #0056b3;
        }

        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #007bff;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .back-link:hover {
            color: #0056b3;
            text-decoration: underline;
        }

        @media (max-width: 480px) {
            .container {
                width: 90%;
                padding: 25px 20px;
            }
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Book an Appointment</h2>

    <form action="BookAppointmentServlet" method="post">
        <!-- Specialization -->
        <label for="specialization">Choose Specialization:</label>
        <select name="specialization" id="specialization" required>
            <option value="">-- Select Specialization --</option>
            <%
                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
                    stmt = conn.createStatement();
                    rs = stmt.executeQuery("SELECT DISTINCT specialization FROM doctors");
                    while (rs.next()) {
            %>
                <option value="<%= rs.getString("specialization") %>"><%= rs.getString("specialization") %></option>
            <%
                    }
                } catch (Exception e) {
                    out.println("<option disabled>Error loading specializations</option>");
                } finally {
                    if (rs != null) rs.close();
                    if (stmt != null) stmt.close();
                    if (conn != null) conn.close();
                }
            %>
        </select>

        <!-- Doctor -->
        <label for="doctorId">Select Doctor:</label>
        <select name="doctorId" id="doctorId" required>
            <option value="">-- Select Doctor --</option>
        </select>

        <!-- Date -->
        <label for="date">Date:</label>
        <input type="date" name="date" id="date" required min="<%= LocalDate.now() %>">

        <!-- Time Slot -->
        <label for="timeSlot">Time Slot:</label>
        <select name="timeSlot" id="timeSlot" required>
            <option value="">-- Select Time Slot --</option>
        </select>

        <!-- Reason -->
        <label for="reason">Reason (max 20 chars):</label>
        <input type="text" name="reason" id="reason" maxlength="20" required placeholder="Brief reason">

        <input type="submit" value="Book Appointment">
    </form>

    <a href="patientDashboard.jsp" class="back-link">⬅ Back to Dashboard</a>
</div>

<script>
    // Load doctors for selected specialization
    document.getElementById("specialization").addEventListener("change", function () {
        const specialization = this.value;
        const doctorSelect = document.getElementById("doctorId");
        doctorSelect.innerHTML = "<option value=''>Loading...</option>";

        fetch("getDoctors.jsp?specialization=" + encodeURIComponent(specialization))
            .then(response => response.text())
            .then(data => {
                doctorSelect.innerHTML = data;
                document.getElementById("timeSlot").innerHTML = "<option value=''>-- Select Time Slot --</option>";
            });
    });

    // Load slots when doctor and date are selected
    document.getElementById("doctorId").addEventListener("change", loadSlots);
    document.getElementById("date").addEventListener("change", loadSlots);

    function loadSlots() {
        const doctorId = document.getElementById("doctorId").value;
        const date = document.getElementById("date").value;
        const slotSelect = document.getElementById("timeSlot");

        if (doctorId && date) {
            slotSelect.innerHTML = "<option>Loading...</option>";
            fetch("getSlots.jsp?doctorId=" + doctorId + "&date=" + date)
                .then(response => response.text())
                .then(data => {
                    slotSelect.innerHTML = data;
                });
        }
    }
</script>

</body>
</html>
