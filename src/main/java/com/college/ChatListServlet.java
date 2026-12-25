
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
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/campus-drive/chat-list")
public class ChatListServlet extends HttpServlet {

    public static class ChatPerson {
        private final int id;
        private final String name;
        private final String photo;
        private final String lastMessage;
        private final String imagePath;
        private final Timestamp sentAt;

        public ChatPerson(int id, String name, String photo,
                          String lastMessage, String imagePath,
                          Timestamp sentAt) {
            this.id = id;
            this.name = name;
            this.photo = photo;
            this.lastMessage = lastMessage;
            this.imagePath = imagePath;
            this.sentAt = sentAt;
        }

        public int getId() { return id; }
        public String getName() { return name; }
        public String getPhoto() { return photo; }
        public String getLastMessage() { return lastMessage; }
        public String getImagePath() { return imagePath; }
        public Timestamp getSentAt() { return sentAt; }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        int studentId;

        try {
            studentId = Integer.parseInt(
                session.getAttribute("studentId").toString()
            );
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        List<ChatPerson> people = new ArrayList<>();

        String sql =
            "SELECT s.id, s.name, p.profile_photo, " +
            "m.message AS last_message, m.image_path, m.sent_at " +
            "FROM student_connections c " +
            "JOIN students s ON s.id = " +
            "(CASE WHEN c.requester_id = ? " +
            "THEN c.receiver_id ELSE c.requester_id END) " +
            "LEFT JOIN student_profiles p ON p.student_id = s.id " +
            "LEFT JOIN student_messages m ON m.id = ( " +
            "SELECT m2.id FROM student_messages m2 " +
            "WHERE (m2.sender_id = ? AND m2.receiver_id = s.id) " +
            "OR (m2.sender_id = s.id AND m2.receiver_id = ?) " +
            "ORDER BY m2.sent_at DESC, m2.id DESC LIMIT 1) " +
            "WHERE (c.requester_id = ? OR c.receiver_id = ?) " +
            "AND c.status = 'accepted' " +
            "ORDER BY COALESCE(m.sent_at, c.created_at) DESC, s.name ASC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, studentId);
            ps.setInt(2, studentId);
            ps.setInt(3, studentId);
            ps.setInt(4, studentId);
            ps.setInt(5, studentId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    people.add(new ChatPerson(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("profile_photo"),
                        rs.getString("last_message"),
                        rs.getString("image_path"),
                        rs.getTimestamp("sent_at")
                    ));
                }
            }

        } catch (Exception e) {
            throw new ServletException("Unable to load your chats.", e);
        }

        request.setAttribute("chatPeople", people);

        request.getRequestDispatcher("/campus-drive/chat-list.jsp")
               .forward(request, response);
    }
}

