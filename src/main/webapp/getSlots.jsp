<%@ page import="java.sql.*, java.time.DayOfWeek, java.time.LocalDate, java.time.LocalTime" %>
<%
    String doctorId = request.getParameter("doctorId");
    String dateStr = request.getParameter("date");

    if (doctorId == null || dateStr == null || doctorId.isEmpty() || dateStr.isEmpty()) return;

    LocalDate selectedDate = LocalDate.parse(dateStr);
    DayOfWeek day = selectedDate.getDayOfWeek(); // e.g., MONDAY
    String dayName = day.toString().substring(0, 1) + day.toString().substring(1).toLowerCase(); // Capitalize

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

        ps = conn.prepareStatement("SELECT start_time, end_time FROM doctor_availability WHERE doctor_id = ? AND day_of_week = ?");
        ps.setInt(1, Integer.parseInt(doctorId));
        ps.setString(2, dayName);
        rs = ps.executeQuery();

        if (rs.next()) {
            String start = rs.getString("start_time"); // expected format: HH:mm
            String end = rs.getString("end_time");

            LocalTime now = LocalTime.now();
            LocalDate today = LocalDate.now();

            LocalTime startTime = LocalTime.parse(start);
            LocalTime endTime = LocalTime.parse(end);
            LocalTime slot = startTime;

            boolean hasValidSlots = false;

            while (slot.plusMinutes(60).compareTo(endTime) <= 0) {
                // Show only future time slots if the selected date is today
                if (!selectedDate.isEqual(today) || slot.isAfter(now)) {
                    String display = slot + " - " + slot.plusMinutes(60);
%>
                    <option value="<%= display %>"><%= display %></option>
<%
                    hasValidSlots = true;
                }
                slot = slot.plusMinutes(60);
            }

            if (!hasValidSlots) {
%>
                <option disabled>No available time slots</option>
<%
            }
        } else {
%>
            <option disabled>No availability for this day</option>
<%
        }
    } catch (Exception e) {
%>
        <option disabled>Error loading slots</option>
<%
        e.printStackTrace(); // For debugging (optional)
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception e) {}
        if (ps != null) try { ps.close(); } catch (Exception e) {}
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>
