
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/register-event")
public class RegisterEventServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect("login");
            return;
        }

        String eventId = request.getParameter("eventId");

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        out.println("<html><body style='font-family:Arial;text-align:center;padding:50px'>");
        out.println("<h1>Confirm Event Registration</h1>");
        out.println("<form method='post' action='register-event'>");
        out.println("<input type='hidden' name='eventId' value='" + eventId + "'>");
        out.println("<button type='submit'>Confirm Registration</button>");
        out.println("</form></body></html>");
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect("login");
            return;
        }

        try {
            int studentId = (Integer) session.getAttribute("studentId");
            int eventId = Integer.parseInt(request.getParameter("eventId"));

            String sql = "INSERT INTO registrations (student_id, event_id, registration_date) VALUES (?, ?, CURDATE())";

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, studentId);
                ps.setInt(2, eventId);
                ps.executeUpdate();

                response.setContentType("text/html;charset=UTF-8");
                response.getWriter().println(
                    "<h1>Registration Successful!</h1>" +
                    "<a href='view-events'>Back to Events</a>"
                );
            }

        } catch (java.sql.SQLIntegrityConstraintViolationException e) {
            response.getWriter().println(
                "<h1>You have already registered for this event!</h1>" +
                "<a href='view-events'>Back to Events</a>"
            );

        } catch (Exception e) {
            throw new ServletException("Registration failed.", e);
        }
    }
}

