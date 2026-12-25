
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

@WebServlet("/admin-delete-event")
public class AdminDeleteEventServlet extends HttpServlet {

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

        try {
            int id = Integer.parseInt(request.getParameter("id"));

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(
                     "DELETE FROM events WHERE id = ?")) {

                ps.setInt(1, id);
                ps.executeUpdate();
            }

            response.sendRedirect("admin-view-events");

        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid event ID.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(500, "Unable to delete event.");
        }
    }
}

