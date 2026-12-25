
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/campus-drive/profile")
@MultipartConfig(
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 11 * 1024 * 1024
)
public class ProfileServlet extends HttpServlet {

    private static final Path UPLOAD_DIRECTORY =
            Paths.get("C:\\CampusDriveUploads").toAbsolutePath().normalize();

    private int getStudentId(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            return -1;
        }

        return ((Number) session.getAttribute("studentId")).intValue();
    }

    private void ensureProfile(Connection con, int studentId)
            throws SQLException {

        String sql = """
            INSERT IGNORE INTO student_profiles
            (student_id, bio, skills, interests)
            VALUES (?, '', '', '')
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.executeUpdate();
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        int studentId = getStudentId(request);

        if (studentId == -1) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            ensureProfile(con, studentId);

            String sql = """
                SELECT s.name, s.email,
                       p.bio, p.profile_photo, p.cover_photo,
                       p.skills, p.interests
                FROM students s
                LEFT JOIN student_profiles p
                ON s.id = p.student_id
                WHERE s.id = ?
                """;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        request.setAttribute("studentName", rs.getString("name"));
                        request.setAttribute("studentEmail", rs.getString("email"));
                        request.setAttribute("bio", rs.getString("bio"));
                        request.setAttribute("profilePhoto", rs.getString("profile_photo"));
                        request.setAttribute("coverPhoto", rs.getString("cover_photo"));
                        request.setAttribute("skills", rs.getString("skills"));
                        request.setAttribute("interests", rs.getString("interests"));
                    }
                }
            }

            // Post count
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM student_posts WHERE student_id = ?")) {

                ps.setInt(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        request.setAttribute("postCount", rs.getInt(1));
                    }
                }
            }

            // Accepted connections count
            String connectionSql = """
                SELECT COUNT(*)
                FROM student_connections
                WHERE status = 'accepted'
                AND (requester_id = ? OR receiver_id = ?)
                """;

            try (PreparedStatement ps = con.prepareStatement(connectionSql)) {

                ps.setInt(1, studentId);
                ps.setInt(2, studentId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        request.setAttribute("connectionCount", rs.getInt(1));
                    }
                }
            }

            // Load student's posts
            List<Map<String, Object>> posts = new ArrayList<>();

            String postSql = """
                SELECT id, content, image_path, created_at
                FROM student_posts
                WHERE student_id = ?
                ORDER BY created_at DESC
                """;

            try (PreparedStatement ps = con.prepareStatement(postSql)) {

                ps.setInt(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        Map<String, Object> post = new HashMap<>();

                        post.put("id", rs.getInt("id"));
                        post.put("content", rs.getString("content"));
                        post.put("image_path", rs.getString("image_path"));
                        post.put("created_at", rs.getTimestamp("created_at"));

                        posts.add(post);
                    }
                }
            }

            request.setAttribute("posts", posts);

            // Count skills
            String skills = (String) request.getAttribute("skills");
            int skillCount = 0;

            if (skills != null && !skills.trim().isEmpty()) {

                skillCount = (int) Arrays.stream(skills.split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .count();
            }

            request.setAttribute("skillCount", skillCount);

            request.getRequestDispatcher(
                    "/campus-drive/my-profile.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load student profile.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        int studentId = getStudentId(request);

        if (studentId == -1) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        String bio = request.getParameter("bio");
        String skills = request.getParameter("skills");
        String interests = request.getParameter("interests");

        try (Connection con = DBConnection.getConnection()) {

            ensureProfile(con, studentId);

            String oldPhoto = null;
            String oldCover = null;

            String selectSql = """
                SELECT profile_photo, cover_photo
                FROM student_profiles
                WHERE student_id = ?
                """;

            try (PreparedStatement ps = con.prepareStatement(selectSql)) {

                ps.setInt(1, studentId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        oldPhoto = rs.getString("profile_photo");
                        oldCover = rs.getString("cover_photo");
                    }
                }
            }

            String profilePhoto = saveUpload(
                    request.getPart("profilePhoto"),
                    oldPhoto,
                    "profiles"
            );

            String coverPhoto = saveUpload(
                    request.getPart("coverPhoto"),
                    oldCover,
                    "covers"
            );

            String updateSql = """
                UPDATE student_profiles
                SET bio = ?, skills = ?, interests = ?,
                    profile_photo = ?, cover_photo = ?
                WHERE student_id = ?
                """;

            try (PreparedStatement ps = con.prepareStatement(updateSql)) {

                ps.setString(1, bio);
                ps.setString(2, skills);
                ps.setString(3, interests);
                ps.setString(4, profilePhoto);
                ps.setString(5, coverPhoto);
                ps.setInt(6, studentId);

                ps.executeUpdate();
            }

            response.sendRedirect(
                    request.getContextPath() + "/campus-drive/profile"
            );

        } catch (Exception e) {
            throw new ServletException("Unable to update student profile.", e);
        }
    }

    private String saveUpload(Part part,
                              String oldPath,
                              String folder)
            throws IOException, ServletException {

        if (part == null || part.getSize() == 0) {
            return oldPath;
        }

        if (part.getSize() > 5L * 1024 * 1024) {
            throw new ServletException("Image must not exceed 5 MB.");
        }

        String contentType = part.getContentType();

        String extension;

        if ("image/jpeg".equalsIgnoreCase(contentType)) {
            extension = ".jpg";
        } else if ("image/png".equalsIgnoreCase(contentType)) {
            extension = ".png";
        } else if ("image/gif".equalsIgnoreCase(contentType)) {
            extension = ".gif";
        } else if ("image/webp".equalsIgnoreCase(contentType)) {
            extension = ".webp";
        } else {
            throw new ServletException(
                    "Only JPG, PNG, GIF and WEBP images are allowed."
            );
        }

        if (!"profiles".equals(folder) && !"covers".equals(folder)) {
            throw new ServletException("Invalid image folder.");
        }

        Path uploadFolder = UPLOAD_DIRECTORY.resolve(folder);

        Files.createDirectories(uploadFolder);

        String fileName = UUID.randomUUID() + extension;

        Path destination = uploadFolder.resolve(fileName).normalize();

        if (!destination.startsWith(uploadFolder)) {
            throw new ServletException("Invalid upload destination.");
        }

        try (InputStream input = part.getInputStream()) {
            Files.copy(input, destination);
        }

        return getServletContext().getContextPath()
                + "/uploads/" + folder + "/" + fileName;
    }
}
