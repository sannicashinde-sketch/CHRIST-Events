
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("studentName") == null) {
        response.sendRedirect("index.html");
        return;
    }

    String studentName = (String) session.getAttribute("studentName");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Student Dashboard | CHRIST Events</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<script src="https://unpkg.com/lucide@latest"></script>
<style>
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: 'Poppins', sans-serif;
}

body {
    background: #f7f6fc;
    color: #29213e;
}

.layout {
    display: flex;
    min-height: 100vh;
}

/* SIDEBAR */
.sidebar {
    width: 250px;
    background: #211438;
    color: white;
    padding: 30px 18px;
    position: fixed;
    height: 100vh;
}

.logo {
    font-size: 21px;
    font-weight: 800;
    color: #c5a5ff;
    margin: 0 10px 45px;
}

.logo small {
    display: block;
    color: #c9bedc;
    font-size: 10px;
    font-weight: 400;
}

.sidebar a {
    display: block;
    color: #ddd3ef;
    text-decoration: none;
    padding: 14px 16px;
    margin: 8px 0;
    border-radius: 10px;
    font-size: 14px;
    transition: .3s;
}

.sidebar a:hover,
.sidebar a.active {
    background: #7546d9;
    color: white;
}
/* DASHBOARD PAGE NAVIGATION */
.dashboard-page {
    display: none;
}

.dashboard-page.active {
    display: block;
}
/* MAIN CONTENT */
.main {
    margin-left: 250px;
    padding: 35px;
    width: calc(100% - 250px);
}

.topbar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 35px;
    gap: 15px;
}

.topbar h2 {
    font-size: 23px;
}

.profile {
    background: white;
    padding: 10px 18px;
    border-radius: 30px;
    color: #7546d9;
    font-size: 13px;
    font-weight: 600;
}

