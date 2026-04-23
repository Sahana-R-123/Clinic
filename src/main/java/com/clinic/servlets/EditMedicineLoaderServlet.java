package com.clinic.servlets;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;

@WebServlet("/EditMedicineLoaderServlet") 
public class EditMedicineLoaderServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.trim().isEmpty()) {
            response.setContentType("text/html");
            PrintWriter out = response.getWriter();
            out.println("<h3>Error: Missing or invalid medicine ID.</h3>");
            return;
        }

        try {
            int id = Integer.parseInt(idParam);

            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/clinic", "root", "Mysql@123");

            PreparedStatement pst = con.prepareStatement("SELECT * FROM medicines WHERE id = ?");
            pst.setInt(1, id);
            ResultSet rs = pst.executeQuery();

            if (rs.next()) {
                request.setAttribute("id", rs.getInt("id"));
                request.setAttribute("name", rs.getString("name"));
                request.setAttribute("type", rs.getString("type"));
                request.setAttribute("dosage", rs.getString("dosage"));
                request.setAttribute("cost", rs.getDouble("cost_per_unit"));

                RequestDispatcher rd = request.getRequestDispatcher("editMedicine.jsp");
                rd.forward(request, response);
            } else {
                response.sendRedirect("manageMedicines.jsp");
            }

            con.close();

        } catch (NumberFormatException e) {
            response.setContentType("text/html");
            PrintWriter out = response.getWriter();
            out.println("<h3>Error: Invalid medicine ID format.</h3>");
        } catch (Exception e) {
            response.setContentType("text/html");
            PrintWriter out = response.getWriter();
            out.println("<h3>Error: " + e.getMessage() + "</h3>");
        }
    }
}
