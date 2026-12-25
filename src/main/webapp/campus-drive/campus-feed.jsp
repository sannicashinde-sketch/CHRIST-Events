
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.util.Map,java.util.Date,java.sql.Timestamp,java.text.SimpleDateFormat" %>

<%!
    private String safe(Object value) {
        if (value == null) return "";

        return value.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#x27;");
    }

    private String initials(Object value) {
        if (value == null || value.toString().trim().isEmpty()) {
            return "?";
        }

        String[] parts = value.toString().trim().split("\\s+");

        if (parts.length > 1) {
            return (parts[0].substring(0, 1)
                + parts[parts.length - 1].substring(0, 1)).toUpperCase();
        }

        return parts[0].substring(0, 1).toUpperCase();
    }
%>

<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect(request.getContextPath() + "/index.html");
        return;
    }

    List<Map<String, Object>> posts =
        (List<Map<String, Object>>) request.getAttribute("posts");

    List<Map<String, Object>> suggestedStudents =
        (List<Map<String, Object>>) request.getAttribute("suggestedStudents");

    if (posts == null) posts = new java.util.ArrayList<>();
    if (suggestedStudents == null) suggestedStudents = new java.util.ArrayList<>();

    SimpleDateFormat dateFormat =
        new SimpleDateFormat("dd MMM yyyy, hh:mm a");

    int suggestionIndex = 0;
    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Campus Culture | CHRIST College</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap"
      rel="stylesheet">

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: 'Poppins', sans-serif;
}

body {
    background: #f6f5fb;
    color: #211a32;
}

.navbar {
    height: 75px;
    background: white;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 6%;
    box-shadow: 0 3px 15px rgba(30,20,50,.07);
    position: sticky;
    top: 0;
    z-index: 10;
}

.brand {
    font-size: 22px;
    font-weight: 800;
    color: #38205e;
}

.brand span {
    color: #7542dc;
}

.nav-actions {
    display: flex;
    align-items: center;
    gap: 20px;
}

.nav-actions a {
    text-decoration: none;
    color: #56358c;
    font-size: 14px;
    font-weight: 600;
}

.container {
    max-width: 1200px;
    margin: 35px auto;
    padding: 0 20px;
}

.welcome {
    margin-bottom: 25px;
}

.welcome h1 {
    font-size: 27px;
    color: #342052;
}

.welcome p {
    color: #8b8299;
    font-size: 13px;
    margin-top: 5px;
}

.feed-layout {
    display: grid;
    grid-template-columns: minmax(0, 720px) minmax(260px, 330px);
    gap: 25px;
    align-items: start;
}

.post-card,
.side-card,
.people-section {
    background: white;
    border-radius: 19px;
    box-shadow: 0 5px 22px rgba(50,30,80,.06);
    border: 1px solid #f0ebf7;
}

.post-card {
    margin-bottom: 22px;
    overflow: hidden;
}

.post-header {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 18px 20px 12px;
}

.avatar {
    width: 48px;
    height: 48px;
    border-radius: 50%;
    object-fit: cover;
    background: #eee5ff;
    color: #7040c8;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 16px;
    font-weight: 700;
    flex-shrink: 0;
}

.user-details {
    min-width: 0;
}

.user-details h3 {
    font-size: 14px;
    color: #302044;
    font-weight: 700;
}

.user-details p {
    font-size: 11px;
    color: #9990a5;
    margin-top: 3px;
}

.post-caption {
    padding: 4px 20px 17px;
    font-size: 13px;
    line-height: 1.8;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
    color: #51485e;
}

.post-image {
    width: 100%;
    max-height: 550px;
    object-fit: contain;
    display: block;
    background: #f5f2fa;
}

.post-footer {
    display: flex;
    align-items: center;
    gap: 23px;
    padding: 14px 20px;
    border-top: 1px solid #f1edf5;
    color: #777084;
    font-size: 12px;
}

.post-action {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    color: #777084;
}

.side-card {
    padding: 20px;
    position: sticky;
    top: 95px;
}

.side-card h2 {
    font-size: 17px;
    color: #352052;
}

.side-card > p {
    font-size: 11px;
    color: #958ba2;
    margin: 5px 0 15px;
}

.suggestion-card {
    padding: 13px;
    border: 1px solid #eee8f7;
    border-radius: 14px;
    margin-top: 12px;
}

.student-info {
    display: flex;
    align-items: center;
    gap: 10px;
}

.student-info .avatar {
    width: 40px;
    height: 40px;
}

.student-info h3 {
    font-size: 12px;
    color: #38205e;
}

