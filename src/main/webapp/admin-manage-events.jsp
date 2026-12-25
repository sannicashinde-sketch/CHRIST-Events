
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("adminUsername") == null) {
        response.sendRedirect("admin-login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Events | CHRIST Admin</title>
    <style>
        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4efff;
            color: #302044;
        }
        .header {
            background: linear-gradient(90deg,#32145c,#7542dc);
            color: white;
            padding: 22px 35px;
        }
        .container {
            padding: 35px;
        }
        .form-box {
            background: white;
            padding: 30px;
            border-radius: 18px;
            max-width: 600px;
            box-shadow: 0 5px 20px #32145c15;
        }
        input, textarea {
            width: 100%;
            padding: 13px;
            margin: 10px 0 18px;
            border: 1px solid #d5c5ed;
            border-radius: 9px;
            box-sizing: border-box;
            font-size: 14px;
        }
        textarea {
            height: 100px;
            resize: vertical;
        }
        button {
            width: 100%;
            padding: 14px;
            background: linear-gradient(90deg,#a16aef,#7542dc);
            border: none;
            border-radius: 10px;
            color: white;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }
        button:hover {
            opacity: 0.9;
        }
        a {
            color: white;
            text-decoration: none;
        }
        .back {
            color: #7542dc;
            display: inline-block;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<div class="header">
    <h2>🎓 CHRIST ADMIN — Manage Events</h2>
</div>

<div class="container">

    <a class="back" href="admin-dashboard.jsp">
        ← Back to Dashboard
    </a>

    <div class="form-box">
        <h2>➕ Add New Event</h2>
        <p>Create a new college event.</p>

        <form action="<%= request.getContextPath() %>/admin-add-event"
              method="post">

            <label>Event Name</label>
            <input type="text" name="event_name"
                   placeholder="Enter event name" required>

            <label>Description</label>
            <textarea name="description"
                      placeholder="Enter event description"></textarea>

            <label>Event Date</label>
            <input type="date" name="event_date" required>

            <label>Event Image URL</label>
            <input type="text" name="image"
                   placeholder="Enter image URL (optional)">

           <button type="submit">Add Event 💜</button>

</form>
</div>

<!-- ALL EVENTS TABLE -->
<div class="form-box" style="max-width:100%; margin-top:30px;">

    <h2>📅 All College Events</h2>

    <%
        java.util.List<com.college.AdminViewEventsServlet.Event> events =
            (java.util.List<com.college.AdminViewEventsServlet.Event>)
            request.getAttribute("events");
    %>

    <% if (events != null && !events.isEmpty()) { %>

    <div style="overflow-x:auto;">
        <table style="width:100%; border-collapse:collapse;">
            <tr style="background:#7542dc; color:white;">
             <th style="padding:12px;">ID</th>
<th>Event Name</th>
<th>Description</th>
<th>Date</th>
<th>Action</th>
            </tr>

            <% for (com.college.AdminViewEventsServlet.Event e : events) { %>
            <tr style="border-bottom:1px solid #ddd;">
                <td style="padding:12px;"><%= e.id %></td>
                <td><%= e.name %></td>
                <td><%= e.description == null ? "" : e.description %></td>
                <td><%= e.date %></td>
                <td>
    <form action="admin-delete-event" method="post"
          onsubmit="return confirm('Are you sure you want to delete this event?');">

        <input type="hidden" name="id" value="<%= e.id %>">

        <button type="submit"
                style="background:#e74c3c; color:white;
                       border:none; padding:9px 15px;
                       border-radius:7px; cursor:pointer;">
            🗑️ Delete
        </button>

    </form>
</td>
            </tr>
            <% } %>
        </table>
    </div>

    <% } else { %>
        <p>No events found. Add your first event!</p>
    <% } %>

</div>

</div>
</body>
</html>