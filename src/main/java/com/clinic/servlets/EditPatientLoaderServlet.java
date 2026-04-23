package com.clinic.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/EditPatientLoaderServlet")
public class EditPatientLoaderServlet extends HttpServlet {

    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASS = "Mysql@123";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Integer patientId = (session != null) ? (Integer) session.getAttribute("userId") : null;

        if (patientId == null) {
            res.sendRedirect("login.jsp");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS)) {

                // Fetch patient details
                try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM patients WHERE id = ?")) {
                    ps.setInt(1, patientId);
                    ResultSet rs = ps.executeQuery();

                    if (rs.next()) {
                        req.setAttribute("patientId", patientId);
                        req.setAttribute("name", rs.getString("name"));
                        req.setAttribute("age", rs.getInt("age"));
                        req.setAttribute("height", rs.getDouble("height"));
                        req.setAttribute("weight", rs.getDouble("weight"));
                        req.setAttribute("email", rs.getString("email"));
                        req.setAttribute("phone", rs.getString("phone"));
                    }
                }

                // Fetch medical history
                List<Map<String, String>> historyList = new ArrayList<>();
                try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM medical_history WHERE patient_id = ?")) {
                    ps.setInt(1, patientId);
                    ResultSet rs = ps.executeQuery();
                    while (rs.next()) {
                        Map<String, String> entry = new HashMap<>();
                        entry.put("id", String.valueOf(rs.getInt("id")));
                        entry.put("condition", rs.getString("medical_condition"));
                        entry.put("description", rs.getString("description"));
                        historyList.add(entry);
                    }
                }
                req.setAttribute("historyList", historyList);

                // Forward to JSP
                RequestDispatcher dispatcher = req.getRequestDispatcher("editPatientDetails.jsp");
                dispatcher.forward(req, res);

            } catch (SQLException e) {
                e.printStackTrace();
                res.getWriter().println("<h3>Error fetching data: " + e.getMessage() + "</h3>");
            }
        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().println("<h3>Driver error: " + e.getMessage() + "</h3>");
        }
    }

    // OPTIONAL: Avoid HTTP 405 error if POST is accidentally triggered
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        // Redirect or reuse GET logic if needed
        doGet(req, res); // this line avoids 405 error
    }
}
