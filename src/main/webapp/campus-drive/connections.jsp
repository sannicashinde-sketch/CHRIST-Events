
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>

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

    List<Map<String,Object>> incoming =
        (List<Map<String,Object>>) request.getAttribute("incoming");

    List<Map<String,Object>> outgoing =
        (List<Map<String,Object>>) request.getAttribute("outgoing");

    List<Map<String,Object>> accepted =
        (List<Map<String,Object>>) request.getAttribute("accepted");

    List<Map<String,Object>> results =
        (List<Map<String,Object>>) request.getAttribute("results");

    String search = (String) request.getAttribute("search");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Campus Drive | Connections</title>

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

header {
    background: white;
    padding: 20px 6%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    box-shadow: 0 2px 12px #00000010;
    flex-wrap: wrap;
    gap: 15px;
}

.logo {
    color: #7041b8;
    font-size: 23px;
    font-weight: bold;
}

nav {
    display: flex;
    gap: 20px;
    flex-wrap: wrap;
}

nav a {
    text-decoration: none;
    color: #555;
    font-weight: bold;
}

nav a.active,
nav a:hover {
    color: #7041b8;
}

.container {
    max-width: 1050px;
    margin: 35px auto;
    padding: 0 18px;
}

.panel {
    background: white;
    padding: 25px;
    border-radius: 15px;
    margin-bottom: 25px;
    box-shadow: 0 4px 18px #0000000b;
}

h2 {
    margin-top: 0;
    color: #542b91;
}

h3 {
    margin-bottom: 8px;
}

.search-form {
    display: flex;
    gap: 10px;
}

.search-form input {
    flex: 1;
    min-width: 0;
    padding: 13px;
    border: 1px solid #ddd;
    border-radius: 8px;
}

button {
    background: #7041b8;
    color: white;
    border: 0;
    padding: 10px 15px;
    border-radius: 8px;
    cursor: pointer;
    font-weight: bold;
}

button:hover {
    background: #542b91;
}

button.secondary {
    background: #777;
}

button.danger {
    background: #c03950;
}

.student {
    display: flex;
    align-items: center;
    gap: 15px;
    border-top: 1px solid #eee;
    padding: 18px 0;
    flex-wrap: wrap;
}

.student-info {
    flex: 1;
    min-width: 150px;
}

.student-info p {
    margin: 5px 0;
    color: #777;
    line-height: 1.5;
}

.student img {
    width: 65px;
    height: 65px;
    border-radius: 50%;
    object-fit: cover;
    background: #eee5fa;
}

.actions {
    display: flex;
    gap: 8px;
    flex-wrap: wrap;
}

.actions form {
    display: inline;
}

.profile-link {
    color: #7041b8;
    text-decoration: none;
    font-weight: bold;
}

.empty {
    color: #888;
    padding: 12px 0;
}

@media(max-width:600px) {
    header {
        justify-content: center;
    }

    .search-form {
        flex-direction: column;
    }

    .student {
        align-items: flex-start;
    }
}
</style>
</head>

<body>

<header>
    <div class="logo">CAMPUS DRIVE</div>

    <nav>
        <a href="<%= ctx %>/campus-drive/profile">My Profile</a>
        <a href="<%= ctx %>/campus-drive/connections" class="active">Connections</a>
        <a href="<%= ctx %>/logout">Logout</a>
    </nav>
</header>

