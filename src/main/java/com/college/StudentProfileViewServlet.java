
package com.college;

import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/campus-drive/student-profile")
public class StudentProfileViewServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        int me = ((Number) session.getAttribute("studentId")).intValue();

        try {
            int other = Integer.parseInt(request.getParameter("id"));

            if (other <= 0 || other == me) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            try (Connection con = DBConnection.getConnection()) {

                String sql = """
                    SELECT s.id, s.name, s.email,
                           p.bio, p.profile_photo, p.cover_photo,
                           p.skills, p.interests
                    FROM students s
                    LEFT JOIN student_profiles p ON p.student_id=s.id
                    WHERE s.id=?
                    """;

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, other);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            response.sendError(HttpServletResponse.SC_NOT_FOUND);
                            return;
                        }

                        request.setAttribute("studentId", rs.getInt("id"));
                        request.setAttribute("studentName", rs.getString("name"));
                        request.setAttribute("bio", rs.getString("bio"));
                        request.setAttribute("profilePhoto", rs.getString("profile_photo"));
                        request.setAttribute("coverPhoto", rs.getString("cover_photo"));

                        boolean connected = false;

                        String check = """
                            SELECT id FROM student_connections
                            WHERE ((requester_id=? AND receiver_id=?)
                                OR (requester_id=? AND receiver_id=?))
                              AND status='accepted'
                            LIMIT 1
                            """;

                        try (PreparedStatement cp = con.prepareStatement(check)) {
                            cp.setInt(1, me);
                            cp.setInt(2, other);
                            cp.setInt(3, other);
                            cp.setInt(4, me);

                            try (ResultSet cr = cp.executeQuery()) {
                                connected = cr.next();
                            }
                        }

                        request.setAttribute("connected", connected);

                        if (connected) {
                            request.setAttribute("studentEmail", rs.getString("email"));
                            request.setAttribute("skills", rs.getString("skills"));
                            request.setAttribute("interests", rs.getString("interests"));
                        }
                    }
                }

               // Fetch posts belonging to the profile being viewed
List<Map<String, Object>> posts = new ArrayList<>();

String postSql = """
    SELECT id, content, image_path, created_at
    FROM student_posts
    WHERE student_id = ?
    ORDER BY created_at DESC
    """;

try (PreparedStatement postPs = con.prepareStatement(postSql)) {

    postPs.setInt(1, other);

    try (ResultSet postRs = postPs.executeQuery()) {

        while (postRs.next()) {

            Map<String, Object> post = new HashMap<>();

            post.put("id", postRs.getInt("id"));
            post.put("content", postRs.getString("content"));
            post.put("image_path", postRs.getString("image_path"));
            post.put("created_at", postRs.getTimestamp("created_at"));

            posts.add(post);
        }
    }
}

request.setAttribute("posts", posts);
request.setAttribute("postCount", posts.size());

request.getRequestDispatcher(
        "/campus-drive/student-profile.jsp"
).forward(request, response);
            }

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        } catch (Exception e) {
            throw new ServletException("Unable to view student profile.", e);
        }
    }
}
