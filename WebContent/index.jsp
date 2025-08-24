<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>TaskSaathi - Sign Up</title>
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Poppins', sans-serif; }
    body, html {  margin: 0;
  padding: 0;
  height: 100%;
  display: flex;
  flex-direction: column; }

    .navbar {
      flex-shrink: 0;
  padding: 2px 60px;
  height: 70px; /* fixed height */
  display: flex;
  justify-content: space-between;
  align-items: center;
    }
    .navbar .logo img { height: 100px; margin-top: 5px;}
    .navbar ul { list-style: none; display: flex; gap: 30px; }
    .navbar ul li a { text-decoration: none; color: #333; font-weight: 500; }
    .navbar .login-btn {
      padding: 8px 18px; background-color: #f59e0b; color: white; border-radius: 6px; text-decoration: none;
    }

    .main-container { flex: 1; /* take remaining space */
  display: flex;
  height: auto; }
    .left-side {
  flex: 1;
  position: relative;
   display: flex;
  align-items: center;
  justify-content: flex-start;
  padding: 60px 80px;
  color: #333;
  overflow: hidden;
  border-radius: 16px 0 0 16px; /* rounded left side */
}

.hero-text {
  max-width: 500px;
}

.hero-text h1 {
  font-size: 3.5rem;
  font-weight: 700;
  color: #3B7465; /* nice purple-blue */
  margin-bottom: 20px;
  line-height: 1.1;
}

.hero-text p {
  font-size: 1.25rem;
  color: black;
  margin-bottom: 30px;
  line-height: 1.6;
}
/* Optional: Add a subtle dark overlay on the whole left-side background */
.left-side::before {
  content: "";
  position: absolute;
  inset: 0;
  z-index: 1;
}

    .right-side { flex: 1; display: flex; align-items: center; justify-content: center; }

    .signup-box {
      background-color: #3B7463; padding: 40px; border-radius: 12px;
      box-shadow: 0 4px 10px rgba(0,0,0,0.1); width: 90%; max-width: 400px;
      color: white;
    }
    .signup-box h2 { text-align: center; margin-bottom: 25px; }
    .signup-box input, .signup-box select {
      width: 100%; padding: 12px; margin: 10px 0; border: 1px solid #ccc; border-radius: 6px;
    }
    .signup-box button {
      width: 100%; background-color: #f59e0b; color: white;
      padding: 12px; border: none; border-radius: 6px; margin-top: 10px; cursor: pointer;
    }
    .signup-box button:hover { background-color: #d97706; }
    .options { text-align: center; margin-top: 15px; }
    .options a { color: white; text-decoration: underline; }
    .quotes-slider {
      background: #3B7463;
      color: white;
      padding: 5px;
      text-align: center;
      font-size: 30px;
      font-weight: 500;
      min-height: 50px;
        flex-shrink: 0;
      
    }

    #quote-text {
      max-width: 800px;
      margin: auto;
      animation: fade 0.6s ease-in-out;
    }
  </style>
</head>
<body>

  <!-- Navbar -->
  <nav class="navbar">
    <a href="index.jsp" class="logo"><img src="Images/logo.png" alt="TaskSaathi Logo"></a>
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
    <div class="left-side">
  <div class="hero">
    <div class="hero-text">
      <h1>Simplify Tasks.<br>Empower Your Team</h1>
      <p>TaskSaathi is your smart work buddy making task management seamless, transparent, and stress-free.</p>
    </div>
  </div>
</div>

    <div class="right-side">
      <div class="signup-box">
        <h2>Sign Up for TaskSaathi</h2>
        <form action="register.jsp" method="post">
  <input type="text" name="name" placeholder="Full Name" required>
  <input type="text" name="company_name" placeholder="Company Name" required>
  <input type="email" name="email" placeholder="Email ID" required>
  <input type="password" name="password" placeholder="Password" required>
  <select name="role" required>
    <option value="">Select Role</option>
    <option value="admin">Admin</option>
    <option value="employee">Employee</option>
  </select>
  <button type="submit">Sign Up</button>
</form>
        <div class="options">
          <p>Already have an account? <a href="login.jsp">Log In</a></p>
        </div>
      </div>
    </div>
  </div>
 <!-- Motivational Quotes Slider -->
  <div class="quotes-slider">
   

  <!-- Quotes Slider -->
  <div class="quotes-slider">
    <p id="quote-text">"The secret of getting ahead is getting started."</p>
  </div>

  <!-- JavaScript -->
  <script>
    const quotes = [
      "Great work starts with small steps.",
      "Your success fuels the team’s spirit.",
      "Every task counts towards the bigger goal.",
      "Effort today builds tomorrow’s bright future.",
      "Team strength lies in mutual trust."
    ];

    let quoteIndex = 0;
    const quoteText = document.getElementById('quote-text');

    setInterval(function() {
      quoteIndex = (quoteIndex + 1) % quotes.length;
      quoteText.textContent = '"' + quotes[quoteIndex] + '"';

      // fade animation reset
      quoteText.style.animation = 'none';
      void quoteText.offsetWidth;
      quoteText.style.animation = 'fade 0.6s ease-in-out';
    }, 5000);
  </script>
</body>
</html>
