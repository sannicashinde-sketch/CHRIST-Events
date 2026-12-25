<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%!
    public String esc(Object value) {
        if (value == null) return "";
        return value.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>

<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect(request.getContextPath() + "/index.html");
        return;
    }

    String ctx = request.getContextPath();

    boolean connected = Boolean.TRUE.equals(
        request.getAttribute("connected")
    );

    int studentId = (Integer) request.getAttribute("studentId");
    String name = (String) request.getAttribute("studentName");
    String bio = (String) request.getAttribute("bio");
    String photo = (String) request.getAttribute("profilePhoto");
    String cover = (String) request.getAttribute("coverPhoto");
    List<Map<String, Object>> posts =
    (List<Map<String, Object>>) request.getAttribute("posts");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Student Profile | Campus Drive</title>

<style>
* {
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    margin: 0;
    background: #f5f2fa;
    color: #30283d;
}

.container {
    max-width: 850px;
    margin: 40px auto;
    padding: 0 18px;
}

.card {
    background: white;
    border-radius: 15px;
    overflow: hidden;
    box-shadow: 0 4px 18px #0000000b;
}

.cover {
    height: 210px;
    background: linear-gradient(120deg,#4d267d,#a77be2);
    background-size: cover;
    background-position: center;
}

.content {
    padding: 25px 30px 35px;
}

.photo {
    width: 115px;
    height: 115px;
    margin-top: -80px;
    border-radius: 50%;
    border: 5px solid white;
    object-fit: cover;
    background: #eee5fa;
}

h1 {
    font-size: 26px;
}

.muted {
    color: #777;
}

button, .button {
    display: inline-block;
    border: 0;
    border-radius: 8px;
    padding: 12px 18px;
    background: #7041b8;
    color: white;
    text-decoration: none;
    font-weight: bold;
    cursor: pointer;
}

.back {
    background: #777;
}

.details {
    margin-top: 25px;
    line-height: 1.9;
}

@media(max-width:600px) {
    .cover { height: 150px; }
    .content { padding: 20px; }
}
</style>
</head>

<body>

<main class="container">

    <section class="card">

        <div class="cover"
            <% if (cover != null && !cover.isBlank()) { %>
            style="background-image:url('<%= esc(cover) %>')"
            <% } %>>
        </div>

        <div class="content">

            <% if (photo != null && !photo.isBlank()) { %>
                <img class="photo" src="<%= esc(photo) %>"
                     alt="Student profile photo">
            <% } else { %>
                <div class="photo"
                     style="display:flex;align-items:center;justify-content:center;font-size:45px;">
                    👤
                </div>
            <% } %>

            <h1><%= esc(name) %></h1>

            <p class="muted">
                Student ID: <%= studentId %>
            </p>

            <p class="muted">CHRIST College, Pune</p>

            <div class="details">
                <h3>About</h3>
                <p><%= bio == null || bio.isBlank()
                    ? "This student hasn't added a bio yet."
                    : esc(bio) %></p>

                <% if (connected) { %>
                    <hr>

                    <h3>Private Details</h3>
                    <p><b>Email:</b>
                        <%= esc(request.getAttribute("studentEmail")) %>
                    </p>
                    <p><b>Skills:</b>
                        <%= esc(request.getAttribute("skills")) %>
                    </p>
                    <p><b>Interests:</b>
                        <%= esc(request.getAttribute("interests")) %>
                    </p>
                <% } else { %>
                    <p class="muted">
                        Connect with this student to see their private details.
                    </p>
                <% } %>
            </div>

            <br>

            <% if (connected) { %>
                <form method="post"
                      action="<%= ctx %>/campus-drive/connection-action"
                      onsubmit="return confirm('Remove this connection?');">

                    <input type="hidden" name="studentId"
                           value="<%= studentId %>">

                    <input type="hidden" name="action" value="remove">

                    <button type="submit" style="background:#c03950;">
                        Remove Connection
                    </button>
                </form>
            <% } else { %>
                <form method="post"
                      action="<%= ctx %>/campus-drive/connection-action">

                    <input type="hidden" name="studentId"
                           value="<%= studentId %>">

                    <input type="hidden" name="action" value="send">

                    <button type="submit">Send Connection Request</button>
                </form>
            <% } %>

            <br><br>

            <hr style="margin:30px 0;border:0;border-top:1px solid #eee;">

<h2>Posts</h2>

<% if (posts == null || posts.isEmpty()) { %>

    <p class="muted" style="margin-top:15px;">
        This student hasn't shared any posts yet.
    </p>

<% } else { %>

    <% for (Map<String, Object> post : posts) { %>

        <div style="padding:20px 0;border-bottom:1px solid #eee;">

            <p style="line-height:1.6;white-space:pre-wrap;">
                <%= esc(post.get("content")) %>
            </p>

            <% if (post.get("image_path") != null &&
                   !post.get("image_path").toString().isBlank()) { %>

                <img
                    src="<%= esc(post.get("image_path")) %>"
                    alt="Post image"
                    style="width:100%;max-height:450px;object-fit:contain;margin-top:15px;border-radius:10px;">

            <% } %>

            <p class="muted" style="margin-top:10px;font-size:13px;">
                Posted: <%= esc(post.get("created_at")) %>
            </p>

        </div>

    <% } %>

<% } %>

            <a class="button back"
               href="<%= ctx %>/campus-drive/connections">
                Back to Connections
            </a>

        </div>
    </section>

</main>

</body>
</html>
