
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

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
    if (session.getAttribute("studentId") == null ||
        session.getAttribute("studentName") == null) {
        response.sendRedirect(request.getContextPath() + "/index.html");
        return;
    }

    String name = (String) request.getAttribute("studentName");
    String email = (String) request.getAttribute("studentEmail");
    String bio = (String) request.getAttribute("bio");
    String photo = (String) request.getAttribute("profilePhoto");
    String cover = (String) request.getAttribute("coverPhoto");
    String skills = (String) request.getAttribute("skills");
    String interests = (String) request.getAttribute("interests");

    int postCount = request.getAttribute("postCount") == null
        ? 0 : (Integer) request.getAttribute("postCount");

    int connectionCount = request.getAttribute("connectionCount") == null
        ? 0 : (Integer) request.getAttribute("connectionCount");

    int skillCount = request.getAttribute("skillCount") == null
        ? 0 : (Integer) request.getAttribute("skillCount");

    List<Map<String,Object>> posts =
        (List<Map<String,Object>>) request.getAttribute("posts");

    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.min.css">

<script src="https://cdnjs.cloudflare.com/ajax/libs/cropperjs/1.6.2/cropper.min.js"></script>

<title>Campus Drive | My Profile</title>

<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    background: #f5f2fa;
    color: #30283d;
}

header {
    background: white;
    height: 72px;
    padding: 0 6%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    box-shadow: 0 2px 12px #00000010;
    position: sticky;
    top: 0;
    z-index: 10;
}

.logo {
    color: #7041b8;
    font-size: 24px;
    font-weight: bold;
}

nav {
    display: flex;
    gap: 25px;
}

nav a {
    text-decoration: none;
    color: #555;
    font-weight: 600;
}

nav a.active, nav a:hover {
    color: #7041b8;
}

.container {
    max-width: 1050px;
    margin: 35px auto;
    padding: 0 18px;
}

.card {
    background: white;
    border-radius: 15px;
    overflow: hidden;
    box-shadow: 0 4px 18px #0000000b;
    margin-bottom: 25px;
}

.cover {
    height: 210px;
    background: linear-gradient(120deg,#4d267d,#a77be2);
    background-size: cover;
    background-position: center;
}

.profile-content {
    padding: 0 30px 28px;
}

.profile-picture {
    width: 120px;
    height: 120px;
    margin-top: -60px;
    border-radius: 50%;
    border: 5px solid white;
    background: #eee5fa;
    object-fit: cover;
    position: relative;
}

.profile-heading {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 15px;
    margin-top: 12px;
}

h2 {
    font-size: 25px;
}

.subtitle {
    color: #777;
    margin-top: 7px;
    font-size: 14px;
}

button, .button {
    background: #7041b8;
    color: white;
    border: none;
    border-radius: 8px;
    padding: 11px 20px;
    cursor: pointer;
    font-weight: bold;
    text-decoration: none;
}

button:hover, .button:hover {
    background: #542b91;
}

.stats {
    display: flex;
    gap: 50px;
    margin-top: 25px;
}

.stat strong {
    display: block;
    color: #7041b8;
    font-size: 22px;
}

.stat span {
    color: #777;
    font-size: 13px;
}

.bio {
    margin-top: 22px;
    line-height: 1.6;
    color: #555;
}

.details {
    margin-top: 15px;
    color: #555;
    line-height: 1.8;
}

.content-card {
    background: white;
    border-radius: 15px;
    padding: 25px;
    margin-bottom: 25px;
    box-shadow: 0 4px 18px #0000000b;
}

.content-card h3 {
    margin-bottom: 18px;
}

.post {
    border-top: 1px solid #eee;
    padding: 20px 0;
}

.post p {
    line-height: 1.6;
    white-space: pre-wrap;
}

.post img {
    width: 100%;
    max-height: 450px;
    object-fit: contain;
    margin-top: 15px;
    border-radius: 10px;
    background: #f5f2fa;
}

.post small {
    display: block;
    color: #888;
    margin-top: 12px;
}

.edit-form {
    display: none;
    margin-top: 25px;
    border-top: 1px solid #eee;
    padding-top: 20px;
}

.edit-form.show {
    display: block;
}

label {
    display: block;
    margin: 15px 0 7px;
    font-weight: bold;
}

input, textarea {
    width: 100%;
    padding: 12px;
    border: 1px solid #ddd;
    border-radius: 8px;
    font-size: 14px;
}

textarea {
    min-height: 90px;
    resize: vertical;
}

input[type=file] {
    border: none;
    padding-left: 0;
}

.empty {
    text-align: center;
    padding: 35px;
    color: #888;
}

@media(max-width:650px) {
    header {
        height: auto;
        padding: 18px;
        flex-direction: column;
        gap: 17px;
    }

    nav {
        flex-wrap: wrap;
        justify-content: center;
        gap: 15px;
    }

    .profile-content {
        padding: 0 18px 22px;
    }

    .cover {
        height: 145px;
    }

    .stats {
        gap: 25px;
    }
}
/* Create Post Popup */
.post-modal {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.75);
    z-index: 9999;
    justify-content: center;
    align-items: center;
    padding: 20px;
}

