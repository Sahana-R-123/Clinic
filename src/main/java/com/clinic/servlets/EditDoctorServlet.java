package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.Arrays;
import java.util.List;

@WebServlet("/editDoctor")
public class EditDoctorServlet extends HttpServlet {
    private static final String DB_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "Mysql@123";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int userId = Integer.parseInt(request.getParameter("userId"));
        int doctorId = Integer.parseInt(request.getParameter("doctorId"));
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String specialization = request.getParameter("specialization");
        


        List<String> days = Arrays.asList("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

                // Update users table
                PreparedStatement psUser = conn.prepareStatement(
                    "UPDATE users SET name=?, email=?, specialization=? WHERE id=?"
                );
                psUser.setString(1, name);
                psUser.setString(2, email);
                psUser.setString(3, specialization);
                psUser.setInt(4, userId);
                psUser.executeUpdate();

                // Update doctors table
                PreparedStatement psDoctor = conn.prepareStatement(
                    "UPDATE doctors SET full_name=?, specialization=?, email=? WHERE doctor_id=?"
                );
                psDoctor.setString(1, name);
                psDoctor.setString(2, specialization);
                psDoctor.setString(3, email);
                psDoctor.setInt(4, doctorId);
                psDoctor.executeUpdate();

                // Delete existing availability
                PreparedStatement psDelete = conn.prepareStatement(
                    "DELETE FROM doctor_availability WHERE doctor_id=?"
                );
                psDelete.setInt(1, doctorId);
                psDelete.executeUpdate();

                // Insert updated availability
                PreparedStatement psInsert = conn.prepareStatement(
                    "INSERT INTO doctor_availability (doctor_id, day_of_week, start_time, end_time) VALUES (?, ?, ?, ?)"
                );
                for (String day : days) {
                    String from = request.getParameter(day + "_from");
                    String to = request.getParameter(day + "_to");
                    if (from != null && !from.isEmpty() && to != null && !to.isEmpty()) {
                        psInsert.setInt(1, doctorId);
                        psInsert.setString(2, day);
                        psInsert.setString(3, from);
                        psInsert.setString(4, to);
                        psInsert.addBatch();
                    }
                }
                psInsert.executeBatch();

                response.sendRedirect("listDoctors.jsp");
            }
        } catch (Exception e) {
            throw new ServletException("Error updating doctor details", e);
        }
    }
}
