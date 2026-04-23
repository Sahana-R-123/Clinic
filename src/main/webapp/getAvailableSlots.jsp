<%@ page import="java.sql.*, java.time.*" %>
<%
    String doctorId = request.getParameter("doctorId");
    String dateStr = request.getParameter("date");

    if (doctorId == null || dateStr == null || doctorId.isEmpty() || dateStr.isEmpty()) return;

    LocalDate selectedDate = LocalDate.parse(dateStr);
    DayOfWeek day = selectedDate.getDayOfWeek();
    String dayName = day.toString().substring(0,1) + day.toString().substring(1).toLowerCase();

    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123")) {
        Class.forName("com.mysql.cj.jdbc.Driver");

        PreparedStatement ps = conn.prepareStatement(
            "SELECT start_time, end_time FROM doctor_availability WHERE doctor_id = ? AND day_of_week = ?"
        );
        ps.setInt(1, Integer.parseInt(doctorId));
        ps.setString(2, dayName);
        ResultSet rs = ps.executeQuery();

        boolean hasValidSlot = false;

        if (rs.next()) {
            LocalTime start = LocalTime.parse(rs.getString("start_time"));
            LocalTime end = LocalTime.parse(rs.getString("end_time"));

            LocalTime now = LocalTime.now();
            LocalDate today = LocalDate.now();

            while (start.plusMinutes(60).compareTo(end) <= 0) {
                // Skip past slots if booking for today
                if (!selectedDate.isEqual(today) || start.isAfter(now)) {
                    String slot = start + " - " + start.plusMinutes(60);
%>
    <option value="<%= slot %>"><%= slot %></option>
<%
                    hasValidSlot = true;
                }
                start = start.plusMinutes(60);
            }

            if (!hasValidSlot) {
%>
    <option disabled>No available time slots</option>
<%
            }
        } else {
%>
    <option disabled>No availability for this day</option>
<%
        }

        rs.close();
        ps.close();
    } catch (Exception e) {
%>
    <option disabled>Error loading slots</option>
<%
        e.printStackTrace(); // Optional: for debugging
    }
%>
