package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/deleteDoctor")
public class DeleteDoctorServlet extends HttpServlet {
    private static final String DB_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "Mysql@123";

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userIdStr = request.getParameter("userId");
        String email = request.getParameter("email");

        if (userIdStr == null || userIdStr.isEmpty() || email == null || email.isEmpty()) {
            // Missing parameters, redirect back with error
            response.sendRedirect("listDoctors.jsp?error=missingParameters");
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(userIdStr);
        } catch (NumberFormatException e) {
            // Invalid userId format
            response.sendRedirect("listDoctors.jsp?error=invalidUserId");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

                String deleteDoctor = "DELETE FROM doctors WHERE email = ?";
                PreparedStatement psDoctor = conn.prepareStatement(deleteDoctor);
                psDoctor.setString(1, email);
                psDoctor.executeUpdate();

                String deleteUser = "DELETE FROM users WHERE id = ?";
                PreparedStatement psUser = conn.prepareStatement(deleteUser);
                psUser.setInt(1, userId);
                psUser.executeUpdate();

                response.sendRedirect("listDoctors.jsp?success=doctorDeleted");
            }
        } catch (Exception e) {
            throw new ServletException("Error deleting doctor", e);
        }
    }
}
