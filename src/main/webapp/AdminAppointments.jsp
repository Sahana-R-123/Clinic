<%@ page import="java.sql.*, java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String name = (session != null) ? (String) session.getAttribute("name") : null;
    if (name == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String url = "jdbc:mysql://localhost:3306/clinic";
    String dbUser = "root";
    String dbPass = "Mysql@123";

    String filterStatus = request.getParameter("status");
    String filterDate = request.getParameter("date");
    String filterDoctor = request.getParameter("doctor");
    String filterSpecialization = request.getParameter("specialization");

    if (filterStatus == null) filterStatus = "all";
    if (filterDate == null) filterDate = "";
    if (filterDoctor == null) filterDoctor = "";
    if (filterSpecialization == null) filterSpecialization = "all";

    List<String> specializationOptions = new ArrayList<>();
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, dbUser, dbPass);
             PreparedStatement stmt = conn.prepareStatement("SELECT DISTINCT specialization FROM doctors");
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                specializationOptions.add(rs.getString("specialization"));
            }
        }
    } catch (Exception e) {
        specializationOptions.add("Error loading specializations");
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin - Manage Appointments</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f0f2f5;
            padding: 40px;
            color: #333;
        }
        h2 {
            color: #343a40;
            margin-bottom: 20px;
        }

        .filter-form {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 30px;
            background: #fff;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        .filter-form label {
            font-weight: bold;
        }
        .filter-form input[type="date"],
        .filter-form input[type="text"],
        .filter-form select {
            padding: 8px;
            border-radius: 5px;
            border: 1px solid #ccc;
        }
        .filter-form input[type="submit"] {
            background: #007bff;
            color: #fff;
            border: none;
            padding: 8px 16px;
            border-radius: 5px;
            cursor: pointer;
        }
        .filter-form input[type="submit"]:hover {
            background: #0056b3;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        th, td {
            padding: 12px;
            text-align: center;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #007bff;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f9f9f9;
        }
        tr:hover {
            background-color: #eef3f9;
        }

        .btn-approve, .btn-cancel {
            padding: 6px 12px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
        }
        .btn-approve {
            background-color: #28a745;
            color: white;
        }
        .btn-approve:hover {
            background-color: #218838;
        }
        .btn-cancel {
            background-color: #dc3545;
            color: white;
        }
        .btn-cancel:hover {
            background-color: #c82333;
        }

        .status-approved { color: green; font-weight: bold; }
        .status-cancelled { color: red; font-weight: bold; }
        .status-pending { color: orange; font-weight: bold; }

        .back {
            margin-top: 30px;
            display: inline-block;
            text-decoration: none;
            background: #007bff;
            color: white;
            padding: 10px 18px;
            border-radius: 4px;
        }
        .back:hover {
            background: #0056b3;
        }
    </style>
</head>
<body>

<h2>Manage Patient Appointments</h2>

<form class="filter-form" method="get" action="AdminAppointments.jsp">
    <label>Status:
        <select name="status">
            <option value="all" <%= "all".equalsIgnoreCase(filterStatus) ? "selected" : "" %>>All</option>
            <option value="pending" <%= "pending".equalsIgnoreCase(filterStatus) ? "selected" : "" %>>Pending</option>
            <option value="approved" <%= "approved".equalsIgnoreCase(filterStatus) ? "selected" : "" %>>Approved</option>
            <option value="cancelled" <%= "cancelled".equalsIgnoreCase(filterStatus) ? "selected" : "" %>>Cancelled</option>
        </select>
    </label>

    <label>Date:
        <input type="date" name="date" value="<%= filterDate %>">
    </label>

    <label>Doctor:
        <input type="text" name="doctor" placeholder="Doctor name..." value="<%= filterDoctor %>">
    </label>

    <label>Specialization:
        <select name="specialization">
            <option value="all" <%= "all".equalsIgnoreCase(filterSpecialization) ? "selected" : "" %>>All</option>
            <% for (String spec : specializationOptions) { %>
                <option value="<%= spec %>" <%= spec.equalsIgnoreCase(filterSpecialization) ? "selected" : "" %>><%= spec %></option>
            <% } %>
        </select>
    </label>

    <input type="submit" value="Filter">
</form>

