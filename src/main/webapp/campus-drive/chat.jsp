
<%@ page import="java.util.*,java.sql.Timestamp" %>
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
    Integer myId = (Integer) session.getAttribute("studentId");

    if (myId == null) {
        response.sendRedirect(request.getContextPath() + "/index.html");
        return;
    }

    Integer otherId = (Integer) request.getAttribute("otherStudentId");

    if (otherId == null) {
        response.sendError(404);
        return;
    }

    String ctx = request.getContextPath();
    String partnerName = (String) request.getAttribute("otherStudentName");
    String partnerPhoto = (String) request.getAttribute("otherStudentPhoto");
    String wallpaper = (String) request.getAttribute("wallpaper");

    if (partnerName == null) partnerName = "Student";
    if (wallpaper == null) wallpaper = "lavender";

    List<Map<String, Object>> messages =
        (List<Map<String, Object>>) request.getAttribute("messages");

    if (messages == null) messages = new ArrayList<>();

    String photoUrl = (partnerPhoto == null || partnerPhoto.trim().isEmpty())
        ? ""
        : partnerPhoto;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Campus Drive | Chat</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Arial, sans-serif;
    background: #f7f3fc;
    color: #33234a;
    min-height: 100vh;
}

.navbar {
    height: 70px;
    background: white;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 0 5%;
    box-shadow: 0 3px 18px rgba(65, 35, 95, .07);
}

.brand {
    font-size: 23px;
    font-weight: 800;
    color: #7546a8;
}

.nav-links {
    display: flex;
    gap: 25px;
}

.nav-links a {
    text-decoration: none;
    color: #665576;
    font-weight: 600;
    font-size: 14px;
}

.nav-links a:hover {
    color: #8755bc;
}

.back-link {
    color: #8051ad;
    text-decoration: none;
    font-weight: 700;
}

.page {
    max-width: 1250px;
    margin: 30px auto;
    padding: 0 20px;
}

.chat-shell {
    display: grid;
    grid-template-columns: 300px 1fr;
    height: 690px;
    max-height: calc(100vh - 130px);
    min-height: 500px;
    background: white;
    border-radius: 22px;
    overflow: hidden;
    box-shadow: 0 12px 45px rgba(65, 35, 95, .10);
}

/* SIDEBAR */

.sidebar {
    background: #fbf9fe;
    border-right: 1px solid #eee6f6;
    padding: 25px 20px;
}

.sidebar h2 {
    color: #67418e;
    font-size: 21px;
    margin-bottom: 8px;
}

.sidebar-subtitle {
    font-size: 13px;
    color: #9889a5;
    margin-bottom: 25px;
}

.search-box {
    width: 100%;
    padding: 13px 15px;
    border: 1px solid #eee5f5;
    border-radius: 12px;
    outline: none;
    background: white;
    margin-bottom: 25px;
}

.search-box:focus {
    border-color: #b695d9;
}

.side-label {
    color: #a18caf;
    font-size: 11px;
    font-weight: 800;
    letter-spacing: 1.3px;
    margin-bottom: 14px;
}

.contact {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 13px 10px;
    border-radius: 13px;
    background: #f0e8fa;
}

.avatar {
    width: 43px;
    height: 43px;
    border-radius: 50%;
    object-fit: cover;
    background: #e6d8f5;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #70469b;
    font-size: 17px;
    font-weight: bold;
    flex-shrink: 0;
}

.contact-name {
    font-weight: 700;
    font-size: 14px;
    color: #553a70;
}

.contact-status {
    color: #a08eaf;
    font-size: 11px;
    margin-top: 4px;
}

/* CHAT AREA */

.chat-area {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
    position: relative;
}

.chat-header {
    height: 83px;
    padding: 15px 23px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-bottom: 1px solid #f0eaf5;
    background: white;
}

.partner {
    display: flex;
    align-items: center;
    gap: 13px;
    min-width: 0;
}

.partner-info h3 {
    font-size: 16px;
    color: #51376b;
}

.partner-info p {
    color: #a18caf;
    font-size: 12px;
    margin-top: 5px;
}

.header-actions {
    display: flex;
    gap: 9px;
}

