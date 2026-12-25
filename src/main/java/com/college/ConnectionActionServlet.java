
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/campus-drive/connection-action")
public class ConnectionActionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("studentId") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        int me = ((Number) session.getAttribute("studentId")).intValue();

        String action = request.getParameter("action");
        String redirect = request.getContextPath() + "/campus-drive/connections";

        try {
            int other = Integer.parseInt(request.getParameter("studentId"));

            if (other <= 0 || other == me) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid student.");
                return;
            }

            try (Connection con = DBConnection.getConnection()) {
                con.setAutoCommit(false);

                try {
                    switch (action == null ? "" : action) {

                        case "send":
                            sendRequest(con, me, other);
                            break;

                        case "accept":
                            updatePending(con, me, other, true);
                            break;

                        case "reject":
                            updatePending(con, me, other, false);
                            break;

                        case "cancel":
                            deleteRequest(con,
                                    "DELETE FROM student_connections " +
                                    "WHERE requester_id=? AND receiver_id=? " +
                                    "AND status='pending'", me, other);
                            break;

                        case "remove":
                            deleteRequest(con,
                                    "DELETE FROM student_connections " +
                                    "WHERE ((requester_id=? AND receiver_id=?) " +
                                    "OR (requester_id=? AND receiver_id=?)) " +
                                    "AND status='accepted'",
                                    me, other, other, me);
                            break;

                        default:
                            response.sendError(
                                    HttpServletResponse.SC_BAD_REQUEST,
                                    "Invalid connection action.");
                            con.rollback();
                            return;
                    }

                    con.commit();

                } catch (Exception e) {
                    con.rollback();
                    throw e;
                } finally {
                    con.setAutoCommit(true);
                }
            }

            response.sendRedirect(redirect);

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid student ID.");
        } catch (Exception e) {
            throw new ServletException("Connection action failed.", e);
        }
    }

    private void sendRequest(Connection con, int me, int other)
            throws SQLException {

        String check = """
            SELECT id, status
            FROM student_connections
            WHERE (requester_id=? AND receiver_id=?)
               OR (requester_id=? AND receiver_id=?)
            FOR UPDATE
            """;

        boolean hasExisting = false;

        try (PreparedStatement ps = con.prepareStatement(check)) {
            ps.setInt(1, me);
            ps.setInt(2, other);
            ps.setInt(3, other);
            ps.setInt(4, me);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    hasExisting = true;

                    if ("accepted".equals(rs.getString("status")) ||
                        "pending".equals(rs.getString("status"))) {
                        return;
                    }
                }
            }
        }

        if (hasExisting) {
            try (PreparedStatement ps = con.prepareStatement(
                    "DELETE FROM student_connections " +
                    "WHERE ((requester_id=? AND receiver_id=?) " +
                    "OR (requester_id=? AND receiver_id=?)) " +
                    "AND status='rejected'")) {
                ps.setInt(1, me);
                ps.setInt(2, other);
                ps.setInt(3, other);
                ps.setInt(4, me);
                ps.executeUpdate();
            }
        }

        String insert = """
            INSERT INTO student_connections
            (requester_id, receiver_id, status)
            VALUES (?, ?, 'pending')
            """;

        try (PreparedStatement ps = con.prepareStatement(insert)) {
            ps.setInt(1, me);
            ps.setInt(2, other);
            ps.executeUpdate();
        }
    }

    private void updatePending(Connection con, int receiver,
                               int requester, boolean accept)
            throws SQLException {

        String sql = """
            UPDATE student_connections
            SET status=?
            WHERE requester_id=? AND receiver_id=?
              AND status='pending'
            """;

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, accept ? "accepted" : "rejected");
            ps.setInt(2, requester);
            ps.setInt(3, receiver);

            if (ps.executeUpdate() != 1) {
                throw new SQLException("This request is no longer available.");
            }
        }
    }

    private void deleteRequest(Connection con, String sql, int... ids)
            throws SQLException {

        try (PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < ids.length; i++) {
                ps.setInt(i + 1, ids[i]);
            }
            ps.executeUpdate();
        }
    }
}