<table>
    <tr>
        <th>Appointment ID</th>
        <th>Patient Name</th>
        <th>Doctor</th>
        <th>Specialization</th>
        <th>Date</th>
        <th>Time Slot</th>
        <th>Status</th>
        <th>Token</th>
        <th>Reason</th>
        <th>Actions</th>
    </tr>

<%
    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPass)) {
        StringBuilder sql = new StringBuilder(
            "SELECT a.id, u.name AS patient_name, d.full_name AS doctor_name, d.specialization, " +
            "a.appointment_date, a.time_slot, a.status, a.token_number, a.reason " +
            "FROM appointments a " +
            "JOIN users u ON a.patient_id = u.id " +
            "JOIN doctors d ON a.doctor_id = d.doctor_id " +
            "WHERE 1=1"
        );

        List<String> conditions = new ArrayList<>();
        if (!"all".equalsIgnoreCase(filterStatus)) {
            sql.append(" AND a.status = ?");
            conditions.add(filterStatus);
        }
        if (!filterDate.trim().isEmpty()) {
            sql.append(" AND a.appointment_date = ?");
            conditions.add(filterDate);
        }
        if (!filterDoctor.trim().isEmpty()) {
            sql.append(" AND d.full_name LIKE ?");
            conditions.add("%" + filterDoctor + "%");
        }
        if (!"all".equalsIgnoreCase(filterSpecialization)) {
            sql.append(" AND d.specialization = ?");
            conditions.add(filterSpecialization);
        }

        sql.append(" ORDER BY a.appointment_date DESC");

        try (PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < conditions.size(); i++) {
                stmt.setString(i + 1, conditions.get(i));
            }

            try (ResultSet rs = stmt.executeQuery()) {
                boolean hasData = false;
                while (rs.next()) {
                    hasData = true;
                    String status = rs.getString("status");
%>
    <tr>
        <td><%= rs.getInt("id") %></td>
        <td><%= rs.getString("patient_name") %></td>
        <td><%= rs.getString("doctor_name") %></td>
        <td><%= rs.getString("specialization") %></td>
        <td><%= rs.getDate("appointment_date") %></td>
        <td><%= rs.getString("time_slot") %></td>
        <td class="status-<%= status.toLowerCase() %>">
            <%= status.substring(0,1).toUpperCase() + status.substring(1).toLowerCase() %>
        </td>
        <td><%= rs.getInt("token_number") == 0 && rs.wasNull() ? "—" : rs.getInt("token_number") %></td>
        <td><%= rs.getString("reason") %></td>
        <td>
            <% if ("approved".equalsIgnoreCase(status)) { %>
                <form action="ViewPrescriptionAdmin.jsp" method="get" style="display:inline;">
                    <input type="hidden" name="appointmentId" value="<%= rs.getInt("id") %>">
                    <input type="submit" value="View Prescription" class="btn-approve">
                </form>
            <% } else if ("pending".equalsIgnoreCase(status)) { %>
                <form action="UpdateAppointmentStatusServlet" method="post" style="display:inline;">
                    <input type="hidden" name="appointmentId" value="<%= rs.getInt("id") %>">
                    <input type="hidden" name="status" value="approved">
                    <input type="submit" value="Approve" class="btn-approve" onclick="return confirm('Approve this appointment?');">
                </form>
            <% } %>

            <% if (!"cancelled".equalsIgnoreCase(status)) { %>
                <form action="cancelAppointment" method="post" style="display:inline; margin-left:5px;">
                    <input type="hidden" name="appointmentId" value="<%= rs.getInt("id") %>">
                    <input type="hidden" name="userRole" value="admin">
                    <input type="submit" value="Cancel" class="btn-cancel" onclick="return confirm('Cancel this appointment?');">
                </form>
            <% } %>
        </td>
    </tr>
<%
                }
                if (!hasData) {
%>
    <tr><td colspan="10">No appointments found.</td></tr>
<%
                }
            }
        }
    } catch (Exception e) {
%>
    <tr><td colspan="10" style="color:red;">Error: <%= e.getMessage() %></td></tr>
<%
    }
%>
</table>

<a href="adminDashboard.jsp" class="back">⬅ Back to Dashboard</a>

</body>
</html>