.icon-btn {
    border: none;
    width: 39px;
    height: 39px;
    border-radius: 12px;
    background: #f5effb;
    color: #76519a;
    font-size: 18px;
    cursor: pointer;
    transition: .2s;
}

.icon-btn:hover {
    background: #e9dcf7;
    transform: translateY(-2px);
}

/* WALLPAPERS */

.messages {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
    padding: 25px;
    display: flex;
    flex-direction: column;
    gap: 16px;
    background-size: cover;
    background-position: center;
    background-attachment: local;
    scroll-behavior: smooth;
}
.wallpaper-lavender {
    background-color: #f5effb;
    background-image: radial-gradient(#d9c6ed 0.7px, transparent 0.7px);
    background-size: 20px 20px;
}

.wallpaper-blossom {
    background-color: #fff0f5;
    background-image: radial-gradient(#efc4d7 0.7px, transparent 0.7px);
    background-size: 22px 22px;
}

.wallpaper-cloud {
    background-color: #eef5ff;
    background-image: radial-gradient(#c6d9f3 0.7px, transparent 0.7px);
    background-size: 22px 22px;
}

.wallpaper-stars {
    background-color: #eee9fa;
    background-image: radial-gradient(#bca6df 1px, transparent 1px);
    background-size: 25px 25px;
}

.wallpaper-minimal {
    background: #f8f7f5;
}

.date-label {
    align-self: center;
    padding: 7px 15px;
    border-radius: 20px;
    background: rgba(255,255,255,.85);
    color: #9987a8;
    font-size: 11px;
    font-weight: 700;
    margin-bottom: 5px;
}
.message-row {
    display: flex;
    width: 100%;
    height: fit-content;
    min-height: 0;
    flex: 0 0 auto;
    align-items: flex-start;
}

.message-row.mine {
    justify-content: flex-end;
}

.message-row.theirs {
    justify-content: flex-start;
}

.bubble {
    display: inline-flex !important;
    flex-direction: column !important;
    align-items: flex-start !important;
    justify-content: flex-start !important;
    flex: 0 1 auto !important;
    width: max-content !important;
    min-width: 0 !important;
    max-width: min(75%, 520px) !important;
    height: auto !important;
    min-height: 0 !important;
    padding: 9px 13px !important;
    margin: 0 !important;
    border-radius: 14px;
    font-size: 14px;
    line-height: 1.4;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
    text-align: left !important;
    box-shadow: 0 2px 6px rgba(65, 35, 95, .05);
}

.bubble .message-time {
    align-self: flex-end !important;
    margin-top: 5px !important;
    font-size: 10px;
}

.mine .bubble {
    background: linear-gradient(135deg, #a77bd0, #8052b0);
    color: white;
    border-bottom-right-radius: 5px;
}

.theirs .bubble {
    background: white;
    color: #4e3d60;
    border-bottom-left-radius: 5px;
}

.bubble img {
    display: block;
    max-width: 100%;
    max-height: 260px;
    border-radius: 11px;
    margin-bottom: 7px;
    cursor: pointer;
}
.message-time {
    display: block;
    width: fit-content;
    align-self: flex-end;
    font-size: 10px;
    opacity: .72;
    margin-top: 5px;
    text-align: right;
}

.message-text {
    display: inline;
    width: auto;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
}
/* COMPOSER */

.composer {
    background: white;
    border-top: 1px solid #f0eaf5;
    padding: 15px 20px;
}

.preview {
    display: none;
    margin-bottom: 10px;
    position: relative;
    width: fit-content;
}

.preview img {
    width: 75px;
    height: 75px;
    border-radius: 12px;
    object-fit: cover;
}

.remove-preview {
    position: absolute;
    top: -8px;
    right: -8px;
    border: none;
    border-radius: 50%;
    background: #71449a;
    color: white;
    width: 22px;
    height: 22px;
    cursor: pointer;
}

.composer-row {
    display: flex;
    align-items: center;
    gap: 10px;
}

.attach-btn, .emoji-btn {
    border: none;
    background: #f5effb;
    color: #8255aa;
    font-size: 20px;
    width: 42px;
    height: 42px;
    border-radius: 12px;
    cursor: pointer;
    flex-shrink: 0;
}

.message-input {
    flex: 1;
    min-width: 0;
    min-height: 42px;
    max-height: 120px;
    resize: none;
    overflow-y: auto;
    border: 1px solid #eee5f5;
    border-radius: 12px;
    padding: 10px 13px;
    outline: none;
    font-family: inherit;
    font-size: 14px;
    line-height: 1.4;
    white-space: pre-wrap;
}

.message-input:focus {
    border-color: #b18bd5;
}

.message-input:focus {
    border-color: #b18bd5;
}

.send-btn {
    border: none;
    border-radius: 13px;
    padding: 13px 21px;
    background: linear-gradient(135deg, #a77bd0, #8052b0);
    color: white;
    font-weight: 700;
    cursor: pointer;
    transition: .2s;
}

.send-btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 5px 14px #8052b044;
}

.empty-chat {
    text-align: center;
    margin: auto;
    color: #9a87aa;
    line-height: 2;
}

.empty-chat .heart {
    font-size: 38px;
}

/* WALLPAPER PANEL */

.wallpaper-panel {
    display: none;
    position: absolute;
    right: 6%;
    top: 125px;
    z-index: 5;
    width: 230px;
    padding: 17px;
    border-radius: 16px;
    background: white;
    box-shadow: 0 8px 35px rgba(50,20,80,.18);
}

.wallpaper-panel.show {
    display: block;
}

.wallpaper-panel h4 {
    color: #644283;
    margin-bottom: 12px;
}

.wallpaper-option {
    width: 100%;
    padding: 11px;
    margin-bottom: 7px;
    border: 1px solid #eee5f5;
    border-radius: 10px;
    background: #faf7fd;
    color: #67468b;
    text-align: left;
    cursor: pointer;
}

.wallpaper-option:hover {
    background: #eee3f8;
}

@media(max-width: 750px) {
    .page {
        margin: 12px auto;
        padding: 0 8px;
    }

    .chat-shell {
        grid-template-columns: 1fr;
        height: calc(100vh - 95px);
        max-height: none;
        min-height: 0;
        border-radius: 15px;
    }

    .sidebar {
        display: none;
    }

    .navbar {
        height: 58px;
        padding: 0 15px;
    }

    .nav-links {
        gap: 12px;
    }

    .nav-links a {
        font-size: 12px;
    }

    .brand {
        font-size: 18px;
    }

    .chat-header {
        padding: 12px;
        height: 72px;
    }

    .messages {
        padding: 15px 10px;
    }

    .composer {
        padding: 10px;
    }

    .composer-row {
        gap: 6px;
    }

    .send-btn {
        padding: 12px;
    }

    .message-input {
        padding: 12px 9px;
    }

    .bubble {
        max-width: 88%;
    }
}
/* FIX: Compact WhatsApp-style message bubbles */

.messages {
    display: flex;
    flex-direction: column;
    justify-content: flex-start;
    align-items: stretch;
    gap: 12px;
}

.message-row {
    display: flex;
    flex: 0 0 auto;
    width: 100%;
    height: auto !important;
    min-height: 0 !important;
    align-items: flex-start !important;
}

.message-row.mine {
    justify-content: flex-end;
}

.message-row.theirs {
    justify-content: flex-start;
}

.message-row .bubble {
    display: block !important;
    flex: 0 0 auto !important;
    width: fit-content !important;
    height: auto !important;
    min-height: 0 !important;
    max-height: none !important;
    align-self: flex-start !important;
    max-width: min(75%, 520px);
    padding: 10px 13px;
    line-height: 1.5;
    white-space: pre-wrap;
    overflow-wrap: anywhere;
    text-align: left;
}
.message-row {
    display: flex !important;
    width: 100%;
    align-items: flex-start !important;
}

.message-row .bubble {
    display: inline-flex !important;
    flex-direction: column !important;
    align-items: flex-start !important;
    width: fit-content !important;
    max-width: min(75%, 520px) !important;
    height: auto !important;
    min-height: 0 !important;
    flex: 0 1 auto !important;
}
</style>
</head>

<body>

<nav class="navbar">
    <div class="brand">Campus Drive 💜</div>

    <div class="nav-links">
        <a href="<%= ctx %>/campus-drive/profile">Profile</a>
        <a href="<%= ctx %>/campus-drive/connections">Connections</a>
        <a href="<%= ctx %>/logout">Logout</a>
    </div>
</nav>

<div class="page">

<div class="chat-shell">

    <aside class="sidebar">

        <h2>Messages ✨</h2>
        <p class="sidebar-subtitle">Your little corner of connection</p>

        <input class="search-box"
               type="text"
               placeholder="Search conversations..."
               disabled>

        <p class="side-label">CURRENT CONVERSATION</p>

        <div class="contact">

            <% if (!photoUrl.isEmpty()) { %>
                <img class="avatar"
                     src="<%= esc(photoUrl) %>"
                     alt="Profile photo">
            <% } else { %>
                <div class="avatar">
                    <%= esc(partnerName.substring(0, 1).toUpperCase()) %>
                </div>
            <% } %>

            <div>
                <div class="contact-name"><%= esc(partnerName) %></div>
                <div class="contact-status">Your connection 💜</div>
            </div>

        </div>

    </aside>

    <main class="chat-area">

        <header class="chat-header">

            <div class="partner">

                <% if (!photoUrl.isEmpty()) { %>
                    <img class="avatar"
                         src="<%= esc(photoUrl) %>"
                         alt="Profile photo">
                <% } else { %>
                    <div class="avatar">
                        <%= esc(partnerName.substring(0, 1).toUpperCase()) %>
                    </div>
                <% } %>

                <div class="partner-info">
                    <h3><%= esc(partnerName) %></h3>
                    <p>Student ID: <%= otherId %> · Connected</p>
                </div>

            </div>

            <div class="header-actions">

                <button class="icon-btn"
                        type="button"
                        onclick="toggleWallpaper()"
                        title="Change wallpaper">🎨</button>

                <a class="icon-btn"
                   href="<%= ctx %>/campus-drive/student-profile?id=<%= otherId %>"
                   style="display:flex;align-items:center;justify-content:center;text-decoration:none;"
                   title="View profile">👤</a>

            </div>

        </header>

        <div class="wallpaper-panel" id="wallpaperPanel">

            <h4>Chat wallpaper ✨</h4>

            <button class="wallpaper-option"
                    type="button"
                    onclick="changeWallpaper('lavender')">💜 Lavender</button>

            <button class="wallpaper-option"
                    type="button"
                    onclick="changeWallpaper('blossom')">🌸 Blossom</button>

            <button class="wallpaper-option"
                    type="button"
                    onclick="changeWallpaper('cloud')">☁️ Cloud</button>

            <button class="wallpaper-option"
                    type="button"
                    onclick="changeWallpaper('stars')">⭐ Starry</button>

            <button class="wallpaper-option"
                    type="button"
                    onclick="changeWallpaper('minimal')">🤍 Minimal</button>

        </div>

        <div class="messages wallpaper-<%= esc(wallpaper) %>" id="messages">

            <% if (messages.isEmpty()) { %>

                <div class="empty-chat">
                    <div class="heart">💜</div>
                    <h3>It's a fresh conversation!</h3>
                    <p>Say hello and make someone's day ✨</p>
                </div>

            <% } else { %>

                <% for (Map<String, Object> msg : messages) {

                    int sender = ((Number) msg.get("senderId")).intValue();
                    boolean mine = sender == myId;

                    String text = (String) msg.get("message");
                    String image = (String) msg.get("imagePath");
                    Timestamp sentAt = (Timestamp) msg.get("sentAt");

                    String time = sentAt == null
                        ? ""
                        : new java.text.SimpleDateFormat("hh:mm a").format(sentAt);
                %>

                   <div class="message-row <%= mine ? "mine" : "theirs" %>">
    <div class="bubble">

        <% if (image != null && !image.trim().isEmpty()) { %>
            <img src="<%= esc(image) %>"
                 alt="Shared photo"
                 onclick="window.open(this.src, '_blank')">
        <% } %>

        <% if (text != null && !text.isEmpty()) { %>
            <span class="message-text"><%= esc(text) %></span>
        <% } %>

        <span class="message-time"><%= esc(time) %></span>

    </div>
                    </div>

                <% } %>

            <% } %>

        </div>

        <form class="composer"
              id="chatForm"
              method="post"
              action="<%= ctx %>/campus-drive/chat"
              enctype="multipart/form-data">

            <input type="hidden" name="with" value="<%= otherId %>">
            <input type="hidden" name="action" value="send">

            <div class="preview" id="preview">
                <img id="previewImage" src="" alt="Photo preview">
                <button class="remove-preview"
                        type="button"
                        onclick="removePhoto()">×</button>
            </div>

            <div class="composer-row">

                <label class="attach-btn"
                       for="chatImage"
                       title="Attach photo"
                       style="display:flex;align-items:center;justify-content:center;">📎</label>

                <input type="file"
                       id="chatImage"
                       name="chatImage"
                       accept="image/jpeg,image/png,image/webp,image/gif"
                       hidden>

                <button class="emoji-btn"
                        type="button"
                        onclick="addEmoji()"
                        title="Add emoji">😊</button>

            <textarea class="message-input"
          id="messageInput"
          name="message"
          placeholder="Write something lovely..."
          maxlength="10000"
          rows="1"></textarea>

                <button class="send-btn" type="submit">Send ➤</button>

            </div>

        </form>

    </main>

</div>
</div>

<script>
const messagesBox = document.getElementById("messages");
const imageInput = document.getElementById("chatImage");
const preview = document.getElementById("preview");
const previewImage = document.getElementById("previewImage");
const messageInput = document.getElementById("messageInput");

messageInput.addEventListener("input", function() {
    this.style.height = "auto";
    this.style.height =
        Math.min(this.scrollHeight, 120) + "px";
});
messageInput.addEventListener("keydown", function(e) {
    if (e.key === "Enter" && e.ctrlKey) {
        e.preventDefault();
        document.getElementById("chatForm").requestSubmit();
    }
});

// Automatically expand the message box
function resizeMessageInput() {
    messageInput.style.height = "auto";
    messageInput.style.height =
        Math.min(messageInput.scrollHeight, 120) + "px";
}

messageInput.addEventListener("input", resizeMessageInput);

messageInput.addEventListener("keydown", function(e) {
    if (e.key === "Enter" && e.ctrlKey) {
        e.preventDefault();
        document.getElementById("chatForm").requestSubmit();
    }
});

messagesBox.scrollTop = messagesBox.scrollHeight;

function toggleWallpaper() {
    document.getElementById("wallpaperPanel")
        .classList.toggle("show");
}

function changeWallpaper(name) {

    const form = document.createElement("form");
    form.method = "POST";
    form.action = "<%= ctx %>/campus-drive/chat";

    const fields = {
        with: "<%= otherId %>",
        action: "wallpaper",
        wallpaper: name
    };

    Object.keys(fields).forEach(key => {
        const input = document.createElement("input");
        input.type = "hidden";
        input.name = key;
        input.value = fields[key];
        form.appendChild(input);
    });

    document.body.appendChild(form);
    form.submit();
}

imageInput.addEventListener("change", function() {

    const file = this.files[0];

    if (!file) {
        removePhoto();
        return;
    }

    if (file.size > 5 * 1024 * 1024) {
        alert("Please choose a photo under 5 MB.");
        removePhoto();
        return;
    }

    if (!file.type.startsWith("image/")) {
        alert("Please choose an image.");
        removePhoto();
        return;
    }

    previewImage.src = URL.createObjectURL(file);
    preview.style.display = "block";
});

function removePhoto() {
    imageInput.value = "";
    previewImage.src = "";
    preview.style.display = "none";
}

function addEmoji() {

    const emojis = [" 💜 ", " 😊 ", " 😂 ", " 🥹 ", " ❤️ ",
                    " ✨ ", " 🌸 ", " 🫶 ", " 😍 ", " 🎀 "];

    const emoji = emojis[Math.floor(Math.random() * emojis.length)];

    const start = messageInput.selectionStart;
    const end = messageInput.selectionEnd;
    const oldText = messageInput.value;

    messageInput.value =
        oldText.substring(0, start) +
        emoji +
        oldText.substring(end);

    messageInput.focus();
    messageInput.selectionStart =
        messageInput.selectionEnd = start + emoji.length;
}

document.getElementById("chatForm").addEventListener("submit", function(e) {

    const message = messageInput.value.trim();
    const photo = imageInput.files.length > 0;

    if (!message && !photo) {
        e.preventDefault();
        messageInput.focus();
        return;
    }
});

</script>

</body>
</html>
