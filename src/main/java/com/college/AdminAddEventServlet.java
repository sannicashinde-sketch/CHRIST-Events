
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
import java.sql.Date;

@WebServlet("/admin-add-event")
public class AdminAddEventServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("adminUsername") == null) {

            response.sendRedirect("admin-login.jsp");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String eventName = request.getParameter("event_name");
        String description = request.getParameter("description");
        String eventDate = request.getParameter("event_date");
        String image = request.getParameter("image");

        if (eventName == null || eventName.trim().isEmpty()
                || eventDate == null || eventDate.isEmpty()) {

            response.sendRedirect(
                "admin-manage-events.jsp?error=invalid"
            );
            return;
        }

        String sql = "INSERT INTO events " +
                     "(event_name, description, event_date, image) " +
                     "VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, eventName.trim());
            ps.setString(2, description);
            ps.setDate(3, Date.valueOf(eventDate));

            if (image == null || image.trim().isEmpty()) {
                ps.setNull(4, java.sql.Types.VARCHAR);
            } else {
                ps.setString(4, image.trim());
            }

            ps.executeUpdate();

            response.sendRedirect("admin-view-events");
        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                "admin-manage-events.jsp?error=database"
            );
        }
    }
}
