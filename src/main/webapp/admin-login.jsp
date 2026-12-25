
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin Login | CHRIST Events</title>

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
    display: flex;
    align-items: center;
    justify-content: center;
    background: linear-gradient(135deg, #211438, #54318a, #9b70e8);
    padding: 20px;
}

.login-card {
    width: 100%;
    max-width: 420px;
    padding: 40px;
    border-radius: 25px;
    background: rgba(255,255,255,0.13);
    backdrop-filter: blur(20px);
    border: 1px solid rgba(255,255,255,0.3);
    box-shadow: 0 20px 50px rgba(0,0,0,0.2);
    color: white;
}

.logo {
    text-align: center;
    font-size: 42px;
    margin-bottom: 12px;
}

h2 {
    text-align: center;
    font-size: 25px;
    margin-bottom: 5px;
}

.subtitle {
    text-align: center;
    color: #e5dafa;
    font-size: 13px;
    margin-bottom: 30px;
}

label {
    display: block;
    font-size: 13px;
    margin-bottom: 8px;
}

input {
    width: 100%;
    padding: 13px;
    margin-bottom: 20px;
    border: 1px solid rgba(255,255,255,0.3);
    border-radius: 11px;
    background: rgba(255,255,255,0.15);
    color: white;
    outline: none;
}

input::placeholder {
    color: #e0d4f2;
}

button {
    width: 100%;
    padding: 14px;
    border: none;
    border-radius: 11px;
    background: linear-gradient(110deg, #a477f5, #7542dc);
    color: white;
    font-size: 15px;
    font-weight: 600;
    cursor: pointer;
    transition: 0.3s;
}

button:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(0,0,0,0.2);
}

.footer {
    text-align: center;
    margin-top: 25px;
    font-size: 12px;
    color: #e5dafa;
}

.footer a {
    color: white;
    text-decoration: none;
}
</style>
</head>

<body>

<div class="login-card">

    <div class="logo">🎓</div>

    <h2>Admin Login</h2>
    <p class="subtitle">CHRIST College Pune | Administration Portal</p>

    <form action="admin-login" method="post">

        <label>Admin Username</label>
        <input type="text" name="username"
               placeholder="Enter admin username" required>

        <label>Password</label>
        <input type="password" name="password"
               placeholder="Enter password" required>

        <button type="submit">Login to Dashboard</button>

    </form>

    <div class="footer">
        <a href="index.html">← Back to Student Login</a>
    </div>

</div>

</body>
</html>
