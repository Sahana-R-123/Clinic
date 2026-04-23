package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/DoctorListServlet")
public class DoctorListServlet extends HttpServlet {

    public static class Doctor {
        public int id;
        public String name;
        public String specialization;
        public String availability;

        public Doctor(int id, String name, String specialization, String availability) {
            this.id = id;
            this.name = name;
            this.specialization = specialization;
            this.availability = availability;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Doctor> doctors = new ArrayList<>();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            String url = "jdbc:mysql://localhost:3306/clinic";
            String username = "root";
            String password = "Mysql@123";

            try (Connection conn = DriverManager.getConnection(url, username, password)) {
                String sql = "SELECT d.doctor_id, d.full_name, d.specialization, " +
                             "GROUP_CONCAT(CONCAT(da.day_of_week, ' ', TIME_FORMAT(da.start_time, '%h:%i %p'), '-', TIME_FORMAT(da.end_time, '%h:%i %p')) SEPARATOR ', ') AS availability " +
                             "FROM doctors d " +
                             "LEFT JOIN doctor_availability da ON d.doctor_id = da.doctor_id " +
                             "GROUP BY d.doctor_id, d.full_name, d.specialization";

                try (PreparedStatement stmt = conn.prepareStatement(sql);
                     ResultSet rs = stmt.executeQuery()) {

                    while (rs.next()) {
                        doctors.add(new Doctor(
                            rs.getInt("doctor_id"),
                            rs.getString("full_name"),
                            rs.getString("specialization"),
                            rs.getString("availability") != null ? rs.getString("availability") : "Not Available"
                        ));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("doctors", doctors);
        request.getRequestDispatcher("patientDoctors.jsp").forward(request, response);

        // Debug output
        System.out.println("Doctors fetched: " + doctors.size());
        for (Doctor d : doctors) {
            System.out.println(d.name + " - " + d.specialization + " - " + d.availability);
        }
    }
}