.welcome {
    background: linear-gradient(120deg, #452478, #8955dc);
    color: white;
    padding: 35px;
    border-radius: 20px;
    margin-bottom: 30px;
}

.welcome h1 {
    font-size: 29px;
    margin-bottom: 10px;
}

.welcome p {
    color: #eee5ff;
    font-size: 14px;
}

/* SEARCH */
.search {
    width: 100%;
    max-width: 450px;
    padding: 14px 18px;
    border: 1px solid #e6def2;
    border-radius: 12px;
    margin-bottom: 25px;
    outline: none;
    background: white;
    font-size: 14px;
}

.search:focus {
    border-color: #7546d9;
}

/* EVENT CARDS */
.heading {
    margin-bottom: 20px;
    font-size: 21px;
}

.events {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 22px;
}

.event-card {
    background: white;
    border-radius: 17px;
    overflow: hidden;
    box-shadow: 0 5px 20px #0000000c;
    transition: .3s;
}

.event-card:hover {
    transform: translateY(-6px);
    box-shadow: 0 12px 25px #7546d922;
}

.event-card img {
    width: 100%;
    height: 170px;
    object-fit: cover;
}

.event-info {
    padding: 18px;
}

.event-info h3 {
    font-size: 17px;
    margin: 10px 0;
}

.event-info p {
    font-size: 12px;
    color: #777;
    line-height: 1.7;
}

.date {
    color: #7546d9 !important;
    font-weight: 600;
}

.register {
    background: #7546d9;
    color: white;
    border: none;
    border-radius: 9px;
    padding: 10px 18px;
    margin-top: 15px;
    cursor: pointer;
}

.register:hover {
    background: #5126a8;
}

.no-results {
    display: none;
    color: #777;
    margin-top: 20px;
}
/* PROFILE DESIGN */
.profile-container {
    max-width: 650px;
    margin: 50px auto;
    background: white;
    border-radius: 18px;
    box-shadow: 0 5px 25px rgba(0,0,0,0.08);
    overflow: hidden;
}

.profile-header {
    background: linear-gradient(135deg, #7c3aed, #a78bfa);
    color: white;
    text-align: center;
    padding: 35px 20px;
}

.profile-avatar {
    width: 75px;
    height: 75px;
    margin: auto;
    background: white;
    color: #7c3aed;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 35px;
}

.profile-details {
    padding: 25px 30px;
}

.profile-item {
    display: flex;
    justify-content: space-between;
    padding: 18px 5px;
    border-bottom: 1px solid #eee;
}

.profile-item:last-child {
    border-bottom: none;
}
/* RESPONSIVE */
@media(max-width: 1000px) {
    .events {
        grid-template-columns: repeat(2, 1fr);
    }
}

@media(max-width: 650px) {
    .sidebar {
        width: 100%;
        height: auto;
        position: relative;
        padding: 15px;
    }

    .sidebar a {
        display: inline-block;
        padding: 9px;
        font-size: 12px;
    }

    .logo {
        margin: 5px 10px 15px;
    }

    .layout {
        display: block;
    }

    .main {
        margin: 0;
        width: 100%;
        padding: 20px;
    }

    .events {
        grid-template-columns: 1fr;
    }

    .welcome h1 {
        font-size: 23px;
    }

    .topbar {
        flex-wrap: wrap;
    }
}

/* ===== PREMIUM GLASSMORPHISM DESIGN ===== */

body {
    background: linear-gradient(135deg, #f4efff, #eee9fa, #f8f6ff);
    color: #24183d;
}

/* SIDEBAR */
.sidebar {
    background: linear-gradient(180deg, #1b1030, #302052);
    border-right: 1px solid rgba(255,255,255,0.08);
    box-shadow: 8px 0 30px rgba(35, 15, 65, 0.12);
    z-index: 10;
}

.logo {
    color: #c9aaff;
    letter-spacing: 0.5px;
}

.sidebar a {
    border: 1px solid transparent;
    transition: all 0.3s ease;
}

.sidebar a:hover,
.sidebar a.active {
    background: linear-gradient(110deg, #7542dc, #a477f5);
    box-shadow: 0 5px 20px rgba(143, 92, 230, 0.3);
    transform: translateX(4px);
}

/* MAIN AREA */
.main {
    padding: 35px;
}

/* TOP BAR */
.topbar h2 {
    font-size: 25px;
    font-weight: 700;
    letter-spacing: -0.5px;
}

.profile {
    background: rgba(255,255,255,0.65);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255,255,255,0.8);
    box-shadow: 0 5px 20px rgba(75, 43, 120, 0.08);
}

/* PROFILE GLASS CARD */
.profile-container {
    max-width: 650px;
    margin: 45px auto;
    background: rgba(255,255,255,0.55);
    backdrop-filter: blur(20px);
    -webkit-backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.85);
    border-radius: 25px;
    box-shadow: 0 15px 45px rgba(76, 45, 125, 0.12);
    transition: 0.3s ease;
}

.profile-container:hover {
    transform: translateY(-5px);
    box-shadow: 0 20px 50px rgba(76, 45, 125, 0.17);
}

.profile-header {
    background: linear-gradient(130deg, #6736c5, #9c70f4, #b28af7);
    padding: 38px 20px;
}

.profile-avatar {
    box-shadow: 0 5px 20px rgba(35, 15, 65, 0.15);
}

.profile-details {
    padding: 28px 32px;
}

.profile-item {
    padding: 20px 5px;
    border-bottom: 1px solid rgba(115, 75, 170, 0.12);
}

/* WELCOME BANNER */
.welcome {
    background: linear-gradient(120deg, #39205f, #7542c5, #a477f5);
    border: 1px solid rgba(255,255,255,0.25);
    border-radius: 24px;
    box-shadow: 0 12px 30px rgba(90, 52, 150, 0.2);
    position: relative;
    overflow: hidden;
}

.welcome h1 {
    font-weight: 700;
}

/* EVENT CARDS */
.event-card {
    background: rgba(255,255,255,0.7);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255,255,255,0.9);
    border-radius: 20px;
    box-shadow: 0 10px 30px rgba(70, 40, 110, 0.09);
}

.event-card img {
    transition: transform 0.5s ease;
}

.event-card:hover img {
    transform: scale(1.04);
}

.event-info h3 {
    color: #38205e;
}

.register {
    background: linear-gradient(110deg, #7542dc, #a477f5);
    border-radius: 10px;
    font-weight: 600;
    box-shadow: 0 5px 15px rgba(117, 66, 220, 0.2);
    transition: 0.3s;
}

.register:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(117, 66, 220, 0.3);
}

/* SECTION HEADINGS */
.heading {
    color: #342052;
    font-size: 24px;
    font-weight: 700;
    margin-bottom: 25px;
}

/* SEARCH BAR */
.search {
    background: rgba(255,255,255,0.75);
    backdrop-filter: blur(12px);
    border: 1px solid rgba(160, 130, 210, 0.2);
    border-radius: 14px;
    box-shadow: 0 5px 18px rgba(70, 40, 110, 0.05);
}

.search:focus {
    border-color: #8c5be6;
    box-shadow: 0 0 0 4px rgba(140, 91, 230, 0.1);
}

/* RESPONSIVE */
@media(max-width: 650px) {
    .profile-container {
        margin: 25px auto;
    }

    .profile-details {
        padding: 20px;
    }
}

/* DASHBOARD STATISTICS */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 20px;
    margin: 30px 0;
}

.stat-card {
    background: rgba(255,255,255,0.7);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255,255,255,0.85);
    border-radius: 20px;
    padding: 25px 20px;
    box-shadow: 0 10px 30px rgba(70,40,110,0.08);
    transition: 0.3s ease;
}

.stat-card:hover {
    transform: translateY(-5px);
    box-shadow: 0 15px 30px rgba(117,66,220,0.15);
}

.stat-card .stat-icon {
    font-size: 27px;
    margin-bottom: 12px;
}

.stat-card h3 {
    color: #7542dc;
    font-size: 28px;
    margin-bottom: 5px;
}

.stat-card p {
    color: #766b89;
    font-size: 13px;
    font-weight: 500;
}

@media(max-width: 1000px) {
    .stats-grid {
        grid-template-columns: repeat(2, 1fr);
    }
}

@media(max-width: 500px) {
    .stats-grid {
        grid-template-columns: 1fr;
    }
}


/* ===== FINAL CHRIST EVENTS SIDEBAR ===== */

.layout {
    min-height: 100vh;
}

.sidebar {
    position: fixed !important;
    top: 0;
    left: 0;
    width: 250px !important;
    height: 100vh !important;
    padding: 25px 17px !important;
    box-sizing: border-box;
    overflow: hidden;
    z-index: 1000;

    background:
        radial-gradient(ellipse at 20% 40%, rgba(145,80,235,.35), transparent 50%),
        linear-gradient(160deg, #16052f 0%, #2c1052 58%, #100322 100%) !important;

    border-right: 1px solid rgba(210,160,255,.3);
    box-shadow: 8px 0 35px rgba(35,0,75,.35);
    color: white;
}

.sidebar .logo {
    display: flex;
    align-items: center;
    gap: 12px;
    margin: 8px 5px 42px !important;
    color: white;
    font-size: inherit;
}

.sidebar .logo-symbol {
    width: 55px;
    height: 65px;
    min-width: 55px;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 2px solid rgba(220,160,255,.5);
    border-radius: 50%;
    color: #f7caff;
    font-size: 48px;
    text-shadow: 0 0 10px #d66aff, 0 0 22px #a42cff;
}

.sidebar .logo-text strong {
    display: block;
    font-size: 20px;
    line-height: 1.1;
    font-weight: 800;
    letter-spacing: .4px;
}

.sidebar .logo-text small {
    display: block;
    margin-top: 7px;
    color: #dfc9ff;
    font-size: 10px;
    font-style: italic;
}

.sidebar .sidebar-menu {
    display: flex;
    flex-direction: column;
    gap: 9px;
}

.sidebar .sidebar-menu a,
.sidebar > .logout-link {
    display: flex !important;
    align-items: center;
    gap: 15px;
    width: 100%;
    height: 52px;
    margin: 0 !important;
    padding: 0 14px !important;
    box-sizing: border-box;
    border: 1px solid transparent;
    border-radius: 12px;
    color: #f3eaff;
    text-decoration: none;
    font-size: 14px;
    font-weight: 500;
    transition: all .25s ease;
}

.sidebar .nav-icon {
    width: 24px;
    min-width: 24px;
    text-align: center;
    font-size: 21px;
}

.sidebar .sidebar-menu a:hover,
.sidebar .sidebar-menu a.active {
    background: linear-gradient(105deg, #7628df, #ad65f5) !important;
    border-color: #d7a6ff;
    box-shadow: 0 0 12px #a84cff, 0 0 24px rgba(157,70,255,.5);
    color: white !important;
    transform: translateX(3px);
}

.sidebar .sidebar-divider {
    height: 1px;
    margin: 25px 7px 17px;
    background: linear-gradient(90deg, transparent, #a66bff, transparent);
}

.sidebar > .logout-link:hover {
    background: rgba(160,90,255,.2);
    color: white;
}

.sidebar .sidebar-bottom {
    position: absolute;
    left: 0;
    bottom: 0;
    width: 100%;
    height: 185px;
    text-align: center;
    pointer-events: none;
    background:
        linear-gradient(to top, rgba(107,35,200,.45), transparent),
        radial-gradient(ellipse at 50% 100%, rgba(160,80,255,.4), transparent 70%);
}

.sidebar .campus-art {
    position: absolute;
    bottom: 65px;
    width: 100%;
    font-size: 78px;
    color: #d8aaff;
    opacity: .8;
    text-shadow: 0 0 18px #a94dff;
}

.sidebar .campus-caption {
    position: absolute;
    bottom: 18px;
    width: 100%;
    color: #f1d8ff;
    font-family: cursive;
    font-size: 19px;
    font-style: italic;
    line-height: 1.25;
    transform: rotate(-8deg);
    text-shadow: 0 0 10px #c77aff;
}

@media(max-width:650px) {
    .sidebar {
        position: relative !important;
        width: 100% !important;
        height: auto !important;
        padding: 15px !important;
    }

    .sidebar .sidebar-bottom {
        display: none;
    }

    .sidebar .sidebar-menu {
        gap: 4px;
    }

    .sidebar .sidebar-menu a,
    .sidebar > .logout-link {
        height: 43px;
    }
}

/* ===== MODERN LUCIDE ICON DESIGN ===== */

.sidebar .nav-icon {
    width: 26px;
    min-width: 26px;
    height: 26px;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #d8c2ff;
}

.sidebar .nav-icon svg {
    width: 21px;
    height: 21px;
    stroke-width: 1.9;
}

.sidebar .sidebar-menu a {
    font-size: 14px;
    letter-spacing: 0.1px;
}

.sidebar .sidebar-menu a:hover .nav-icon,
.sidebar .sidebar-menu a.active .nav-icon {
    color: white;
}

.sidebar .logout-link .nav-icon {
    color: #e7b9ff;
}

/* TOP PROFILE BADGE */

.profile {
    display: flex;
    align-items: center;
    gap: 9px;
    padding: 11px 19px;
    border-radius: 30px;
}

.profile svg {
    width: 19px;
    height: 19px;
    stroke-width: 2.2;
}

/* PROFILE AVATAR */

.profile-avatar {
    width: 78px;
    height: 78px;
    border-radius: 50%;
    background: white;
    display: flex;
    align-items: center;
    justify-content: center;
    margin: auto auto 10px;
    color: #7542dc;
    box-shadow: 0 8px 22px rgba(35,15,65,.18);
}

.profile-avatar svg {
    width: 37px;
    height: 37px;
    stroke-width: 1.7;
}

/* SIDEBAR ACTIVE EFFECT */

.sidebar .sidebar-menu a.active {
    border: 1px solid rgba(255,255,255,.3);
    box-shadow: 0 8px 22px rgba(135,65,230,.3);
}

.sidebar .sidebar-menu a:hover {
    transform: translateX(5px);
}

</style>
</head>

<body>

<div class="layout">

    
<!-- SIDEBAR -->
<aside class="sidebar">

    <div class="logo">
        <div class="logo-symbol">✝</div>
        <div class="logo-text">
            <strong>CHRIST<br>EVENTS</strong>
            <small>Enlighten to Excel</small>
        </div>
    </div>

    <nav class="sidebar-menu">

    <a href="#" class="active"
       onclick="showSection('dashboard',this); return false;">
        <span class="nav-icon"><i data-lucide="layout-dashboard"></i></span>
        <span>Dashboard</span>
    </a>

    <a href="#" onclick="showSection('events',this); return false;">
        <span class="nav-icon"><i data-lucide="calendar-days"></i></span>
        <span>All Events</span>
    </a>

    <a href="#" onclick="showSection('registrations',this); return false;">
        <span class="nav-icon"><i data-lucide="clipboard-check"></i></span>
        <span>My Registrations</span>
    </a>

    <a href="<%= request.getContextPath() %>/campus-drive/profile">
        <span class="nav-icon"><i data-lucide="users"></i></span>
        <span>Campus Drive</span>
    </a>

    <a href="#" onclick="showSection('about',this); return false;">
        <span class="nav-icon"><i data-lucide="info"></i></span>
        <span>About</span>
    </a>

    <a href="#" onclick="showSection('contact',this); return false;">
        <span class="nav-icon"><i data-lucide="mail"></i></span>
        <span>Contact</span>
    </a>

</nav>

    <div class="sidebar-divider"></div>

    <a href="<%= request.getContextPath() %>/logout" class="logout-link">
    <span class="nav-icon"><i data-lucide="log-out"></i></span>
    <span>Logout</span>
</a>

    <div class="sidebar-bottom">
        <div class="campus-art">🏛</div>
        <div class="campus-caption">
            Together<br>We Grow ♡
        </div>
    </div>

</aside>


    <!-- MAIN -->
    <main class="main">

        
<div class="topbar">
    <h2>Student Dashboard</h2>

    <div style="display:flex; align-items:center; gap:15px; flex-wrap:wrap;">

       
       
      <div class="profile">
    <i data-lucide="user-round"></i>
    <%= studentName %>
</div>

    </div>
</div>


       
<section id="dashboardSection" class="dashboard-page active">

    <div class="profile-container">

        <div class="profile-header">
            <div class="profile-avatar">
    <i data-lucide="user-round"></i>
</div>
            <h2>My Profile</h2>
            <p>Student Account</p>
        </div>

        <div class="profile-details">

            <div class="profile-item">
                <span>Student Name</span>
                <strong><%= studentName %></strong>
            </div>

            <div class="profile-item">
                <span>Role</span>
                <strong>Student</strong>
            </div>

            <div class="profile-item">
                <span>College</span>
                <strong>CHRIST College, Pune</strong>
            </div>

        </div>
    </div>

</section>

<section id="oldEventsSection" class="dashboard-page">

    <h2 class="heading">Explore Campus Life 🎉</h2>

    <input
        type="text"
        class="search"
        id="eventSearch"
        placeholder="🔍 Search events..."
        onkeyup="searchEvents()">

    <div class="events" id="eventList">

                <div class="event-card">
                    <img src="https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=700" alt="Technology event">
                    <div class="event-info">
                        <p class="date">📅 December 2026</p>
                        <h3>Tech Fest 2026</h3>
                        <p>Technical competitions, coding and innovation.</p>
                        <button class="register" onclick="registerEvent('Tech Fest 2026')">Register Now</button>
                    </div>
                </div>

                <div class="event-card">
                    <img src="https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=700" alt="Cultural event">
                    <div class="event-info">
                        <p class="date">📅 January 2027</p>
                        <h3>Cultural Night</h3>
                        <p>Dance, music and amazing performances.</p>
                        <button class="register" onclick="registerEvent('Cultural Night')">Register Now</button>
                    </div>
                </div>

                <div class="event-card">
                    <img src="https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=700" alt="Sports event">
                    <div class="event-info">
                        <p class="date">📅 February 2027</p>
                        <h3>Sports Meet</h3>
                        <p>Sports competitions and exciting activities.</p>
                        <button class="register" onclick="registerEvent('Sports Meet')">Register Now</button>
                    </div>
                </div>

            </div>

            <p class="no-results" id="noResults">No events found.</p>

        </section>
       <section id="eventsSection" class="dashboard-page">
    <h2 class="heading">All Campus Events 🎉</h2>

    <div class="events">

        <div class="event-card">
            <img src="https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=700">
            <div class="event-info">
                <p class="date">📅 December 2026</p>
                <h3>Tech Fest 2026</h3>
                <p>Technical competitions, coding and innovation.</p>
                <button class="register" onclick="registerEvent('Tech Fest 2026')">Register Now</button>
            </div>
        </div>

        <div class="event-card">
            <img src="https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=700">
            <div class="event-info">
                <p class="date">📅 January 2027</p>
                <h3>Cultural Night</h3>
                <p>Dance, music and amazing performances.</p>
                <button class="register" onclick="registerEvent('Cultural Night')">Register Now</button>
            </div>
        </div>

        <div class="event-card">
            <img src="https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=700">
            <div class="event-info">
                <p class="date">📅 February 2027</p>
                <h3>Sports Meet</h3>
                <p>Sports competitions and exciting activities.</p>
                <button class="register" onclick="registerEvent('Sports Meet')">Register Now</button>
            </div>
        </div>

    </div>

<div class="stats-grid">

    <div class="stat-card">
        <div class="stat-icon">🎉</div>
        <h3>3</h3>
        <p>Total Events</p>
    </div>

    <div class="stat-card">
        <div class="stat-icon">📋</div>
        <h3>0</h3>
        <p>My Registrations</p>
    </div>

    <div class="stat-card">
        <div class="stat-icon">📅</div>
        <h3>3</h3>
        <p>Upcoming Events</p>
    </div>

    <div class="stat-card">
        <div class="stat-icon">🏆</div>
        <h3>0</h3>
        <p>Completed Events</p>
    </div>

</div>

</section>
<!-- MY REGISTRATIONS -->
<section id="registrationsSection" class="dashboard-page">

    <h2 class="heading">My Registrations 📋</h2>

    <div id="registrationContent">
        Loading your registrations...
    </div>

</section>
<section id="contactSection" class="dashboard-page">
    <div class="welcome">
        <h1>Let's Connect! 💜</h1>
        <p>We'd love to hear from you.</p>
    </div>

    <div class="event-info">
        <h2>Contact Us</h2>
        <p>📍 CHRIST College, Pune, Maharashtra</p>
        <p>✉️ Email: Contact the college administration for assistance.</p>
        <p>📞 Get in touch with the college office for queries.</p>
    </div>
</section>
<section id="aboutSection" class="dashboard-page">
    <div class="welcome">
        <h1>About CHRIST College</h1>
        <p>Experience Campus Life at CHRIST</p>
    </div>

    <div class="event-info">
        <h2>ENLIGHTEN TO EXCEL</h2>
        <p>
            Welcome to the CHRIST College Pune Event Management System,
            a platform designed to bring our campus community together.
        </p>
        <p>
            Discover and participate in exciting technical, cultural,
            sports and academic events.
        </p>
        <p>
            Our mission is to encourage creativity, teamwork,
            leadership and student talent.
        </p>
    </div>
</section>
    </main>

</div>

<script>
function showSection(section, link) {
    if (section === 'registrations') {
    loadRegistrations();
}

    document.querySelectorAll('.dashboard-page').forEach(page => {
        page.classList.remove('active');
    });

    const selectedSection = document.getElementById(section + 'Section');

    if (selectedSection) {
        selectedSection.classList.add('active');
    }

    document.querySelectorAll('.sidebar a').forEach(a => {
        a.classList.remove('active');
    });

    if (link) {
        link.classList.add('active');
    }

    if (section === 'registrations') {
        loadRegistrations();
    }
}

function loadRegistrations() {

    const content = document.getElementById('registrationContent');

    content.innerHTML = 'Loading your registrations...';

    fetch('<%= request.getContextPath() %>/my-registrations')
        .then(response => {
            if (!response.ok) {
                throw new Error('Unable to load registrations');
            }
            return response.text();
        })
        .then(html => {
            content.innerHTML = html;
        })
        .catch(error => {
            content.innerHTML = 'Unable to load your registered events.';
            console.error(error);
        });
}

function searchEvents() {
    const search = document.getElementById('eventSearch').value.toLowerCase();
    const cards = document.querySelectorAll('.event-card');
    let count = 0;

    cards.forEach(card => {
        const match = card.innerText.toLowerCase().includes(search);
        card.style.display = match ? '' : 'none';
        if (match) count++;
    });

    document.getElementById('noResults').style.display =
        count === 0 ? 'block' : 'none';
}

function registerEvent(eventName) {
    window.location.href = 'view-events';
}
lucide.createIcons();
</script>

</body>
</html>
