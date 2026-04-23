package com.clinic.servlets;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/EditPatientServlet")
public class EditPatientServlet extends HttpServlet {

    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/clinic";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASS = "Mysql@123"; // Replace with your DB password

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.sendRedirect("EditPatientLoaderServlet");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Integer patientId = (session != null) ? (Integer) session.getAttribute("userId") : null;

        if (patientId == null) {
            res.sendRedirect("login.jsp");
            return;
        }

        String name = req.getParameter("name");
        int age = Integer.parseInt(req.getParameter("age"));
        double height = Double.parseDouble(req.getParameter("height"));
        double weight = Double.parseDouble(req.getParameter("weight"));
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");

        String[] historyIds = req.getParameterValues("historyId");
        String[] conditions = req.getParameterValues("condition");
        String[] descriptions = req.getParameterValues("description");
        String[] deleteIds = req.getParameterValues("deleteHistoryId");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            try (Connection conn = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASS)) {
                conn.setAutoCommit(false);

                // ✅ Check if patient already exists
                boolean patientExists = false;
                try (PreparedStatement checkStmt = conn.prepareStatement("SELECT id FROM patients WHERE id = ?")) {
                    checkStmt.setInt(1, patientId);
                    ResultSet rs = checkStmt.executeQuery();
                    patientExists = rs.next();
                }

                if (patientExists) {
                    // ✅ Update patient
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE patients SET name=?, age=?, height=?, weight=?, email=?, phone=? WHERE id=?")) {
                        ps.setString(1, name);
                        ps.setInt(2, age);
                        ps.setDouble(3, height);
                        ps.setDouble(4, weight);
                        ps.setString(5, email);
                        ps.setString(6, phone);
                        ps.setInt(7, patientId);
                        ps.executeUpdate();
                    }
                } else {
                    // ✅ Insert new patient
                    try (PreparedStatement ps = conn.prepareStatement(
                            "INSERT INTO patients (id, name, age, height, weight, email, phone) VALUES (?, ?, ?, ?, ?, ?, ?)")) {
                        ps.setInt(1, patientId);
                        ps.setString(2, name);
                        ps.setInt(3, age);
                        ps.setDouble(4, height);
                        ps.setDouble(5, weight);
                        ps.setString(6, email);
                        ps.setString(7, phone);
                        ps.executeUpdate();
                    }
                }

                // ✅ Handle deleted medical history
                if (deleteIds != null) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "DELETE FROM medical_history WHERE id = ? AND patient_id = ?")) {
                        for (String delId : deleteIds) {
                            ps.setInt(1, Integer.parseInt(delId));
                            ps.setInt(2, patientId);
                            ps.executeUpdate();
                        }
                    }
                }

                // ✅ Handle updated or new medical history
                if (conditions != null) {
                    for (int i = 0; i < conditions.length; i++) {
                        String cond = conditions[i].trim();
                        String desc = descriptions[i].trim();
                        String hid = (historyIds != null && historyIds.length > i) ? historyIds[i] : "";

                        if (!cond.isEmpty()) {
                            if (!hid.isEmpty()) {
                                // Update existing
                                try (PreparedStatement ps = conn.prepareStatement(
                                        "UPDATE medical_history SET medical_condition=?, description=? WHERE id=? AND patient_id=?")) {
                                    ps.setString(1, cond);
                                    ps.setString(2, desc);
                                    ps.setInt(3, Integer.parseInt(hid));
                                    ps.setInt(4, patientId);
                                    ps.executeUpdate();
                                }
                            } else {
                                // Insert new
                                try (PreparedStatement ps = conn.prepareStatement(
                                        "INSERT INTO medical_history (patient_id, medical_condition, description) VALUES (?, ?, ?)")) {
                                    ps.setInt(1, patientId);
                                    ps.setString(2, cond);
                                    ps.setString(3, desc);
                                    ps.executeUpdate();
                                }
                            }
                        }
                    }
                }

                conn.commit();

                // ✅ Reload updated patient and history details
                try (
                        PreparedStatement patientStmt = conn.prepareStatement("SELECT * FROM patients WHERE id = ?");
                        PreparedStatement historyStmt = conn.prepareStatement("SELECT * FROM medical_history WHERE patient_id = ?")
                ) {
                    patientStmt.setInt(1, patientId);
                    ResultSet patientRs = patientStmt.executeQuery();
                    if (patientRs.next()) {
                        req.setAttribute("name", patientRs.getString("name"));
                        req.setAttribute("age", patientRs.getInt("age"));
                        req.setAttribute("height", patientRs.getDouble("height"));
                        req.setAttribute("weight", patientRs.getDouble("weight"));
                        req.setAttribute("email", patientRs.getString("email"));
                        req.setAttribute("phone", patientRs.getString("phone"));
                        req.setAttribute("patientId", patientId);
                    }

                    historyStmt.setInt(1, patientId);
                    ResultSet historyRs = historyStmt.executeQuery();
                    List<Map<String, String>> historyList = new ArrayList<>();
                    while (historyRs.next()) {
                        Map<String, String> entry = new HashMap<>();
                        entry.put("id", String.valueOf(historyRs.getInt("id")));
                        entry.put("condition", historyRs.getString("medical_condition"));
                        entry.put("description", historyRs.getString("description"));
                        historyList.add(entry);
                    }

                    req.setAttribute("historyList", historyList);
                }

                // ✅ Forward to updated view
                RequestDispatcher dispatcher = req.getRequestDispatcher("patientDetails.jsp");
                dispatcher.forward(req, res);

            } catch (SQLException e) {
                e.printStackTrace();
                res.getWriter().println("<h3>Database Error: " + e.getMessage() + "</h3>");
            }

        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().println("<h3>Error loading JDBC Driver: " + e.getMessage() + "</h3>");
        }
    }
}
