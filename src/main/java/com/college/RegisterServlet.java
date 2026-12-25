
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");

        PrintWriter out = response.getWriter();

        out.println("<html><head><title>Student Registration</title></head>");
        out.println("<body>");
        out.println("<h2>Student Registration</h2>");
        out.println("<form method='post' action='" +
                request.getContextPath() + "/register'>");

        out.println("<input type='text' name='name' placeholder='Full Name' required><br>");
        out.println("<input type='email' name='email' placeholder='Email Address' required><br>");
        out.println("<input type='password' name='password' placeholder='Password' required><br>");
        out.println("<button type='submit'>Register</button>");

        out.println("</form></body></html>");
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        response.setContentType("application/json;charset=UTF-8");

        PrintWriter out = response.getWriter();

        if (name == null || email == null || password == null ||
                name.trim().isEmpty() ||
                email.trim().isEmpty() ||
                password.isEmpty()) {

            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.println("{\"message\":\"Please fill all fields.\"}");
            return;
        }

        String sql = "INSERT INTO students (name, email, password) VALUES (?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name.trim());
            ps.setString(2, email.trim());
            ps.setString(3, password);

            ps.executeUpdate();

            response.setStatus(HttpServletResponse.SC_CREATED);
            out.println("{\"message\":\"Registration successful! Please sign in.\"}");

        } catch (Exception e) {

            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.println("{\"message\":\"Registration failed. Please check your details or try another email.\"}");
        }
    }
}
