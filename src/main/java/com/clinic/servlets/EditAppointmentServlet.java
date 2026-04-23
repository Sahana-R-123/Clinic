package com.clinic.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/EditAppointmentServlet")
public class EditAppointmentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        int doctorId = Integer.parseInt(request.getParameter("doctorId"));
        String date = request.getParameter("date");
        String timeSlot = request.getParameter("timeSlot");
        String reason = request.getParameter("reason");

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123")) {
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Check if slot is full for approved appointments
            String countSql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND time_slot = ? AND status = 'Approved' AND id != ?";
            PreparedStatement countStmt = conn.prepareStatement(countSql);
            countStmt.setInt(1, doctorId);
            countStmt.setString(2, date);
            countStmt.setString(3, timeSlot);
            countStmt.setInt(4, appointmentId);
            ResultSet countRs = countStmt.executeQuery();
            if (countRs.next() && countRs.getInt(1) >= 10) {
                response.getWriter().println("Error: Cannot edit. Slot already full (10 approved).\n");
                return;
            }

            // Update appointment and reset status to pending (token will be reassigned upon approval)
            String sql = "UPDATE appointments SET doctor_id = ?, appointment_date = ?, time_slot = ?, reason = ?, status = 'pending', token_number = NULL WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, doctorId);
            stmt.setString(2, date);
            stmt.setString(3, timeSlot);
            stmt.setString(4, reason);
            stmt.setInt(5, appointmentId);

            stmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error updating appointment: " + e.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        response.sendRedirect("viewAppointments.jsp");
    }
}
