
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
import java.sql.SQLException;

@WebServlet("/campus-drive/send-request")
public class SendConnectionRequestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String feedUrl =
            request.getContextPath() + "/campus-drive/feed";

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("studentId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/index.html"
            );
            return;
        }

        int requesterId =
            ((Number) session.getAttribute("studentId")).intValue();

        int receiverId;

        try {
            receiverId = Integer.parseInt(
                request.getParameter("receiverId")
            );

            if (receiverId <= 0) {
                throw new NumberFormatException();
            }

        } catch (Exception e) {

            session.setAttribute(
                "connectionMessage",
                "Invalid student selected."
            );

            response.sendRedirect(feedUrl);
            return;
        }

        if (requesterId == receiverId) {

            session.setAttribute(
                "connectionMessage",
                "You cannot send a request to yourself."
            );

            response.sendRedirect(feedUrl);
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // Verify that the receiver exists
            String studentSql =
                "SELECT id FROM students WHERE id = ?";

            try (PreparedStatement ps =
                    con.prepareStatement(studentSql)) {

                ps.setInt(1, receiverId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {

                        session.setAttribute(
                            "connectionMessage",
                            "This student account does not exist."
                        );

                        response.sendRedirect(feedUrl);
                        return;
                    }
                }
            }

            // Check for an existing request in either direction
            String checkSql = """
                SELECT status, requester_id
                FROM student_connections
                WHERE
                    (requester_id = ? AND receiver_id = ?)
                    OR
                    (requester_id = ? AND receiver_id = ?)
                """;

            try (PreparedStatement ps =
                    con.prepareStatement(checkSql)) {

                ps.setInt(1, requesterId);
                ps.setInt(2, receiverId);
                ps.setInt(3, receiverId);
                ps.setInt(4, requesterId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {

                        String status = rs.getString("status");
                        int existingRequester =
                            rs.getInt("requester_id");

                        String message;

                        if ("accepted".equals(status)) {

                            message =
                                "You are already connected with this student.";

                        } else if ("pending".equals(status)
                                && existingRequester == receiverId) {

                            message =
                                "This student has already sent you a request. Check your connection requests.";

                        } else if ("pending".equals(status)) {

                            message =
                                "Your connection request is already pending.";

                        } else {

                            message =
                                "A previous request exists. Please wait before sending another.";
                        }

                        session.setAttribute(
                            "connectionMessage",
                            message
                        );

                        response.sendRedirect(feedUrl);
                        return;
                    }
                }
            }

            // Create a new pending connection request
            String insertSql = """
                INSERT INTO student_connections
                    (requester_id, receiver_id, status)
                VALUES (?, ?, 'pending')
                """;

            try (PreparedStatement ps =
                    con.prepareStatement(insertSql)) {

                ps.setInt(1, requesterId);
                ps.setInt(2, receiverId);

                ps.executeUpdate();
            }

            session.setAttribute(
                "connectionMessage",
                "Connection request sent successfully! 💜"
            );

        }          catch (Exception e) {

            if (e instanceof SQLException
                    && "23000".equals(((SQLException) e).getSQLState())) {

                session.setAttribute(
                    "connectionMessage",
                    "A connection request already exists."
                );

            } else {

                throw new ServletException(
                    "Unable to send connection request.",
                    e
                );
            }
        }

        response.sendRedirect(feedUrl);
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.sendError(
            HttpServletResponse.SC_METHOD_NOT_ALLOWED
        );
    }
}
