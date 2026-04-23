package com.clinic.servlets;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;

@WebServlet("/UpdateMedicineServlet")
public class UpdateMedicineServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.isEmpty()) {
            response.getWriter().println("Error: Missing medicine ID.");
            return;
        }
        int id = Integer.parseInt(idStr);

        String name = request.getParameter("name");
        String type = request.getParameter("type");
        String dosage = request.getParameter("dosage");
        double cost = Double.parseDouble(request.getParameter("cost"));

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
            PreparedStatement pst = con.prepareStatement(
                "UPDATE medicines SET name=?, type=?, dosage=?, cost_per_unit=? WHERE id=?"
            );
            pst.setString(1, name);
            pst.setString(2, type);
            pst.setString(3, dosage);
            pst.setDouble(4, cost);
            pst.setInt(5, id);
            pst.executeUpdate();
            con.close();
            response.sendRedirect("manageMedicines.jsp");
        } catch (Exception e) {
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}