.post-modal.show {
    display: flex;
}

.post-editor {
    background: #fff;
    color: #222;
    width: 100%;
    max-width: 950px;
    max-height: 90vh;
    overflow-y: auto;
    border-radius: 14px;
    padding: 20px;
}

.editor-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    margin-bottom: 20px;
}

.editor-header button,
.editor-buttons button {
    border: none;
    border-radius: 8px;
    padding: 10px 15px;
    cursor: pointer;
    background: #54218c;
    color: white;
}

.editor-body {
    display: grid;
    grid-template-columns: 1.3fr 1fr;
    gap: 20px;
}

.editor-image-area {
    min-height: 300px;
    background: #f1eff5;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
}

#editorImage {
    display: block;
    max-width: 100%;
    max-height: 60vh;
}

.editor-controls {
    display: flex;
    flex-direction: column;
    gap: 10px;
}

.editor-controls input,
.editor-controls select,
.editor-controls textarea {
    width: 100%;
    padding: 9px;
    box-sizing: border-box;
}

.editor-buttons {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
}

@media (max-width: 650px) {
    .editor-body {
        grid-template-columns: 1fr;
    }
}
</style>
</head>

<body>

<header>
    <div class="logo">CAMPUS DRIVE</div>

   
<nav>
    <a href="<%= context %>/campus-drive/profile" class="active">My Profile</a>
    <a href="<%= context %>/campus-drive/connections">Connections</a>
    <a href="<%= context %>/campus-drive/chat-list">Chats</a>
    <a href="<%= context %>/campus-drive/feed">Posts</a>
    <a href="<%= context %>/dashboard.jsp">🏠 Return to Dashboard</a>
    <a href="<%= context %>/logout">🚪 Logout</a>
</nav>

</header>

