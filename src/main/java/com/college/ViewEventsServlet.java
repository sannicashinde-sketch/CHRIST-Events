
package com.college;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/view-events")
public class ViewEventsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("text/html;charset=UTF-8");

        String context = request.getContextPath();

        HttpSession session = request.getSession(false);

        String studentName = "Student";

        if (session != null && session.getAttribute("studentName") != null) {
            studentName = escapeHtml(
                String.valueOf(session.getAttribute("studentName"))
            );
        }

        PrintWriter out = response.getWriter();

        out.println("<!DOCTYPE html>");
        out.println("<html><head>");
        out.println("<title>College Events</title>");
        out.println("<meta name='viewport' content='width=device-width, initial-scale=1'>");

        out.println("<style>");

        out.println("*{box-sizing:border-box;margin:0;padding:0;font-family:'Segoe UI',Arial,sans-serif;}");
        out.println("body{background:#f5f3fc;color:#251b3c;}");

        /* Sidebar */
        out.println(".sidebar{width:245px;height:100vh;position:fixed;left:0;top:0;background:#241943;color:white;padding:28px 18px;}");
        out.println(".sidebar h2{font-size:21px;color:#c9aaff;margin-bottom:8px;}");
        out.println(".sidebar .subtitle{font-size:11px;color:#c4b8d9;margin-bottom:35px;}");
        out.println(".sidebar a{display:block;color:#e8defa;text-decoration:none;padding:14px 16px;border-radius:9px;margin-bottom:10px;font-size:14px;transition:.3s;}");
        out.println(".sidebar a:hover,.sidebar a.active{background:#7044d5;color:white;}");
        out.println(".sidebar .logout{margin-top:35px;border-top:1px solid #51416c;padding-top:20px;}");

        /* Main content */
        out.println(".main{margin-left:245px;padding:35px 45px;}");
        out.println(".topbar{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:15px;margin-bottom:30px;}");
        out.println(".topbar h1{font-size:28px;color:#37216a;}");
        out.println(".welcome{color:#81778f;font-size:14px;margin-top:7px;}");

        /* Search */
        out.println(".search{width:280px;padding:12px 16px;border:1px solid #e0d6f3;border-radius:10px;outline:none;background:white;font-size:14px;}");
        out.println(".search:focus{border-color:#7546d9;box-shadow:0 0 0 3px #7546d920;}");

        /* Event cards */
        out.println(".section-title{margin-bottom:22px;font-size:21px;color:#30204c;}");
        out.println(".container{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:25px;}");
        out.println(".card{background:white;padding:25px;border-radius:17px;box-shadow:0 7px 22px #33204b12;border:1px solid #eee7fa;transition:.3s;}");
        out.println(".card:hover{transform:translateY(-6px);box-shadow:0 13px 28px #7044d525;}");
        out.println(".card h2{font-size:21px;color:#39225f;margin-bottom:12px;}");
        out.println(".card p{font-size:14px;color:#777087;line-height:1.8;margin-bottom:10px;}");
        out.println(".event-date{color:#7044d5!important;background:#f0e9ff;padding:7px 12px;border-radius:20px;display:inline-block;font-weight:600;}");
        out.println("button{background:linear-gradient(135deg,#7044d5,#9b68ec);color:white;padding:11px 20px;border:0;border-radius:9px;cursor:pointer;margin-top:12px;font-weight:600;}");
        out.println("button:hover{opacity:.85;transform:translateY(-2px);}");
        out.println(".empty{text-align:center;color:#888;padding:30px;grid-column:1/-1;}");

        /* Responsive */
        out.println("@media(max-width:750px){.sidebar{width:100%;height:auto;position:relative;padding:15px;}.sidebar .subtitle{margin-bottom:12px;}.sidebar a{display:inline-block;margin:4px;padding:10px;}.sidebar .logout{margin-top:5px;border:0;padding:0;}.main{margin-left:0;padding:25px 18px;}.topbar{align-items:flex-start;flex-direction:column;}.search{width:100%;}}");

        out.println("</style></head><body>");

        /* Sidebar */
        out.println("<aside class='sidebar'>");

        out.println("<h2>🎓 CHRIST EVENTS</h2>");
        out.println("<p class='subtitle'>CHRIST College Pune</p>");

        out.println("<a href='" + context + "/view-events'>🏠 Dashboard</a>");
        out.println("<a href='" + context + "/view-events' class='active'>📅 All Events</a>");
        out.println("<a href='" + context + "/my-registrations'>📝 My Registrations</a>");
        out.println("<a href='" + context + "/index.html#about'>ℹ️ About Us</a>");
        out.println("<a href='" + context + "/index.html#contact'>📞 Contact</a>");

        out.println("<div class='logout'>");
        out.println("<a href='" + context + "/logout'>↩ Logout</a>");
        out.println("</div>");

        out.println("</aside>");

        /* Main content */
        out.println("<main class='main'>");

        out.println("<div class='topbar'>");

        out.println("<div>");
        out.println("<h1>Upcoming College Events 🎉</h1>");
        out.println("<p class='welcome'>Welcome, " + studentName +
                    "! Discover events and enjoy your campus life.</p>");
        out.println("</div>");

        out.println("<input type='text' class='search' id='eventSearch' placeholder='🔍 Search events...'>");

        out.println("</div>");

        out.println("<h2 class='section-title'>Explore All Events</h2>");
        out.println("<div class='container' id='eventContainer'>");

        /* Existing database query - unchanged */
        String sql = "SELECT * FROM events ORDER BY event_date";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            boolean hasEvents = false;

            while (rs.next()) {

                hasEvents = true;

                int eventId = rs.getInt("id");

                String eventName = escapeHtml(rs.getString("event_name"));
                String description = escapeHtml(rs.getString("description"));
                String eventDate = escapeHtml(
                    String.valueOf(rs.getDate("event_date"))
                );

                out.println("<div class='card'>");
                out.println("<h2>" + eventName + "</h2>");
                out.println("<p>" + description + "</p>");
                out.println("<p class='event-date'>📅 " + eventDate + "</p>");

                out.println("<form action='" + context +
                            "/register-event' method='get'>");

                out.println("<input type='hidden' name='eventId' value='" +
                            eventId + "'>");

                out.println("<button type='submit'>Register for Event →</button>");
                out.println("</form>");
                out.println("</div>");
            }

            if (!hasEvents) {
                out.println("<p class='empty'>No upcoming events available right now.</p>");
            }

        } catch (Exception e) {

            out.println("<p class='empty'>Unable to load events. Please try again.</p>");
            e.printStackTrace();
        }

        out.println("</div>");
        out.println("</main>");

        /* Search functionality */
        out.println("<script>");

        out.println("document.getElementById('eventSearch').addEventListener('input',function(){");
        out.println("let search=this.value.toLowerCase();");
        out.println("let cards=document.querySelectorAll('.card');");

        out.println("cards.forEach(function(card){");
        out.println("card.style.display=card.innerText.toLowerCase().includes(search)?'block':'none';");
        out.println("});");

        out.println("});");

        out.println("</script>");

        out.println("</body></html>");
    }

    /* HTML escaping */
    private String escapeHtml(String value) {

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
