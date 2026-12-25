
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
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/campus-drive/feed")
public class CampusFeedServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("studentId") == null) {
            response.sendRedirect(
                request.getContextPath() + "/index.html"
            );
            return;
        }

        int studentId =
            ((Number) session.getAttribute("studentId")).intValue();

        List<Map<String, Object>> posts = new ArrayList<>();
        List<Map<String, Object>> students = new ArrayList<>();

        try (Connection con = DBConnection.getConnection()) {

            // LOAD POSTS FROM ALL STUDENTS
            String postSql = """
                SELECT
                    p.id,
                    p.student_id,
                    p.content,
                    p.image_path,
                    p.created_at,
                    s.name,
                    s.email,
                    sp.profile_photo
                FROM student_posts p
                JOIN students s
                    ON p.student_id = s.id
                LEFT JOIN student_profiles sp
                    ON p.student_id = sp.student_id
                ORDER BY p.created_at DESC
                LIMIT 100
                """;

            try (PreparedStatement ps =
                    con.prepareStatement(postSql);
                 ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> post = new HashMap<>();

                    post.put("id", rs.getInt("id"));
                    post.put("studentId", rs.getInt("student_id"));
                    post.put("name", rs.getString("name"));
                    post.put("email", rs.getString("email"));
                    post.put("content", rs.getString("content"));
                    post.put("image", rs.getString("image_path"));
                    post.put("profilePhoto",
                            rs.getString("profile_photo"));
                    post.put("createdAt",
                            rs.getTimestamp("created_at"));

                    posts.add(post);
                }
            }

            // LOAD OTHER STUDENTS FOR PEOPLE YOU MAY KNOW
            String studentSql = """
                SELECT
                    s.id,
                    s.name,
                    s.email,
                    sp.profile_photo,
                    sp.bio,
                    sp.skills
                FROM students s
                LEFT JOIN student_profiles sp
                    ON s.id = sp.student_id
                WHERE s.id != ?
                AND NOT EXISTS (
                    SELECT 1
                    FROM student_connections sc
                    WHERE
                        (sc.requester_id = ? AND sc.receiver_id = s.id)
                        OR
                        (sc.requester_id = s.id AND sc.receiver_id = ?)
                )
                ORDER BY s.name ASC
                LIMIT 20
                """;

            try (PreparedStatement ps =
                    con.prepareStatement(studentSql)) {

                ps.setInt(1, studentId);
                ps.setInt(2, studentId);
                ps.setInt(3, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> student =
                                new HashMap<>();

                        student.put("id", rs.getInt("id"));
                        student.put("name", rs.getString("name"));
                        student.put("email", rs.getString("email"));
                        student.put("profilePhoto",
                                rs.getString("profile_photo"));
                        student.put("bio", rs.getString("bio"));
                        student.put("skills", rs.getString("skills"));

                        students.add(student);
                    }
                }
            }

            request.setAttribute("posts", posts);
            request.setAttribute("suggestedStudents", students);
            request.setAttribute("loggedInStudentId", studentId);

            request.getRequestDispatcher(
                "/campus-drive/campus-feed.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            throw new ServletException(
                "Unable to load campus feed.", e
            );
        }
    }
}

