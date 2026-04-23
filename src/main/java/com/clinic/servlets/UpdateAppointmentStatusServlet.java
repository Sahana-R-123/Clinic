package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/UpdateAppointmentStatusServlet")
public class UpdateAppointmentStatusServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Safely get parameters
    	request.setCharacterEncoding("UTF-8");
        String appointmentIdParam = request.getParameter("appointmentId");
        String statusParam = request.getParameter("status");
        
        System.out.println("DEBUG: appointmentId = " + appointmentIdParam);
        System.out.println("DEBUG: status = " + statusParam);

        // Basic validation
        if (appointmentIdParam == null || statusParam == null) {
            response.getWriter().println("<h3 style='color:red;'>Error: Missing parameters (appointmentId or status)</h3>");
            return;
        }

        int appointmentId;
        try {
            appointmentId = Integer.parseInt(appointmentIdParam);
        } catch (NumberFormatException e) {
            response.getWriter().println("<h3 style='color:red;'>Error: Invalid appointment ID format.</h3>");
            return;
        }

        String status = statusParam.toLowerCase();  // "approved" or "cancelled"

        String url = "jdbc:mysql://localhost:3306/clinic";
        String user = "root";
        String pass = "Mysql@123";
        try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        try (Connection conn = DriverManager.getConnection(url, user, pass)) {
            

            if (status.equals("approved")) {
                // Step 1: Fetch appointment details
                String fetchSql = "SELECT doctor_id, appointment_date, time_slot FROM appointments WHERE id = ?";
                PreparedStatement fetchStmt = conn.prepareStatement(fetchSql);
                fetchStmt.setInt(1, appointmentId);
                ResultSet rs = fetchStmt.executeQuery();

                if (!rs.next()) {
                    response.getWriter().println("<h3 style='color:red;'>Appointment not found.</h3>");
                    return;
                }

                int doctorId = rs.getInt("doctor_id");
                Date appointmentDate = rs.getDate("appointment_date");
                String timeSlot = rs.getString("time_slot");

                // Step 2: Get max token number already assigned (including cancelled)
                String tokenSql = "SELECT MAX(token_number) AS max_token FROM appointments " +
                        "WHERE doctor_id = ? AND appointment_date = ? AND time_slot = ? AND token_number IS NOT NULL";
                PreparedStatement tokenStmt = conn.prepareStatement(tokenSql);
                tokenStmt.setInt(1, doctorId);
                tokenStmt.setDate(2, appointmentDate);
                tokenStmt.setString(3, timeSlot);
                ResultSet tokenRs = tokenStmt.executeQuery();

                int tokenNumber = 1;
                if (tokenRs.next()) {
                    tokenNumber = tokenRs.getInt("max_token") + 1;
                }

                // Step 3: Token limit check
                if (tokenNumber > 10) {
                    response.getWriter().println("<h3 style='color:red;'>Cannot approve: Maximum 10 appointments allowed for this time slot.</h3>");
                    return;
                }

                // Step 4: Approve and assign token
                String updateSql = "UPDATE appointments SET status = 'approved', token_number = ? WHERE id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setInt(1, tokenNumber);
                updateStmt.setInt(2, appointmentId);
                updateStmt.executeUpdate();

            } else {
                // Cancel or other status: clear token number
                String updateSql = "UPDATE appointments SET status = ?, token_number = NULL WHERE id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setString(1, status);
                updateStmt.setInt(2, appointmentId);
                updateStmt.executeUpdate();
            }

        }} catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<h3 style='color:red;'>Error: " + e.getMessage() + "</h3>");
            return;
        }

        // Redirect to admin page
        response.sendRedirect("AdminAppointments.jsp");
    }

    // Support GET for testing or link-based access
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }
}
