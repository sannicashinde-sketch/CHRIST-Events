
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
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/campus-drive/chat")
@MultipartConfig(
    maxFileSize = 5 * 1024 * 1024,
    maxRequestSize = 6 * 1024 * 1024
)
public class ChatServlet extends HttpServlet {

    private static final Path CHAT_DIRECTORY =
        Paths.get("C:\\CampusDriveUploads\\chat")
             .toAbsolutePath().normalize();

    private static final List<String> WALLPAPERS =
        Arrays.asList(
            "lavender",
            "blossom",
            "cloud",
            "stars",
            "minimal"
        );

    private int getStudentId(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("studentId") == null) {
            return -1;
        }

        return ((Number) session.getAttribute("studentId")).intValue();
    }

    private boolean areConnected(Connection con, int me, int other)
            throws Exception {

        String sql = """
            SELECT id
            FROM student_connections
            WHERE (
                (requester_id = ? AND receiver_id = ?)
                OR
                (requester_id = ? AND receiver_id = ?)
            )
            AND status = 'accepted'
            LIMIT 1
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, me);
            ps.setInt(2, other);
            ps.setInt(3, other);
            ps.setInt(4, me);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private void loadChat(HttpServletRequest request,
                          Connection con,
                          int me,
                          int other) throws Exception {

        String studentSql = """
            SELECT s.id, s.name, p.profile_photo
            FROM students s
            LEFT JOIN student_profiles p
                ON p.student_id = s.id
            WHERE s.id = ?
            """;

        try (PreparedStatement ps = con.prepareStatement(studentSql)) {

            ps.setInt(1, other);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    request.setAttribute("otherStudentId", rs.getInt("id"));
                    request.setAttribute("otherStudentName", rs.getString("name"));
                    request.setAttribute("otherStudentPhoto", rs.getString("profile_photo"));
                }
            }
        }

        List<Map<String, Object>> messages = new ArrayList<>();

        String messageSql = """
            SELECT id, sender_id, receiver_id,
                   message, image_path, sent_at
            FROM student_messages
            WHERE (sender_id = ? AND receiver_id = ?)
               OR (sender_id = ? AND receiver_id = ?)
            ORDER BY sent_at ASC, id ASC
            """;

        try (PreparedStatement ps = con.prepareStatement(messageSql)) {

            ps.setInt(1, me);
            ps.setInt(2, other);
            ps.setInt(3, other);
            ps.setInt(4, me);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    Map<String, Object> item = new HashMap<>();

                    item.put("id", rs.getInt("id"));
                    item.put("senderId", rs.getInt("sender_id"));
                    item.put("receiverId", rs.getInt("receiver_id"));
                    item.put("message", rs.getString("message"));
                    item.put("imagePath", rs.getString("image_path"));
                    item.put("sentAt", rs.getTimestamp("sent_at"));

                    messages.add(item);
                }
            }
        }

        request.setAttribute("messages", messages);

        String preferenceSql = """
            SELECT wallpaper
            FROM chat_preferences
            WHERE student_id = ? AND other_student_id = ?
            """;

        String wallpaper = "lavender";

        try (PreparedStatement ps = con.prepareStatement(preferenceSql)) {

            ps.setInt(1, me);
            ps.setInt(2, other);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String saved = rs.getString("wallpaper");

                    if (WALLPAPERS.contains(saved)) {
                        wallpaper = saved;
                    }
                }
            }
        }

        request.setAttribute("wallpaper", wallpaper);
        request.setAttribute("wallpapers", WALLPAPERS);
        request.setAttribute("myStudentId", me);
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        int me = getStudentId(request);

        if (me == -1) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        int other;

        try {
            other = Integer.parseInt(request.getParameter("with"));
        } catch (Exception e) {
            response.sendRedirect(
                request.getContextPath() + "/campus-drive/connections"
            );
            return;
        }

        if (other <= 0 || other == me) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if (!areConnected(con, me, other)) {
                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Chat is available only between accepted connections."
                );
                return;
            }

            loadChat(request, con, me, other);

            request.getRequestDispatcher(
                "/campus-drive/chat.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to open chat.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        int me = getStudentId(request);

        if (me == -1) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int other;

        try {
            other = Integer.parseInt(request.getParameter("with"));
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        if (other <= 0 || other == me) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        String action = request.getParameter("action");

        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            if (!areConnected(con, me, other)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            if ("wallpaper".equals(action)) {

                String wallpaper = request.getParameter("wallpaper");

                if (!WALLPAPERS.contains(wallpaper)) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                    return;
                }

                String sql = """
                    INSERT INTO chat_preferences
                        (student_id, other_student_id, wallpaper)
                    VALUES (?, ?, ?)
                    ON DUPLICATE KEY UPDATE wallpaper = VALUES(wallpaper)
                    """;

                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, me);
                    ps.setInt(2, other);
                    ps.setString(3, wallpaper);
                    ps.executeUpdate();
                }

                response.sendRedirect(
                    request.getContextPath()
                    + "/campus-drive/chat?with=" + other
                );

                return;
            }

            if (!"send".equals(action)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            String message = request.getParameter("message");

            if (message == null) {
                message = "";
            }

            message = message.trim();

            Part imagePart = request.getPart("chatImage");

            boolean hasImage =
                imagePart != null && imagePart.getSize() > 0;

            if (message.isEmpty() && !hasImage) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Write a message or select a photo."
                );
                return;
            }

            if (message.length() > 10000) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Message is too long."
                );
                return;
            }

            Path savedImage = null;

            try {

                savedImage = saveChatImage(imagePart);

                String imagePath = savedImage == null
                    ? null
                    : request.getContextPath()
                        + "/uploads/chat/"
                        + savedImage.getFileName();

                String sql = """
                    INSERT INTO student_messages
                        (sender_id, receiver_id, message, image_path)
                    VALUES (?, ?, ?, ?)
                    """;

                try (PreparedStatement ps = con.prepareStatement(sql)) {

                    ps.setInt(1, me);
                    ps.setInt(2, other);
                    ps.setString(3, message);
                    ps.setString(4, imagePath);

                    ps.executeUpdate();
                }

            } catch (Exception e) {

                if (savedImage != null) {
                    try {
                        Files.deleteIfExists(savedImage);
                    } catch (IOException cleanupError) {
                        e.addSuppressed(cleanupError);
                    }
                }

                throw e;
            }

            response.sendRedirect(
                request.getContextPath()
                + "/campus-drive/chat?with=" + other
            );

        } catch (Exception e) {
            throw new ServletException("Unable to process chat.", e);
        }
    }

    private Path saveChatImage(Part part)
            throws IOException, ServletException {

        if (part == null || part.getSize() == 0) {
            return null;
        }

        if (part.getSize() > 5L * 1024 * 1024) {
            throw new ServletException("Photo must not exceed 5 MB.");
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
                "Only JPG, PNG, WEBP and GIF photos are allowed."
            );
        }

        Files.createDirectories(CHAT_DIRECTORY);

        Path destination = CHAT_DIRECTORY.resolve(
            UUID.randomUUID() + extension
        ).normalize();

        if (!destination.startsWith(CHAT_DIRECTORY)) {
            throw new ServletException("Invalid photo destination.");
        }

        try (InputStream input = part.getInputStream()) {
            Files.copy(input, destination);
        }

        return destination;
    }
}

