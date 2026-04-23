package com.clinic.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/cancelAppointment")
public class CancelAppointmentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int appointmentId = Integer.parseInt(request.getParameter("appointmentId"));
        String userRole = request.getParameter("userRole"); // "admin" or "patient"

        Connection conn = null;
        PreparedStatement cancelStmt = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

            // Step 1: Just mark the appointment as cancelled and remove token number
            String cancelSQL = "UPDATE appointments SET status = 'cancelled', token_number = NULL WHERE id = ?";
            cancelStmt = conn.prepareStatement(cancelSQL);
            cancelStmt.setInt(1, appointmentId);
            cancelStmt.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (cancelStmt != null) cancelStmt.close(); } catch (SQLException ignored) {}
            try { if (conn != null) conn.close(); } catch (SQLException ignored) {}
        }

        // Step 2: Redirect back based on user role
        if ("admin".equals(userRole)) {
            response.sendRedirect("AdminAppointments.jsp");
        } else {
            response.sendRedirect("viewAppointments.jsp");
        }
    }
}
