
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
import java.sql.ResultSet;

@WebServlet("/my-registrations")
public class MyRegistrationsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int studentId = (Integer) session.getAttribute("studentId");

        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String sql = "SELECT e.id, e.event_name, e.description, e.event_date " +
                     "FROM events e " +
                     "JOIN registrations r ON e.id = r.event_id " +
                     "WHERE r.student_id = ? " +
                     "ORDER BY e.event_date";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);

            try (ResultSet rs = ps.executeQuery()) {

                boolean found = false;

                while (rs.next()) {
                    found = true;

                    out.println("<div class='event-info'>");
                    out.println("<h3>" + escape(rs.getString("event_name")) + "</h3>");
                    out.println("<p>" + escape(rs.getString("description")) + "</p>");
                    out.println("<p class='date'>📅 " +
                        escape(String.valueOf(rs.getDate("event_date"))) +
                        "</p>");
                    out.println("</div>");
                }

                if (!found) {
                    out.println("<p>You haven't registered for any events yet.</p>");
                }
            }

        } catch (Exception e) {
            throw new ServletException("Unable to load registrations", e);
        }
    }

    private String escape(String value) {
        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
}