<main class="container">

    <section class="panel">
        <h2>Find Students</h2>

        <form class="search-form"
              action="<%= ctx %>/campus-drive/connections"
              method="get">

            <input type="text"
                   name="q"
                   value="<%= esc(search) %>"
                   placeholder="Search by student name or Student ID">

            <button type="submit">Search</button>
        </form>

        <% if (search != null && !search.isBlank()) { %>
            <h3 style="margin-top:25px;">Search Results</h3>

            <% if (results == null || results.isEmpty()) { %>
                <p class="empty">No students found.</p>
            <% } else { %>

                <% for (Map<String,Object> student : results) {
                    String state = String.valueOf(student.get("state"));
                    int id = (Integer) student.get("id");
                %>

                    <div class="student">

                        <% if (student.get("photo") != null &&
                              !student.get("photo").toString().isBlank()) { %>
                            <img src="<%= esc(student.get("photo")) %>"
                                 alt="Student photo">
                        <% } else { %>
                            <img src=""
                                 alt="👤"
                                 style="object-fit:contain;">
                        <% } %>

                        <div class="student-info">
                            <h3><%= esc(student.get("name")) %></h3>
                            <p>Student ID: <%= id %></p>
                            <p><%= esc(student.get("bio")) %></p>

                            <a class="profile-link"
                               href="<%= ctx %>/campus-drive/student-profile?id=<%= id %>">
                                View Profile
                            </a>
                        </div>

                        <div class="actions">

                            <% if ("none".equals(state)) { %>
                                <form method="post"
                                      action="<%= ctx %>/campus-drive/connection-action">
                                    <input type="hidden" name="studentId" value="<%= id %>">
                                    <input type="hidden" name="action" value="send">
                                    <button type="submit">Connect</button>
                                </form>

                            <% } else if ("outgoing".equals(state)) { %>
                                <span>Request Sent</span>
                                <form method="post"
                                      action="<%= ctx %>/campus-drive/connection-action">
                                    <input type="hidden" name="studentId" value="<%= id %>">
                                    <input type="hidden" name="action" value="cancel">
                                    <button type="submit" class="secondary">Cancel</button>
                                </form>

                            <% } else if ("incoming".equals(state)) { %>
                                <form method="post"
                                      action="<%= ctx %>/campus-drive/connection-action">
                                    <input type="hidden" name="studentId" value="<%= id %>">
                                    <input type="hidden" name="action" value="accept">
                                    <button type="submit">Accept</button>
                                </form>

                                <form method="post"
                                      action="<%= ctx %>/campus-drive/connection-action">
                                    <input type="hidden" name="studentId" value="<%= id %>">
                                    <input type="hidden" name="action" value="reject">
                                    <button type="submit" class="danger">Reject</button>
                                </form>

                            <% } else { %>
                                <span>Connected</span>
                                <form method="post"
                                      action="<%= ctx %>/campus-drive/connection-action"
                                      onsubmit="return confirm('Remove this connection?');">
                                    <input type="hidden" name="studentId" value="<%= id %>">
                                    <input type="hidden" name="action" value="remove">
                                    <button type="submit" class="danger">Remove</button>
                                </form>
                            <% } %>

                        </div>
                    </div>

                <% } %>
            <% } %>
        <% } %>
    </section>

    <section class="panel">
        <h2>Incoming Requests</h2>

        <% if (incoming == null || incoming.isEmpty()) { %>
            <p class="empty">You have no pending requests.</p>
        <% } else {
            for (Map<String,Object> student : incoming) {
                int id = (Integer) student.get("id");
        %>
            <div class="student">
                <div class="student-info">
                    <h3><%= esc(student.get("name")) %></h3>
                    <p>Student ID: <%= id %></p>
                    <a class="profile-link"
                       href="<%= ctx %>/campus-drive/student-profile?id=<%= id %>">
                        View Profile
                    </a>
                </div>

                <div class="actions">
                    <form method="post" action="<%= ctx %>/campus-drive/connection-action">
                        <input type="hidden" name="studentId" value="<%= id %>">
                        <input type="hidden" name="action" value="accept">
                        <button type="submit">Accept</button>
                    </form>

                    <form method="post" action="<%= ctx %>/campus-drive/connection-action">
                        <input type="hidden" name="studentId" value="<%= id %>">
                        <input type="hidden" name="action" value="reject">
                        <button type="submit" class="danger">Reject</button>
                    </form>
                </div>
            </div>
        <% } } %>
    </section>

    <section class="panel">
        <h2>Sent Requests</h2>

        <% if (outgoing == null || outgoing.isEmpty()) { %>
            <p class="empty">You have no sent requests.</p>
        <% } else {
            for (Map<String,Object> student : outgoing) {
                int id = (Integer) student.get("id");
        %>
            <div class="student">
                <div class="student-info">
                    <h3><%= esc(student.get("name")) %></h3>
                    <p>Student ID: <%= id %></p>
                </div>

                <form method="post" action="<%= ctx %>/campus-drive/connection-action">
                    <input type="hidden" name="studentId" value="<%= id %>">
                    <input type="hidden" name="action" value="cancel">
                    <button type="submit" class="secondary">Cancel Request</button>
                </form>
            </div>
        <% } } %>
    </section>

    <section class="panel">
        <h2>My Connections</h2>

        <% if (accepted == null || accepted.isEmpty()) { %>
            <p class="empty">You haven't connected with anyone yet.</p>
        <% } else {
            for (Map<String,Object> student : accepted) {
                int id = (Integer) student.get("id");
        %>
            <div class="student">
                <div class="student-info">
                    <h3><%= esc(student.get("name")) %></h3>
                    <p>Student ID: <%= id %></p>
                    <a class="profile-link"
                       href="<%= ctx %>/campus-drive/student-profile?id=<%= id %>">
                        View Profile
                    </a>
                </div>

              
<div class="actions">

    <a class="chat-button"
       href="<%= ctx %>/campus-drive/chat?with=<%= id %>">
        💬 Chat
    </a>

    <form method="post"
          action="<%= ctx %>/campus-drive/connection-action"
          onsubmit="return confirm('Remove this connection?');">

        <input type="hidden" name="studentId" value="<%= id %>">
        <input type="hidden" name="action" value="remove">

        <button type="submit" class="danger">Remove</button>
    </form>

</div>

            </div>
        <% } } %>
    </section>

</main>
</body>
</html>
