<%@ page import="java.sql.*, java.time.LocalDate" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title>Edit Appointment</title>
    <style>
        /* Reuse styles from Book Appointment for consistency */
        * { box-sizing: border-box; }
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
        select, input[type="date"], input[type="text"], textarea {
            width: 100%;
            padding: 10px 12px;
            border: 1.8px solid #ddd;
            border-radius: 8px;
            font-size: 15px;
            margin-bottom: 20px;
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
        }
        input[type="submit"]:hover { background: #0056b3; }
        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #007bff;
            text-decoration: none;
            font-weight: 600;
        }
        .back-link:hover { color: #0056b3; text-decoration: underline; }
    </style>
</head>
<body>
<%
    String appointmentIdStr = request.getParameter("appointmentId");
    if (appointmentIdStr == null || appointmentIdStr.isEmpty()) {
%>
    <div class="container">
        <h3 style="color:red;">Error: Appointment ID is missing.</h3>
        <a href="viewAppointments.jsp" class="back-link">⬅ Back</a>
    </div>
<%
        return;
    }

    int appointmentId = Integer.parseInt(appointmentIdStr);
    int doctorId = 0;
    String specialization = "", reason = "", date = "", timeSlot = "";
%>
<div class="container">
    <h2>Edit Appointment</h2>
<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
        PreparedStatement ps = conn.prepareStatement(
            "SELECT d.specialization, a.doctor_id, a.appointment_date, a.time_slot, a.reason FROM appointments a JOIN doctors d ON a.doctor_id = d.doctor_id WHERE a.id = ?"
        );
        ps.setInt(1, appointmentId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            specialization = rs.getString("specialization");
            doctorId = rs.getInt("doctor_id");
            date = rs.getString("appointment_date");
            timeSlot = rs.getString("time_slot");
            reason = rs.getString("reason");
        }
        rs.close();
        ps.close();
        conn.close();
    } catch (Exception e) {
        out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
    }
%>
    <form action="EditAppointmentServlet" method="post">
        <input type="hidden" name="appointmentId" value="<%= appointmentId %>">

        <label for="specialization">Choose Specialization:</label>
        <select name="specialization" id="specialization" required>
            <option value="">-- Select Specialization --</option>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
                    Statement stmt = conn.createStatement();
                    ResultSet rs = stmt.executeQuery("SELECT DISTINCT specialization FROM doctors");
                    while (rs.next()) {
                        String spec = rs.getString("specialization");
            %>
            <option value="<%= spec %>" <%= spec.equals(specialization) ? "selected" : "" %>><%= spec %></option>
            <%
                    }
                    rs.close();
                    stmt.close();
                    conn.close();
                } catch (Exception e) {
                    out.println("<option disabled>Error loading specializations</option>");
                }
            %>
        </select>

        <label for="doctorId">Select Doctor:</label>
        <select name="doctorId" id="doctorId" required>
            <option value="">Loading...</option>
        </select>

        <label for="date">Date:</label>
        <input type="date" name="date" id="date" required value="<%= date %>" min="<%= LocalDate.now() %>">

        <label for="timeSlot">Time Slot:</label>
        <select name="timeSlot" id="timeSlot" required>
            <option value="">Loading...</option>
        </select>

        <label for="reason">Reason:</label>
        <input type="text" name="reason" id="reason" maxlength="20" value="<%= reason %>" required>

        <input type="submit" value="Update Appointment">
    </form>
    <a href="viewAppointments.jsp" class="back-link">⬅ Back</a>
</div>

<script>
    const doctorId = "<%= doctorId %>";
    const selectedTimeSlot = "<%= timeSlot %>";

    function loadDoctors() {
        const specialization = document.getElementById("specialization").value;
        fetch("getDoctors.jsp?specialization=" + encodeURIComponent(specialization))
            .then(res => res.text())
            .then(data => {
                document.getElementById("doctorId").innerHTML = data;
                document.getElementById("doctorId").value = doctorId;
                loadSlots();
            });
    }

    function loadSlots() {
        const docId = document.getElementById("doctorId").value;
        const date = document.getElementById("date").value;
        if (docId && date) {
            fetch("getSlots.jsp?doctorId=" + docId + "&date=" + date)
                .then(res => res.text())
                .then(data => {
                    document.getElementById("timeSlot").innerHTML = data;
                    document.getElementById("timeSlot").value = selectedTimeSlot;
                });
        }
    }

    document.getElementById("specialization").addEventListener("change", loadDoctors);
    document.getElementById("doctorId").addEventListener("change", loadSlots);
    document.getElementById("date").addEventListener("change", loadSlots);

    window.addEventListener("DOMContentLoaded", loadDoctors);
</script>

</body>
</html>
