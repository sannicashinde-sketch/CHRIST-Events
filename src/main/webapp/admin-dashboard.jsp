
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
    <title>Admin Dashboard | CHRIST Events</title>
    <style>
        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4efff;
            color: #302044;
        }
        .sidebar {
            width: 230px;
            height: 100vh;
            position: fixed;
            background: linear-gradient(180deg,#32145c,#7542dc);
            color: white;
            padding: 25px 15px;
            box-sizing: border-box;
        }
        .sidebar h2 { font-size: 20px; }
        .sidebar a {
            display: block;
            color: white;
            text-decoration: none;
            padding: 14px;
            margin-top: 12px;
            border-radius: 10px;
        }
        .sidebar a:hover { background: #ffffff30; }
        .main {
            margin-left: 230px;
            padding: 35px;
        }
        .card {
            display: inline-block;
            background: white;
            padding: 25px;
            margin: 15px 15px 15px 0;
            width: 190px;
            border-radius: 18px;
            box-shadow: 0 5px 20px #32145c15;
        }
        .card h2 { color: #7542dc; }
    </style>
</head>
<body>

<div class="sidebar">
    <h2>🎓 CHRIST ADMIN</h2>
    <a href="#">🏠 Dashboard</a>
  <a href="admin-view-events">📅 Manage Events</a>
    <a href="#">👨‍🎓 Manage Students</a>
    <a href="#">📋 Registrations</a>
    <a href="admin-login.jsp">Logout</a>
</div>

<div class="main">
    <h1>Welcome, Admin! 💜</h1>
    <p>CHRIST College Pune — Event Management System</p>

    <div class="card">
        <h2>Events</h2>
        <p>Manage College Events</p>
    </div>

    <div class="card">
        <h2>Students</h2>
        <p>Manage Student Accounts</p>
    </div>

    <div class="card">
        <h2>Registrations</h2>
        <p>View Event Registrations</p>
    </div>
</div>

</body>
</html>
