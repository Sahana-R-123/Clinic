package com.clinic.servlets;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final String DB_URL = "jdbc:mysql://localhost:3306/clinic";
    private final String DB_USER = "root";
    private final String DB_PASS = "Mysql@123";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String password = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS)) {

                String sql = "SELECT id, role FROM users WHERE name = ? AND password = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, name);
                stmt.setString(2, password);

                ResultSet rs = stmt.executeQuery();

                if (rs.next()) {
                    int userId = rs.getInt("id");
                    String role = rs.getString("role");

                    HttpSession session = request.getSession();
                    session.setAttribute("userId", userId);
                    session.setAttribute("name", name);
                    session.setAttribute("role", role);

                    if ("doctor".equalsIgnoreCase(role)) {
                        // Fetch doctor_id from doctors table using userId
                        String doctorSql = "SELECT doctor_id FROM doctors WHERE user_id = ?";
                        try (PreparedStatement doctorStmt = conn.prepareStatement(doctorSql)) {
                            doctorStmt.setInt(1, userId);
                            ResultSet doctorRs = doctorStmt.executeQuery();
                            if (doctorRs.next()) {
                                int doctorId = doctorRs.getInt("doctor_id");
                                session.setAttribute("doctorId", doctorId);
                            } else {
                                session.setAttribute("doctorId", null);
                            }
                        }
                    }

                    // Role-based redirect - only one redirect call here
                    if ("doctor".equalsIgnoreCase(role)) {
                        response.sendRedirect("doctorDashboard.jsp");
                    } else if ("patient".equalsIgnoreCase(role)) {
                        response.sendRedirect("patientDashboard.jsp");
                    } else if ("admin".equalsIgnoreCase(role)) {
                        response.sendRedirect("adminDashboard.jsp");
                    } else {
                        response.sendRedirect("dashboard.jsp");
                    }
                } else {
                    response.sendRedirect("login.jsp?error=invalid");
                }

            }

        } catch (Exception e) {
            throw new ServletException("Login failed", e);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Redirect GET requests to login page
        response.sendRedirect("login.jsp");
    }
}
