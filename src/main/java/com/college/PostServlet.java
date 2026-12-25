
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
import java.util.UUID;

@WebServlet("/campus-drive/posts")
@MultipartConfig(
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class PostServlet extends HttpServlet {

    private static final Path UPLOAD_DIRECTORY =
            Paths.get("C:\\CampusDriveUploads").toAbsolutePath().normalize();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        int studentId =
                ((Number) session.getAttribute("studentId")).intValue();

        String content = request.getParameter("content");

        if (content == null) {
            content = "";
        }

        content = content.trim();

        Path savedImage = null;

        try {
            Part imagePart = request.getPart("postImage");

            if (content.isEmpty() &&
                    (imagePart == null || imagePart.getSize() == 0)) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Please write something or upload an image."
                );
                return;
            }

            savedImage = savePostImage(imagePart);

            String imagePath = savedImage == null
                    ? null
                    : request.getContextPath()
                        + "/uploads/posts/"
                        + savedImage.getFileName();

            String sql = """
                INSERT INTO student_posts
                (student_id, content, image_path)
                VALUES (?, ?, ?)
                """;

            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, studentId);
                ps.setString(2, content);
                ps.setString(3, imagePath);

                ps.executeUpdate();
            }

            response.sendRedirect(
                request.getContextPath() + "/campus-drive/profile"
            );

        } catch (Exception e) {

            // Remove a newly saved image if creating its database record fails.
            if (savedImage != null) {
                try {
                    Files.deleteIfExists(savedImage);
                } catch (IOException cleanupError) {
                    e.addSuppressed(cleanupError);
                }
            }

            throw new ServletException("Unable to create post.", e);
        }
    }

    private Path savePostImage(Part part) throws IOException, ServletException {

        if (part == null || part.getSize() == 0) {
            return null;
        }

        if (part.getSize() > 5L * 1024 * 1024) {
            throw new ServletException("Post image must not exceed 5 MB.");
        }

        String contentType = part.getContentType();

        String extension;

        if ("image/jpeg".equalsIgnoreCase(contentType)) {
            extension = ".jpg";
        } else if ("image/png".equalsIgnoreCase(contentType)) {
            extension = ".png";
        } else if ("image/webp".equalsIgnoreCase(contentType)) {
            extension = ".webp";
        } else if ("image/gif".equalsIgnoreCase(contentType)) {
            extension = ".gif";
        } else {
            throw new ServletException(
                "Only JPG, PNG, WEBP and GIF images are allowed."
            );
        }

        Path uploadFolder = UPLOAD_DIRECTORY.resolve("posts");

        Files.createDirectories(uploadFolder);

        String fileName = UUID.randomUUID() + extension;
        Path destination = uploadFolder.resolve(fileName).normalize();

        if (!destination.startsWith(uploadFolder)) {
            throw new ServletException("Invalid upload destination.");
        }

        try (InputStream input = part.getInputStream()) {
            Files.copy(input, destination);
        }

        return destination;
    }
}
