package com.clinic.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/BookAppointmentServlet")
public class BookAppointmentServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        int doctorId = Integer.parseInt(request.getParameter("doctorId"));
        String date = request.getParameter("date");
        String timeSlot = request.getParameter("timeSlot");
        String reason = request.getParameter("reason");

        try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123")) {
            Class.forName("com.mysql.cj.jdbc.Driver");

            PreparedStatement checkDoctor = conn.prepareStatement("SELECT doctor_id FROM doctors WHERE doctor_id = ?");
            checkDoctor.setInt(1, doctorId);
            ResultSet rsDoctor = checkDoctor.executeQuery();
            if (!rsDoctor.next()) {
                response.getWriter().println("Error: Doctor does not exist.");
                return;
            }

            // Check if token limit reached for approved appointments
            String countSql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND time_slot = ? AND status = 'Approved'";
            PreparedStatement countStmt = conn.prepareStatement(countSql);
            countStmt.setInt(1, doctorId);
            countStmt.setString(2, date);
            countStmt.setString(3, timeSlot);
            ResultSet countRs = countStmt.executeQuery();
            if (countRs.next() && countRs.getInt(1) >= 10) {
                response.getWriter().println("Error: Slot is full. Maximum 10 approved appointments allowed.");
                return;
            }

            // Insert with pending status (no token number)
            String sql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, time_slot, status, reason) VALUES (?, ?, ?, ?, 'pending', ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, userId);
            stmt.setInt(2, doctorId);
            stmt.setString(3, date);
            stmt.setString(4, timeSlot);
            stmt.setString(5, reason);

            stmt.executeUpdate();

        } catch (ClassNotFoundException e) {
            response.getWriter().println("JDBC Driver not found: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error booking appointment: " + e.getMessage());
        }

        response.sendRedirect("viewAppointments.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("patientDashboard.jsp");
    }
}