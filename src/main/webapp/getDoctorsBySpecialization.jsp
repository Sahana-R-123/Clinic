<%@ page import="java.sql.*" %>
<%
    String specialization = request.getParameter("specialization");
    if (specialization == null || specialization.isEmpty()) return;

    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123")) {
        Class.forName("com.mysql.cj.jdbc.Driver");
        PreparedStatement ps = conn.prepareStatement("SELECT doctor_id, full_name FROM doctors WHERE specialization = ?");
        ps.setString(1, specialization);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
%>
    <option value="<%= rs.getInt("doctor_id") %>"><%= rs.getString("full_name") %></option>
<%
        }
        rs.close();
        ps.close();
    } catch (Exception e) {
        out.println("<option>Error loading doctors</option>");
    }
%>