.student-info p {
    font-size: 10px;
    color: #958ba2;
    overflow-wrap: anywhere;
}

.student-bio {
    font-size: 10px;
    line-height: 1.6;
    color: #82778f;
    margin: 10px 0;
}

.request-btn {
    width: 100%;
    border: none;
    background: #6934e8;
    color: white;
    border-radius: 9px;
    padding: 10px;
    margin-top: 12px;
    font-size: 11px;
    font-weight: 600;
    cursor: pointer;
}

.request-btn:hover {
    background: #5124bb;
}

.people-section {
    padding: 20px;
    margin: 25px 0;
    background: #fff;
}

.people-heading {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 16px;
}

.people-heading h2 {
    font-size: 17px;
    color: #342052;
}

.people-heading span {
    font-size: 12px;
    color: #7542dc;
}

.people-list {
    display: flex;
    gap: 13px;
    overflow-x: auto;
    padding-bottom: 5px;
}

.person-card {
    min-width: 155px;
    padding: 16px 12px;
    background: #f0edff;
    border-radius: 16px;
    text-align: center;
}

.person-card .avatar {
    margin: 0 auto 10px;
    width: 65px;
    height: 65px;
}

.person-card h3 {
    font-size: 12px;
    color: #24183d;
    margin-bottom: 10px;
}

.person-card .request-btn {
    margin-top: 5px;
}

.empty-feed {
    background: white;
    border-radius: 18px;
    padding: 55px 20px;
    text-align: center;
    color: #82778f;
}

.empty-feed h2 {
    color: #50317e;
    font-size: 20px;
    margin-bottom: 8px;
}

.empty-feed p {
    font-size: 13px;
}

@media(max-width: 850px) {
    .feed-layout {
        grid-template-columns: 1fr;
    }

    .side-card {
        position: static;
    }
}

@media(max-width: 500px) {
    .navbar {
        height: 65px;
        padding: 0 15px;
    }

    .brand {
        font-size: 17px;
    }

    .container {
        margin: 22px auto;
        padding: 0 12px;
    }

    .welcome h1 {
        font-size: 22px;
    }

    .post-header {
        padding: 14px;
    }

    .post-caption {
        padding: 4px 14px 14px;
    }

    .post-footer {
        padding: 12px 14px;
    }

    .side-card {
        padding: 15px;
    }
}
</style>
</head>

<body>

<header class="navbar">
    <div class="brand">🎓 CHRIST <span>CAMPUS</span></div>

    <div class="nav-actions">
        <a href="<%= context %>/dashboard.jsp">Home</a>
        <a href="<%= context %>/campus-drive/chat-list">💬 Chat</a>
        <a href="<%= context %>/campus-drive/profile">Profile</a>
    </div>
</header>

