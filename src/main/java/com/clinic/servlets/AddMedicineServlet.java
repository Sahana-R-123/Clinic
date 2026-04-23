package com.clinic.servlets;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;

@WebServlet("/AddMedicineServlet")
public class AddMedicineServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        String name = request.getParameter("name");
        String type = request.getParameter("type");
        String dosage = request.getParameter("dosage");
        double cost = Double.parseDouble(request.getParameter("cost"));

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");
            PreparedStatement pst = con.prepareStatement(
                "INSERT INTO medicines (name, type, dosage, cost_per_unit) VALUES (?, ?, ?, ?)"
            );
            pst.setString(1, name);
            pst.setString(2, type);
            pst.setString(3, dosage);
            pst.setDouble(4, cost);
            pst.executeUpdate();
            con.close();
            response.sendRedirect("manageMedicines.jsp");
        } catch (Exception e) {
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}
