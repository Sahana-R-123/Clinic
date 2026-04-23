package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/SavePrescriptionServlet")
public class SavePrescriptionServlet extends HttpServlet {

    private static final String DB_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "Mysql@123"; // Change as needed

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String appointmentId = request.getParameter("appointmentId");
        String patientId = request.getParameter("patientId");

        String[] medicineNames = request.getParameterValues("medicine[]");
        String[] dosages = request.getParameterValues("dosage[]");
        String[] daysArray = request.getParameterValues("days[]");

        if (medicineNames == null || dosages == null || daysArray == null) {
            response.sendRedirect("error.jsp"); // Optional error page
            return;
        }

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

            conn.setAutoCommit(false);

            String sql = "INSERT INTO prescriptions (appointment_id, patient_id, medicine_name, dosage, days, timings) " +
                         "VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);

            for (int i = 0; i < medicineNames.length; i++) {
                String medicine = medicineNames[i];
                String dosage = dosages[i];
                int days = Integer.parseInt(daysArray[i]);

                String[] timings = request.getParameterValues("timing_" + i + "[]");
                String timingString = (timings != null) ? String.join(", ", timings) : "";

                stmt.setInt(1, Integer.parseInt(appointmentId));
                stmt.setInt(2, Integer.parseInt(patientId));
                stmt.setString(3, medicine);
                stmt.setString(4, dosage);
                stmt.setInt(5, days);
                stmt.setString(6, timingString);

                stmt.addBatch();
            }

            stmt.executeBatch();
            conn.commit();
            stmt.close();

            // ✅ Redirect after success
            response.sendRedirect("DoctorAppointments.jsp");

        } catch (SQLException e) {
            e.printStackTrace();
            
        } catch (Exception ex) {
            ex.printStackTrace();
           
        }
    }

    // Handle GET requests gracefully
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("DoctorAppointments.jsp");
    }
}
