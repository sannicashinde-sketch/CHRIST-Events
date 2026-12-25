
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/campus-drive/connections")
public class ConnectionsServlet extends HttpServlet {

    private int studentId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("studentId") == null) {
            return -1;
        }
        return ((Number) session.getAttribute("studentId")).intValue();
    }

    private List<Map<String, Object>> loadStudents(
            Connection con, String sql, int id) throws SQLException {

        List<Map<String, Object>> list = new ArrayList<>();

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("id", rs.getInt("id"));
                    item.put("name", rs.getString("name"));
                    item.put("bio", rs.getString("bio"));
                    item.put("photo", rs.getString("profile_photo"));
                    list.add(item);
                }
            }
        }
        return list;
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        int me = studentId(request);

        if (me == -1) {
            response.sendRedirect(request.getContextPath() + "/index.html");
            return;
        }

        String search = request.getParameter("q");
        if (search == null) search = "";
        search = search.trim();

        try (Connection con = DBConnection.getConnection()) {

            String incomingSql = """
                SELECT s.id, s.name, p.bio, p.profile_photo
                FROM student_connections c
                JOIN students s ON s.id = c.requester_id
                LEFT JOIN student_profiles p ON p.student_id = s.id
                WHERE c.receiver_id = ? AND c.status = 'pending'
                ORDER BY c.created_at DESC
                """;

            String outgoingSql = """
                SELECT s.id, s.name, p.bio, p.profile_photo
                FROM student_connections c
                JOIN students s ON s.id = c.receiver_id
                LEFT JOIN student_profiles p ON p.student_id = s.id
                WHERE c.requester_id = ? AND c.status = 'pending'
                ORDER BY c.created_at DESC
                """;

            String acceptedSql = """
                SELECT s.id, s.name, p.bio, p.profile_photo
                FROM student_connections c
                JOIN students s
                  ON s.id = CASE
                      WHEN c.requester_id = ? THEN c.receiver_id
                      ELSE c.requester_id
                  END
                LEFT JOIN student_profiles p ON p.student_id = s.id
                WHERE (c.requester_id = ? OR c.receiver_id = ?)
                  AND c.status = 'accepted'
                ORDER BY s.name
                """;

            request.setAttribute("incoming",
                    loadStudents(con, incomingSql, me));

            request.setAttribute("outgoing",
                    loadStudents(con, outgoingSql, me));

            List<Map<String, Object>> accepted = new ArrayList<>();
            try (PreparedStatement ps = con.prepareStatement(acceptedSql)) {
                ps.setInt(1, me);
                ps.setInt(2, me);
                ps.setInt(3, me);

                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("id", rs.getInt("id"));
                        item.put("name", rs.getString("name"));
                        item.put("bio", rs.getString("bio"));
                        item.put("photo", rs.getString("profile_photo"));
                        accepted.add(item);
                    }
                }
            }
            request.setAttribute("accepted", accepted);

            List<Map<String, Object>> results = new ArrayList<>();

            if (!search.isEmpty()) {
                String searchSql = """
                    SELECT s.id, s.name, p.bio, p.profile_photo
                    FROM students s
                    LEFT JOIN student_profiles p ON p.student_id = s.id
                    WHERE s.id <> ?
                      AND (s.name LIKE ? OR CAST(s.id AS CHAR) LIKE ?)
                    ORDER BY s.name
                    LIMIT 30
                    """;

                try (PreparedStatement ps = con.prepareStatement(searchSql)) {
                    ps.setInt(1, me);
                    ps.setString(2, "%" + search + "%");
                    ps.setString(3, "%" + search + "%");

                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> item = new HashMap<>();
                            int otherId = rs.getInt("id");

                            item.put("id", otherId);
                            item.put("name", rs.getString("name"));
                            item.put("bio", rs.getString("bio"));
                            item.put("photo", rs.getString("profile_photo"));
                            item.put("state", connectionState(con, me, otherId));

                            results.add(item);
                        }
                    }
                }
            }

            request.setAttribute("search", search);
            request.setAttribute("results", results);

            request.getRequestDispatcher(
                    "/campus-drive/connections.jsp"
            ).forward(request, response);

        } catch (Exception e) {
            throw new ServletException("Unable to load connections.", e);
        }
    }

    private String connectionState(Connection con, int me, int other)
            throws SQLException {

        String sql = """
            SELECT requester_id, receiver_id, status
            FROM student_connections
            WHERE (requester_id = ? AND receiver_id = ?)
               OR (requester_id = ? AND receiver_id = ?)
            ORDER BY CASE
                WHEN status = 'accepted' THEN 1
                WHEN status = 'pending' THEN 2
                ELSE 3
            END
            LIMIT 1
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, me);
            ps.setInt(2, other);
            ps.setInt(3, other);
            ps.setInt(4, me);

            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return "none";

                String status = rs.getString("status");

                if ("accepted".equals(status)) return "accepted";

                if ("pending".equals(status)) {
                    return rs.getInt("requester_id") == me
                            ? "outgoing" : "incoming";
                }

                return "none";
            }
        }
    }
}
