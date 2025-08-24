<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Login - TaskSaathi</title>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
      font-family: 'Poppins', sans-serif;
    }
    body, html {
      height: 100%;
      width: 100%;
    }
    .navbar {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 0px 60px;
      background: #fff;
      border-bottom: 1px solid #e0e0e0;
    }
    .navbar .logo {
      display: flex;
      align-items: center;
      gap: 10px;
      cursor: pointer;
    }
    .navbar .logo img {
      height: 100px;
    }
    .navbar .logo span {
      font-size: 20px;
      font-weight: 600;
      color: #295c4a;
    }
    .navbar ul {
      list-style: none;
      display: flex;
      gap: 30px;
    }
    .navbar ul li a {
      text-decoration: none;
      color: #333;
      font-weight: 500;
    }
    .navbar .login-btn {
      padding: 8px 18px;
      background-color: #f59e0b;
      color: white;
      border-radius: 6px;
      text-decoration: none;
      font-weight: 500;
    }
    .main-container {
      display: flex;
      height: calc(100vh - 80px);
    }
    .left-side {
      flex: 1;
      background: url('https://img.freepik.com/premium-vector/mobile-login-concept-illustration_114360-135.jpg') no-repeat center center/cover;
    }
    .right-side {
      flex: 1;
      display: flex;
      align-items: center;
      justify-content: center;
      background-color: #f4fdf9;
    }
    .login-box {
      background-color: #3B7463;
      padding: 40px;
      border-radius: 12px;
      box-shadow: 0 4px 10px rgba(0,0,0,0.1);
      width: 90%;
      max-width: 400px;
    }
    .login-box h2 {
      text-align: center;
      margin-bottom: 25px;
      color: white;
    }
    .login-box input {
      width: 100%;
      padding: 12px;
      margin: 10px 0;
      border: 1px solid #ccc;
      border-radius: 6px;
      font-size: 15px;
    }
    .login-box button {
      width: 100%;
      background-color: #f59e0b;
      color: white;
      padding: 12px;
      font-size: 16px;
      border: none;
      border-radius: 6px;
      margin-top: 10px;
      cursor: pointer;
      transition: background 0.3s;
    }
    .login-box button:hover {
      background-color: #d97706;
    }
    .options {
      display: flex;
      justify-content: space-between;
      margin: 10px 0;
    }
    .options a {
      font-size: 14px;
      text-decoration: none;
      color: white;
    }
    .options a:hover {
      text-decoration: underline;
    }
  </style>
</head>
<body>
  <!-- Navbar -->
  <nav class="navbar">
    <a href="index.jsp" class="logo">
      <img src="Images/logo.png" alt="TaskSaathi Logo">
    </a>
    <ul>
      <li><a href="index.jsp">Home</a></li>
      <li><a href="#">Our Products</a></li>
      <li><a href="#">About Us</a></li>
      <li><a href="#">Contact Us</a></li>
      <li><a href="#">Pricing</a></li>
    </ul>
    <a href="login.jsp" class="login-btn">Log In</a>
  </nav>
  <!-- Main Section -->
  <div class="main-container">
    <div class="left-side"></div>
    <div class="right-side">
      <div class="login-box">
        <h2>Log In to TaskSaathi</h2>
        <form action="loginAction.jsp" method="post">
          <input type="email" name="email" placeholder="Email ID" required>
          <input type="password" name="password" placeholder="Password" required>
          <button type="submit">Log In</button>
          <div class="options">
            <a href="forgotResetPassword.jsp">Forgot Password?</a>
            <a href="index.jsp">Create Account</a>
          </div>
        </form>
      </div>
    </div>
  </div>
</body>
</html>