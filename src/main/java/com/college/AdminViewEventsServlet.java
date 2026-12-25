
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin-view-events")
public class AdminViewEventsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("adminUsername") == null) {
            response.sendRedirect("admin-login.jsp");
            return;
        }

        List<Event> events = new ArrayList<>();

        String sql = "SELECT id, event_name, description, " +
                     "event_date, image FROM events ORDER BY id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Event event = new Event();

                event.id = rs.getInt("id");
                event.name = rs.getString("event_name");
                event.description = rs.getString("description");
                event.date = rs.getDate("event_date");
                event.image = rs.getString("image");

                events.add(event);
            }

            request.setAttribute("events", events);

            request.getRequestDispatcher(
                "admin-manage-events.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(
                HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "Unable to load events."
            );
        }
    }

    public static class Event {
        public int id;
        public String name;
        public String description;
        public java.sql.Date date;
        public String image;
    }
}

