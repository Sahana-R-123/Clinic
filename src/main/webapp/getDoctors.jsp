<%@ page import="java.sql.*" %>
<%
    String specialization = request.getParameter("specialization");
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
        ps = conn.prepareStatement("SELECT doctor_id, full_name FROM doctors WHERE specialization = ?");
        ps.setString(1, specialization);
        rs = ps.executeQuery();
%>
    <option value="">-- Select Doctor --</option>
<%
        while (rs.next()) {
%>
    <option value="<%= rs.getInt("doctor_id") %>"><%= rs.getString("full_name") %></option>
<%
        }
    } catch (Exception e) {
        out.println("<option>Error loading doctors</option>");
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
%>