<main class="container">

    <section class="card">

        <div class="cover"
             <% if (cover != null && !cover.isBlank()) { %>
             style="background-image:url('<%= esc(cover) %>')"
             <% } %>>
        </div>

        <div class="profile-content">

            <% if (photo != null && !photo.isBlank()) { %>
                <img class="profile-picture"
                     src="<%= esc(photo) %>" alt="Profile picture">
            <% } else { %>
                <div class="profile-picture"
                     style="display:flex;align-items:center;justify-content:center;font-size:45px;">
                    👤
                </div>
            <% } %>

            <div class="profile-heading">
                <div>
                    <h2><%= esc(name) %></h2>
                    <p class="subtitle">
                        Student ID: <%= session.getAttribute("studentId") %>
                    </p>
                    <p class="subtitle">
                        CHRIST College, Pune · Student
                    </p>
                </div>

                <button type="button" onclick="toggleEdit()">
                    Edit Profile
                </button>
            </div>

            <div class="stats">
                <div class="stat">
                    <strong><%= postCount %></strong>
                    <span>Posts</span>
                </div>

                <div class="stat">
                    <strong><%= connectionCount %></strong>
                    <span>Connections</span>
                </div>

                <div class="stat">
                    <strong><%= skillCount %></strong>
                    <span>Skills</span>
                </div>
            </div>

            <p class="bio">
                <%= bio == null || bio.isBlank()
                    ? "Welcome to Campus Drive! Tell other students about yourself."
                    : esc(bio) %>
            </p>

            <div class="details">
                <p><b>Email:</b> <%= esc(email) %></p>
                <p><b>Skills:</b> <%= esc(skills) %></p>
                <p><b>Interests:</b> <%= esc(interests) %></p>
            </div>

            <form class="edit-form"
                  id="editForm"
                  method="post"
                  action="<%= context %>/campus-drive/profile"
                  enctype="multipart/form-data">

                <h3>Edit Your Profile</h3>

                <label>Profile Picture</label>
                <input type="file" name="profilePhoto"
                       accept="image/jpeg,image/png,image/webp">

                <label>Cover Photo</label>
                <input type="file" name="coverPhoto"
                       accept="image/jpeg,image/png,image/webp">

                <label>Bio</label>
                <textarea name="bio"><%= esc(bio) %></textarea>

                <label>Skills (separate with commas)</label>
                <input type="text" name="skills"
                       value="<%= esc(skills) %>"
                       placeholder="Java, Python, SQL">

                <label>Interests</label>
                <input type="text" name="interests"
                       value="<%= esc(interests) %>"
                       placeholder="AI, Coding, Sports">

                <br><br>

                <button type="submit">Save Changes</button>
                <button type="button"
                        onclick="toggleEdit()"
                        style="background:#777;">
                    Cancel
                </button>
            </form>

        </div>
    </section>

    <section class="content-card">
        <h3>My Posts</h3>
        <button type="button" onclick="openPostEditor()">
    + Create Post
</button>

        <% if (posts == null || posts.isEmpty()) { %>
            <div class="empty">
                <h3>No posts yet</h3>
                <p>Your shared posts will appear here.</p>
            </div>
        <% } else { %>

            <% for (Map<String,Object> post : posts) { %>

                <article class="post">
                    <p><%= esc(post.get("content")) %></p>

                  <% if (post.get("image_path") != null &&
       !post.get("image_path").toString().isBlank()) { %>

    <img src="<%= esc(post.get("image_path")) %>"
         alt="Post image">

<% } %>
<form action="<%= request.getContextPath() %>/campus-drive/delete-post"
      method="POST"
      onsubmit="return confirm('Are you sure you want to delete this post?');">

    <input type="hidden" name="postId"
           value="<%= post.get("id") %>">

    <button type="submit" class="delete-post-btn">
        Delete Post
    </button>
</form>

                    <small>
    Posted: <%= esc(post.get("created_at")) %>
</small>
                </article>

            <% } %>

        <% } %>
    </section>

</main>

<!-- Create Post Popup -->
<div id="postModal" class="post-modal">
    <div class="post-editor">

        <div class="editor-header">
            <button type="button" onclick="closePostEditor()">✕</button>
            <h3>Create New Post</h3>
            <button type="button" onclick="publishPost()">Publish</button>
        </div>

        <div class="editor-body">
            <div class="editor-image-area">
                <img id="editorImage" alt="Image preview">
            </div>

            <div class="editor-controls">
                <label>Select Photo</label>
                <input type="file" id="postImage" accept="image/*">

                <label>Crop Ratio</label>
                <select id="cropRatio" onchange="changeCropRatio()">
                    <option value="NaN">Free</option>
                    <option value="1">Square (1:1)</option>
                    <option value="0.8">Portrait (4:5)</option>
                    <option value="1.7778">Landscape (16:9)</option>
                </select>

                <div class="editor-buttons">
                    <button type="button" onclick="rotatePhoto(-90)">↶ Rotate</button>
                    <button type="button" onclick="rotatePhoto(90)">↷ Rotate</button>
                    <button type="button" onclick="zoomPhoto(0.1)">＋ Zoom</button>
                    <button type="button" onclick="zoomPhoto(-0.1)">－ Zoom</button>
                </div>

                <label>Brightness</label>
                <input type="range" id="brightness" min="50" max="150" value="100">

                <label>Contrast</label>
                <input type="range" id="contrast" min="50" max="150" value="100">

                <label>Saturation</label>
                <input type="range" id="saturation" min="0" max="200" value="100">

                <label>Caption</label>
                <textarea id="postCaption" placeholder="Write something about this photo..."></textarea>
            </div>
        </div>
    </div>