<div class="container">

    <div class="welcome">
        <h1>Campus Feed 💜</h1>
        <p>Share moments, discover students and connect with your campus community.</p>
    </div>

    <% if (!suggestedStudents.isEmpty()) { %>

    <section class="people-section">
        <div class="people-heading">
            <h2>You might want to follow</h2>
            <span>Discover students</span>
        </div>

        <div class="people-list">

            <% for (Map<String, Object> student : suggestedStudents) {
                String studentName = safe(student.get("name"));
                String studentPhoto = safe(student.get("profilePhoto"));
            %>

            <div class="person-card">

                <% if (!studentPhoto.isEmpty()) { %>
                    <img class="avatar"
                         src="<%= studentPhoto %>"
                         alt="Student profile photo"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">

                    <div class="avatar" style="display:none">
                        <%= initials(studentName) %>
                    </div>
                <% } else { %>
                    <div class="avatar"><%= initials(studentName) %></div>
                <% } %>

                <h3><%= studentName %></h3>

                <form method="post"
                      action="<%= context %>/campus-drive/send-request">

                    <input type="hidden"
                           name="receiverId"
                           value="<%= safe(student.get("id")) %>">

                    <button type="submit" class="request-btn">
                        + Follow
                    </button>
                </form>

            </div>

            <% } %>

        </div>
    </section>

    <% } %>

    <div class="feed-layout">

        <main>

            <% if (posts.isEmpty()) { %>

                <div class="empty-feed">
                    <h2>Welcome to Campus Feed! 💜</h2>
                    <p>No posts yet. Be the first student to share something!</p>
                </div>

            <% } else { %>

                <% for (int i = 0; i < posts.size(); i++) {

                    Map<String, Object> post = posts.get(i);

                    String name = safe(post.get("name"));
                    String photo = safe(post.get("profilePhoto"));
                    String image = safe(post.get("image"));
                    String content = safe(post.get("content"));

                    Object createdAt = post.get("createdAt");
                    String date = "";

                    if (createdAt instanceof Date) {
                        date = dateFormat.format((Date) createdAt);
                    } else if (createdAt != null) {
                        date = safe(createdAt);
                    }
                %>

                <article class="post-card">

                    <div class="post-header">

                        <% if (!photo.isEmpty()) { %>

                            <img class="avatar"
                                 src="<%= photo %>"
                                 alt="Profile photo"
                                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">

                            <div class="avatar" style="display:none">
                                <%= initials(name) %>
                            </div>

                        <% } else { %>

                            <div class="avatar">
                                <%= initials(name) %>
                            </div>

                        <% } %>

                        <div class="user-details">
                            <h3><%= name %></h3>
                            <p><%= date %></p>
                        </div>

                    </div>

                    <% if (!content.isEmpty()) { %>
                        <div class="post-caption"><%= content %></div>
                    <% } %>

                    <% if (!image.isEmpty()) { %>
                        <img class="post-image"
                             src="<%= image %>"
                             alt="Campus post image"
                             loading="lazy">
                    <% } %>

                    <div class="post-footer">
                        <span class="post-action">♡ Like</span>
                        <span class="post-action">▢ Comment</span>
                        <span class="post-action">↗ Share</span>
                    </div>

                </article>

                <% if ((i + 1) % 3 == 0
                       && suggestionIndex < suggestedStudents.size()) { %>

                    <section class="people-section">

                        <div class="people-heading">
                            <h2>✨ People You May Know</h2>
                        </div>

                        <div class="people-list">

                            <% for (int j = 0; j < 3
                                   && suggestionIndex < suggestedStudents.size();
                                   j++, suggestionIndex++) {

                                Map<String, Object> student =
                                    suggestedStudents.get(suggestionIndex);

                                String studentName = safe(student.get("name"));
                                String studentPhoto = safe(student.get("profilePhoto"));
                            %>

                            <div class="person-card">

                                <% if (!studentPhoto.isEmpty()) { %>
                                    <img class="avatar"
                                         src="<%= studentPhoto %>"
                                         alt="Student photo">
                                <% } else { %>
                                    <div class="avatar">
                                        <%= initials(studentName) %>
                                    </div>
                                <% } %>

                                <h3><%= studentName %></h3>

                                <form method="post"
                                      action="<%= context %>/campus-drive/send-request">

                                    <input type="hidden"
                                           name="receiverId"
                                           value="<%= safe(student.get("id")) %>">

                                    <button type="submit" class="request-btn">
                                        + Follow
                                    </button>

                                </form>

                            </div>

                            <% } %>

                        </div>
                    </section>

                <% } %>

                <% } %>

            <% } %>

        </main>

        <aside class="side-card">

            <h2>👥 Discover Students</h2>
            <p>Connect with your college community.</p>

            <% if (suggestedStudents.isEmpty()) { %>

                <p>No new student suggestions available.</p>

            <% } else { %>

                <% for (Map<String, Object> student : suggestedStudents) {

                    String studentName = safe(student.get("name"));
                    String studentPhoto = safe(student.get("profilePhoto"));
                    String email = safe(student.get("email"));
                    String bio = safe(student.get("bio"));
                    String skills = safe(student.get("skills"));
                %>

                <div class="suggestion-card">

                    <div class="student-info">

                        <% if (!studentPhoto.isEmpty()) { %>
                            <img class="avatar"
                                 src="<%= studentPhoto %>"
                                 alt="Student DP">
                        <% } else { %>
                            <div class="avatar">
                                <%= initials(studentName) %>
                            </div>
                        <% } %>

                        <div>
                            <h3><%= studentName %></h3>
                            <p><%= email %></p>
                        </div>

                    </div>

                    <% if (!bio.isEmpty()) { %>
                        <div class="student-bio"><%= bio %></div>
                    <% } %>

                    <% if (!skills.isEmpty()) { %>
                        <div class="student-bio">
                            Skills: <%= skills %>
                        </div>
                    <% } %>

                    <form method="post"
                          action="<%= context %>/campus-drive/send-request">

                        <input type="hidden"
                               name="receiverId"
                               value="<%= safe(student.get("id")) %>">

                        <button type="submit" class="request-btn">
                            + Send Request
                        </button>

                    </form>

                </div>

                <% } %>

            <% } %>

        </aside>

    </div>

</div>

</body>
</html>
