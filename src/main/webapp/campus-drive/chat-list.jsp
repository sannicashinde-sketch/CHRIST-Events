
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List,java.sql.Timestamp,java.text.SimpleDateFormat,java.io.File" %>
<%@ page import="com.college.ChatListServlet.ChatPerson" %>

<%!
    private String esc(String value) {
    if (value == null) return "";

    return value.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
}

   private String imageUrl(String path, String contextPath) {
    if (path == null || path.trim().isEmpty()) return "";

    path = path.trim();

    if (path.startsWith("http://") || path.startsWith("https://")) {
        return path;
    }

    if (path.startsWith(contextPath + "/")) {
        return path;
    }

    if (path.startsWith("/")) {
        return path;
    }

    return contextPath + "/" + path;
}
%>

<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect(request.getContextPath() + "/index.html");
        return;
    }

    String ctx = request.getContextPath();

    List<ChatPerson> people =
        (List<ChatPerson>) request.getAttribute("chatPeople");

    if (people == null) {
        people = java.util.Collections.emptyList();
    }

    SimpleDateFormat timeFormat = new SimpleDateFormat("hh:mm a");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM");
%>


<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Campus Drive | Chats</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: 'Poppins', sans-serif;
}

body {
    min-height: 100vh;
    background: linear-gradient(135deg, #f6f1ff, #eee8fa, #faf8ff);
    color: #302047;
    padding: 35px 18px;
}

.chat-page {
    max-width: 950px;
    min-height: 650px;
    margin: auto;
    background: rgba(255,255,255,.88);
    border: 1px solid white;
    border-radius: 25px;
    box-shadow: 0 15px 50px rgba(65,35,100,.12);
    overflow: hidden;
}

.header {
    padding: 28px 32px;
    background: linear-gradient(120deg, #39205f, #7542c5, #a477f5);
    color: white;
}

.header-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
}

.header h1 {
    font-size: 25px;
}

.header p {
    color: #eee5ff;
    font-size: 13px;
    margin-top: 5px;
}

.back {
    color: white;
    text-decoration: none;
    background: rgba(255,255,255,.15);
    padding: 10px 16px;
    border-radius: 12px;
    font-size: 13px;
}

.search-area {
    padding: 22px 28px 10px;
}

.search {
    width: 100%;
    padding: 14px 18px;
    border: 1px solid #e8def5;
    border-radius: 14px;
    outline: none;
    background: #faf8ff;
    font-size: 14px;
}

.search:focus {
    border-color: #9365dc;
    box-shadow: 0 0 0 3px #9365dc18;
}

.section-title {
    padding: 18px 30px;
    font-size: 15px;
    font-weight: 700;
    color: #76539e;
}

.chat-list {
    padding: 0 18px 22px;
}

.chat-person {
    display: flex;
    align-items: center;
    gap: 16px;
    padding: 16px 14px;
    border-bottom: 1px solid #f0eaf7;
    text-decoration: none;
    color: inherit;
    transition: .2s;
    border-radius: 14px;
}

.chat-person:hover {
    background: #f7f2ff;
    transform: translateX(3px);
}

.avatar {
    width: 58px;
    height: 58px;
    flex-shrink: 0;
    border-radius: 50%;
    object-fit: cover;
    background: linear-gradient(135deg,#c8a9f4,#8e64d4);
    border: 3px solid white;
    box-shadow: 0 3px 12px #7542c525;
}

.avatar-fallback {
    display: flex;
    justify-content: center;
    align-items: center;
    color: white;
    font-size: 23px;
    font-weight: 600;
}

.person-info {
    flex: 1;
    min-width: 0;
}

.person-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 12px;
}

.person-name {
    font-size: 15px;
    font-weight: 600;
    color: #382354;
}

.chat-time {
    color: #998ba9;
    font-size: 11px;
    white-space: nowrap;
}

.last-message {
    margin-top: 5px;
    font-size: 12px;
    color: #887c97;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

.arrow {
    color: #a78acb;
    font-size: 22px;
}

.empty {
    text-align: center;
    padding: 75px 20px;
}

.empty-icon {
    font-size: 55px;
    margin-bottom: 15px;
}

.empty h2 {
    font-size: 20px;
    margin-bottom: 8px;
}

.empty p {
    color: #8c809a;
    font-size: 13px;
    line-height: 1.8;
}

@media(max-width:600px) {
    body {
        padding: 10px;
    }

    .chat-page {
        border-radius: 18px;
    }

    .header {
        padding: 23px 19px;
    }

    .header h1 {
        font-size: 21px;
    }

    .search-area {
        padding: 18px 15px 8px;
    }

    .chat-list {
        padding: 0 8px 15px;
    }

    .chat-person {
        gap: 12px;
        padding: 14px 9px;
    }

    .avatar {
        width: 50px;
        height: 50px;
    }
}
</style>
</head>

<body>

<div class="chat-page">

    <header class="header">
    
<div class="header-top">
    <div>
        <h1>💬 Campus Chats</h1>
        <p>Your connections, conversations and memories.</p>
    </div>

    <div style="display:flex; gap:10px; align-items:center;">
        <a class="back" href="<%= ctx %>/campus-drive/profile">
            ← My Profile
        </a>

        <a class="back" href="<%= ctx %>/dashboard.jsp">
            ← Dashboard
        </a>
    </div>
</div>

    </header>

    <div class="search-area">
        <input
            type="text"
            class="search"
            id="chatSearch"
            placeholder="🔍 Search people..."
            oninput="filterChats()">
    </div>

    <div class="section-title">
        MY CONNECTIONS · <%= people.size() %>
    </div>

    <div class="chat-list" id="chatList">

        <% if (people.isEmpty()) { %>

            <div class="empty">
                <div class="empty-icon">💜</div>
                <h2>No conversations yet</h2>
                <p>
                    Once you connect with other students,<br>
                    they will appear here.
                </p>
            </div>

        <% } else { %>

            <% for (ChatPerson person : people) {
                String photo = imageUrl(person.getPhoto(), ctx);
                String lastMessage = person.getLastMessage();
                String preview;

                if (lastMessage != null && !lastMessage.trim().isEmpty()) {
                    preview = lastMessage;
                } else if (person.getImagePath() != null &&
                           !person.getImagePath().trim().isEmpty()) {
                    preview = "📷 Photo";
                } else {
                    preview = "Start a conversation 💜";
                }

                Timestamp sentAt = person.getSentAt();
                String time = "";

                if (sentAt != null) {
                    java.util.Date messageDate = new java.util.Date(sentAt.getTime());
                    java.util.Date today = new java.util.Date();

                    if (new java.text.SimpleDateFormat("yyyyMMdd").format(messageDate)
                            .equals(new java.text.SimpleDateFormat("yyyyMMdd").format(today))) {
                        time = timeFormat.format(messageDate);
                    } else {
                        time = dateFormat.format(messageDate);
                    }
                }
            %>

            <a class="chat-person"
               href="<%= ctx %>/campus-drive/chat?with=<%= person.getId() %>">

                <% if (!photo.isEmpty()) { %>
                    <img class="avatar"
                         src="<%= esc(photo) %>"
                         alt="<%= esc(person.getName()) %>"
                         onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">

                    <div class="avatar avatar-fallback"
                         style="display:none;">
                        <%= esc(person.getName().substring(0,1).toUpperCase()) %>
                    </div>
                <% } else { %>
                    <div class="avatar avatar-fallback">
                        <%= esc(person.getName().substring(0,1).toUpperCase()) %>
                    </div>
                <% } %>

                <div class="person-info">
                    <div class="person-top">
                        <span class="person-name">
                            <%= esc(person.getName()) %>
                        </span>

                        <span class="chat-time">
                            <%= esc(time) %>
                        </span>
                    </div>

                    <div class="last-message">
                        <%= esc(preview) %>
                    </div>
                </div>

                <span class="arrow">›</span>
            </a>

            <% } %>

        <% } %>

        <div class="empty" id="noSearchResults" style="display:none;">
            No matching students found.
        </div>

    </div>
</div>

<script>
function filterChats() {
    const search = document.getElementById("chatSearch")
        .value.toLowerCase();

    const chats = document.querySelectorAll(".chat-person");
    let visible = 0;

    chats.forEach(chat => {
        const match = chat.innerText.toLowerCase().includes(search);
        chat.style.display = match ? "flex" : "none";
        if (match) visible++;
    });

    document.getElementById("noSearchResults").style.display =
        visible === 0 && chats.length > 0 ? "block" : "none";
}
</script>

</body>
</html>
