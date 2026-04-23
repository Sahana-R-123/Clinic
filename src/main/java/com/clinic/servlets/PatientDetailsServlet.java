package com.clinic.servlets;

import java.io.IOException;
import java.sql.*;
import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;

@WebServlet("/patient-details")
public class PatientDetailsServlet extends HttpServlet {
    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASS = "Mysql@123";

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Integer patientId = (Integer) request.getSession().getAttribute("userId");

        if (patientId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try (
            Connection conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS);
        ) {
            // Fetch patient details
            PreparedStatement stmt1 = conn.prepareStatement("SELECT * FROM patients WHERE id = ?");
            stmt1.setInt(1, patientId);
            ResultSet rs1 = stmt1.executeQuery();
            if (rs1.next()) {
                request.setAttribute("name", rs1.getString("name"));
                request.setAttribute("age", rs1.getInt("age"));
                request.setAttribute("height", rs1.getDouble("height"));
                request.setAttribute("weight", rs1.getDouble("weight"));
                request.setAttribute("email", rs1.getString("email"));
                request.setAttribute("phone", rs1.getString("phone"));
            }

            // Fetch medical history
            PreparedStatement stmt2 = conn.prepareStatement("SELECT * FROM medical_history WHERE patient_id = ?");
            stmt2.setInt(1, patientId);
            ResultSet rs2 = stmt2.executeQuery();

            List<Map<String, String>> historyList = new ArrayList<>();
            while (rs2.next()) {
                Map<String, String> history = new HashMap<>();
                history.put("id", rs2.getString("id"));
                history.put("condition", rs2.getString("medical_condition"));
                history.put("description", rs2.getString("description"));
                historyList.add(history);
            }

            request.setAttribute("historyList", historyList);

        } catch (Exception e) {
            e.printStackTrace();
        }

        RequestDispatcher dispatcher = request.getRequestDispatcher("patientDetails.jsp");
        dispatcher.forward(request, response);
    }
}
