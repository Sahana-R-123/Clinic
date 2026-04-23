package com.clinic.servlets;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/signup")
public class SignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASS = "Mysql@123";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("signup.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password"); // plain text password
        String role = request.getParameter("role");
        String specialization = request.getParameter("specialization");
        String availabilityStr = request.getParameter("availability");

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS);
            conn.setAutoCommit(false);

            try {
                // Check if email already exists
                PreparedStatement checkStmt = conn.prepareStatement("SELECT * FROM users WHERE email = ?");
                checkStmt.setString(1, email);
                ResultSet rs = checkStmt.executeQuery();

                if (rs.next()) {
                    out.println("<h3 style='color:red;'>Email already registered. Please try another.</h3>");
                    conn.close();
                    return;
                }

                // Insert into users table
                String userSql = "INSERT INTO users (name, email, password, role, specialization) VALUES (?, ?, ?, ?, ?)";
                PreparedStatement userStmt = conn.prepareStatement(userSql, Statement.RETURN_GENERATED_KEYS);
                userStmt.setString(1, name);
                userStmt.setString(2, email);
                userStmt.setString(3, password); // plain text password
                userStmt.setString(4, role);
                userStmt.setString(5, "doctor".equalsIgnoreCase(role) ? specialization : null);
                int rowsInserted = userStmt.executeUpdate();

                if (rowsInserted > 0) {
                    ResultSet generatedKeys = userStmt.getGeneratedKeys();
                    int userId = -1;
                    if (generatedKeys.next()) {
                        userId = generatedKeys.getInt(1);
                    }

                    if ("doctor".equalsIgnoreCase(role) && userId != -1) {
                        // Insert into doctors table
                        String doctorSql = "INSERT INTO doctors (full_name, specialization, email, user_id) VALUES (?, ?, ?, ?)";
                        PreparedStatement doctorStmt = conn.prepareStatement(doctorSql, Statement.RETURN_GENERATED_KEYS);
                        doctorStmt.setString(1, name);
                        doctorStmt.setString(2, specialization);
                        doctorStmt.setString(3, email);
                        doctorStmt.setInt(4, userId);
                        doctorStmt.executeUpdate();

                        // Get doctor_id
                        ResultSet doctorKeys = doctorStmt.getGeneratedKeys();
                        int doctorId = -1;
                        if (doctorKeys.next()) {
                            doctorId = doctorKeys.getInt(1);
                        }

                        // Insert availability if valid
                        if (doctorId != -1 && availabilityStr != null && !availabilityStr.isEmpty()) {
                            System.out.println("Inserting availability for doctorId=" + doctorId);
                            System.out.println("Raw availability string: " + availabilityStr);

                            if (doctorId != -1 && availabilityStr != null && !availabilityStr.trim().isEmpty()) {
                                System.out.println("Inserting availability for doctorId=" + doctorId);
                                System.out.println("Raw availability string: " + availabilityStr);

                                String[] entries = availabilityStr.split(",");
                                String availSql = "INSERT INTO doctor_availability (doctor_id, day_of_week, start_time, end_time) VALUES (?, ?, ?, ?)";
                                PreparedStatement availStmt = conn.prepareStatement(availSql);

                                for (String entry : entries) {
                                    // Expecting format: Day:HH:mm:ss-HH:mm:ss or HH:mm-HH:mm
                                    if (!entry.contains(":") || !entry.contains("-")) {
                                        System.out.println("Skipping malformed entry: " + entry);
                                        continue;
                                    }

                                    String[] parts = entry.split(":", 2);
                                    if (parts.length < 2) continue;

                                    String day = parts[0].trim();
                                    String timePart = parts[1].trim();

                                    String[] times = timePart.split("-");
                                    if (times.length != 2) {
                                        System.out.println("Skipping malformed time for day: " + day + " value: " + timePart);
                                        continue;
                                    }

                                    String from = times[0].trim();
                                    String to = times[1].trim();

                                    if (from.isEmpty() || to.isEmpty()) {
                                        System.out.println("Skipping empty time for day: " + day);
                                        continue;
                                    }

                                    if (from.length() == 5) from += ":00";
                                    if (to.length() == 5) to += ":00";

                                    try {
                                        Time fromTime = Time.valueOf(from);
                                        Time toTime = Time.valueOf(to);

                                        availStmt.setInt(1, doctorId);
                                        availStmt.setString(2, day);
                                        availStmt.setTime(3, fromTime);
                                        availStmt.setTime(4, toTime);
                                        availStmt.addBatch();

                                        System.out.println(">> Inserted availability: " + day + " " + fromTime + " to " + toTime);
                                    } catch (IllegalArgumentException | SQLException e) {
                                        System.out.println(">> Skipped invalid time: " + from + " - " + to + " for " + day);
                                        e.printStackTrace();
                                    }
                                }

                                availStmt.executeBatch();
                            }

                        }
                    }

                    conn.commit();
                    response.sendRedirect("login.jsp");

                } else {
                    conn.rollback();
                    out.println("<h3>Registration failed. Please try again.</h3>");
                }

            } catch (Exception e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
                conn.close();
            }

        } catch (Exception e) {
            out.println("<h3>Error: " + e.getMessage() + "</h3>");
            e.printStackTrace(out);
        }
    }
}
