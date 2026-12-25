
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

@WebServlet("/campus-drive/search-students")
public class StudentSearchServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int currentStudentId =
                ((Number) session.getAttribute("studentId")).intValue();

        String search = request.getParameter("q");

        if (search == null) {
            search = "";
        }

        search = search.trim();

        String sql = """
            SELECT
                s.id,
                s.name,
                p.bio,
                p.profile_photo,

                (
                    SELECT
                        CASE
                            WHEN c.status = 'accepted'
                                THEN 'accepted'
                            WHEN c.status = 'pending'
                                 AND c.requester_id = ?
                                THEN 'outgoing'
                            WHEN c.status = 'pending'
                                 AND c.receiver_id = ?
                                THEN 'incoming'
                            ELSE 'none'
                        END
                    FROM student_connections c
                    WHERE
                        (c.requester_id = s.id
                         AND c.receiver_id = ?)
                        OR
                        (c.requester_id = ?
                         AND c.receiver_id = s.id)
                    ORDER BY
                        CASE
                            WHEN c.status = 'accepted' THEN 1
                            WHEN c.status = 'pending' THEN 2
                            ELSE 3
                        END
                    LIMIT 1
                ) AS connection_state

            FROM students s

            LEFT JOIN student_profiles p
                ON s.id = p.student_id

            WHERE s.id <> ?
              AND (
                    s.name LIKE ?
                    OR CAST(s.id AS CHAR) LIKE ?
                  )

            ORDER BY s.name
            LIMIT 30
            """;

        response.setContentType("text/html;charset=UTF-8");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, currentStudentId);
            ps.setInt(2, currentStudentId);
            ps.setInt(3, currentStudentId);
            ps.setInt(4, currentStudentId);
            ps.setInt(5, currentStudentId);
            ps.setString(6, "%" + search + "%");
            ps.setString(7, "%" + search + "%");

            try (ResultSet rs = ps.executeQuery()) {

                StringBuilder html = new StringBuilder();

                while (rs.next()) {

                    int studentId = rs.getInt("id");

                    String name = rs.getString("name");
                    String bio = rs.getString("bio");
                    String photo = rs.getString("profile_photo");
                    String state = rs.getString("connection_state");

                    if (state == null) {
                        state = "none";
                    }

                    html.append("<div class='student-result' ")
                        .append("data-student-id='")
                        .append(studentId)
                        .append("' ")
                        .append("data-connection-state='")
                        .append(escape(state))
                        .append("'>");

                    // Profile photo
                    html.append("<img class='student-search-photo' src='");

                    if (photo != null && !photo.isBlank()) {
                        html.append(escape(photo));
                    } else {
                        html.append(request.getContextPath())
                            .append("/images/default-profile.png");
                    }

                    html.append("' alt='Profile photo'>");

                    // Student name
                    html.append("<h3>")
                        .append(escape(name))
                        .append("</h3>");

                    // Student ID
                    html.append("<p>Student ID: ")
                        .append(studentId)
                        .append("</p>");

                    // Bio
                    if (bio != null && !bio.isBlank()) {
                        html.append("<p>")
                            .append(escape(bio))
                            .append("</p>");
                    }

                    // Connection status
                    html.append("<p class='connection-status'>");

                    switch (state) {
                        case "accepted":
                            html.append("Connected");
                            break;

                        case "outgoing":
                            html.append("Request Sent");
                            break;

                        case "incoming":
                            html.append("Request Received");
                            break;

                        default:
                            html.append("Not Connected");
                            break;
                    }

                    html.append("</p>");

                    html.append("</div>");
                }

                if (html.length() == 0) {
                    html.append("<p>No students found.</p>");
                }

                response.getWriter().write(html.toString());
            }

        } catch (Exception e) {
            throw new ServletException("Student search failed.", e);
        }
    }

    private String escape(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
}