</div>
<script>

function toggleEdit() {
    document.getElementById("editForm").classList.toggle("show");
}
let cropper = null;

function openPostEditor() {
    document.getElementById("postModal").classList.add("show");
}

function closePostEditor() {
    document.getElementById("postModal").classList.remove("show");

    if (cropper) {
        cropper.destroy();
        cropper = null;
    }

    document.getElementById("editorImage").src = "";
    document.getElementById("postImage").value = "";
    document.getElementById("postCaption").value = "";
}

document.getElementById("postImage").addEventListener("change", function(event) {

    const file = event.target.files[0];

    if (!file) return;

    if (!file.type.startsWith("image/")) {
        alert("Please select an image.");
        return;
    }

    const image = document.getElementById("editorImage");
    image.src = URL.createObjectURL(file);

    image.onload = function() {

        if (cropper) {
            cropper.destroy();
        }

        cropper = new Cropper(image, {
            aspectRatio: NaN,
            viewMode: 1,
            autoCropArea: 0.8,
            responsive: true
        });
    };
});

function changeCropRatio() {
    if (!cropper) return;

    const ratio = parseFloat(document.getElementById("cropRatio").value);
    cropper.setAspectRatio(ratio);
}

function rotatePhoto(degrees) {
    if (cropper) cropper.rotate(degrees);
}

function zoomPhoto(value) {
    if (cropper) cropper.zoom(value);
}

// Photo filters
function updatePhotoFilters() {
    const brightness = document.getElementById("brightness").value;
    const contrast = document.getElementById("contrast").value;
    const saturation = document.getElementById("saturation").value;

    document.getElementById("editorImage").style.filter =
        `brightness(${brightness}%) contrast(${contrast}%) saturate(${saturation}%)`;
}

["brightness", "contrast", "saturation"].forEach(id => {
    document.getElementById(id).addEventListener("input", updatePhotoFilters);
});

// Publish Post
async function publishPost() {
    const caption = document.getElementById("postCaption").value.trim();
    const imageFile = document.getElementById("postImage").files[0];

    if (!caption && !imageFile) {
        alert("Please write something or select a photo.");
        return;
    }

    const formData = new FormData();
    formData.append("content", caption);

    try {
        if (imageFile) {
            if (!cropper) {
                alert("Please wait for the photo editor to load.");
                return;
            }

            const croppedCanvas = cropper.getCroppedCanvas({
                maxWidth: 1600,
                maxHeight: 1600
            });

            const finalCanvas = document.createElement("canvas");
            finalCanvas.width = croppedCanvas.width;
            finalCanvas.height = croppedCanvas.height;

            const ctx = finalCanvas.getContext("2d");

            ctx.filter =
                `brightness(${document.getElementById("brightness").value}%) ` +
                `contrast(${document.getElementById("contrast").value}%) ` +
                `saturate(${document.getElementById("saturation").value}%)`;

            ctx.drawImage(croppedCanvas, 0, 0);

            const blob = await new Promise(resolve =>
                finalCanvas.toBlob(resolve, "image/jpeg", 0.9)
            );

            if (!blob) throw new Error("Could not process the image.");

            formData.append("postImage", blob, "post.jpg");
        }

        const response = await fetch(
            "<%= request.getContextPath() %>/campus-drive/posts",
            {
                method: "POST",
                body: formData
            }
        );

        if (!response.ok) {
            throw new Error("Post could not be published.");
        }

        window.location.href =
            "<%= request.getContextPath() %>/campus-drive/profile";

    } catch (error) {
        alert(error.message);
    }
}


</script>

</body>
</html>
