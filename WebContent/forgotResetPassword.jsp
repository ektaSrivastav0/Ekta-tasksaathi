<%@ page import="java.sql.*" %>
<%
String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";

String message = "";
String messageType = "";
String step = "email"; // Default step is email entry

// Process form submission
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");
    
    if ("email".equals(action)) {
        // Step 1: Email submission
        String email = request.getParameter("email");
        
        if (email == null || email.trim().isEmpty()) {
            message = "Please enter your email address";
            messageType = "error";
        } else {
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                
                // Check if email exists in database
                ps = con.prepareStatement("SELECT id, name FROM users WHERE email = ?");
                ps.setString(1, email.trim());
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    int userId = rs.getInt("id");
                    String userName = rs.getString("name");
                    
                    // Store user information in session for password reset
                    session.setAttribute("resetUserId", userId);
                    session.setAttribute("resetEmail", email);
                    session.setAttribute("resetUserName", userName);
                    
                    // Move to confirmation step
                    step = "confirm";
                } else {
                    message = "Email address not found in our system";
                    messageType = "error";
                }
            } catch (Exception e) {
                message = "Error: " + e.getMessage();
                messageType = "error";
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception e) {}
                try { if (ps != null) ps.close(); } catch (Exception e) {}
                try { if (con != null) con.close(); } catch (Exception e) {}
            }
        }
    } else if ("confirm".equals(action)) {
        // Step 2: Confirmation step - just move to reset
        step = "reset";
    } else if ("reset".equals(action)) {
        // Step 3: Password reset
        Integer resetUserId = (Integer) session.getAttribute("resetUserId");
        String resetEmail = (String) session.getAttribute("resetEmail");
        
        if (resetUserId == null || resetEmail == null) {
            message = "Session expired. Please start over.";
            messageType = "error";
            step = "email";
        } else {
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");
            
            // Validate inputs
            if (newPassword == null || newPassword.isEmpty() || 
                confirmPassword == null || confirmPassword.isEmpty()) {
                message = "Please fill in all fields";
                messageType = "error";
            } else if (!newPassword.equals(confirmPassword)) {
                message = "New password and confirm password do not match";
                messageType = "error";
            } else if (newPassword.length() < 6) {
                message = "Password must be at least 6 characters long";
                messageType = "error";
            } else {
                Connection con = null;
                PreparedStatement ps = null;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                    
                    // Update password
                    ps = con.prepareStatement("UPDATE users SET password = ? WHERE id = ?");
                    ps.setString(1, newPassword);
                    ps.setInt(2, resetUserId);
                    
                    int result = ps.executeUpdate();
                    
                    if (result > 0) {
                        message = "Password reset successfully!";
                        messageType = "success";
                        
                        // Clear reset session attributes
                        session.removeAttribute("resetUserId");
                        session.removeAttribute("resetEmail");
                        session.removeAttribute("resetUserName");
                    } else {
                        message = "Failed to reset password";
                        messageType = "error";
                    }
                } catch (Exception e) {
                    message = "Error: " + e.getMessage();
                    messageType = "error";
                } finally {
                    try { if (ps != null) ps.close(); } catch (Exception e) {}
                    try { if (con != null) con.close(); } catch (Exception e) {}
                }
            }
        }
    }
}

// Check if we're coming from a valid session
Integer resetUserId = (Integer) session.getAttribute("resetUserId");
String resetEmail = (String) session.getAttribute("resetEmail");

if (resetUserId != null && resetEmail != null && "email".equals(step)) {
    step = "confirm";
} else if (resetUserId != null && resetEmail != null && "confirm".equals(step)) {
    step = "reset";
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Forgot Password - TaskSaathi</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }
        body {
            background-color: #f5f7fa;
            color: #333;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .container {
            background-color: white;
            border-radius: 8px;
            padding: 40px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            max-width: 450px;
            width: 100%;
        }
        .logo {
            text-align: center;
            margin-bottom: 30px;
        }
        .logo h2 {
            color: #3B7463;
            font-size: 28px;
            font-weight: 600;
        }
        .form-title {
            text-align: center;
            margin-bottom: 25px;
        }
        .form-title h1 {
            color: #2c3e50;
            font-size: 24px;
            font-weight: 600;
        }
        .form-title p {
            color: #666;
            margin-top: 10px;
            font-size: 14px;
        }
        .notification {
            padding: 12px 15px;
            border-radius: 4px;
            margin-bottom: 20px;
            font-size: 14px;
        }
        .notification-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        .notification-error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #555;
        }
        .form-control {
            width: 100%;
            padding: 12px 15px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        .form-control:focus {
            border-color: #3B7463;
            outline: none;
            box-shadow: 0 0 0 2px rgba(59, 116, 99, 0.2);
        }
        .btn {
            display: block;
            width: 100%;
            padding: 12px;
            background-color: #3B7463;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            font-weight: 500;
            cursor: pointer;
            transition: background-color 0.3s;
        }
        .btn:hover {
            background-color: #2d5a4d;
        }
        .btn-secondary {
            background-color: #95a5a6;
            margin-top: 10px;
        }
        .btn-secondary:hover {
            background-color: #7f8c8d;
        }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 20px;
            color: #3B7463;
            text-decoration: none;
            font-weight: 500;
        }
        .back-link:hover {
            text-decoration: underline;
        }
        .password-strength {
            margin-top: 5px;
            font-size: 12px;
            color: #666;
        }
        .strength-weak {
            color: #e74c3c;
        }
        .strength-medium {
            color: #f39c12;
        }
        .strength-strong {
            color: #2ecc71;
        }
        .success-message {
            text-align: center;
            padding: 20px;
        }
        .success-message i {
            font-size: 48px;
            color: #2ecc71;
            margin-bottom: 15px;
        }
        .confirmation-box {
            text-align: center;
            padding: 20px;
            background-color: #f8f9fa;
            border-radius: 8px;
            margin-bottom: 20px;
        }
        .confirmation-box i {
            font-size: 48px;
            color: #3498db;
            margin-bottom: 15px;
        }
        .email-display {
            font-weight: 600;
            color: #3B7463;
            margin: 10px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo">
            <h2>TaskSaathi</h2>
        </div>
        
        <% if ("success".equals(messageType) && "Password reset successfully!".equals(message)) { %>
            <div class="success-message">
                <i class="fas fa-check-circle"></i>
                <h2>Password Reset Successful!</h2>
                <p>Your password has been reset successfully.</p>
                <a href="login.jsp" class="btn" style="margin-top: 20px; display: inline-block; width: auto;">Go to Login</a>
            </div>
        <% } else if ("email".equals(step)) { %>
            <div class="form-title">
                <h1>Forgot Password</h1>
                <p>Enter your email address and we'll help you reset your password</p>
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="notification notification-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>
            
            <form action="forgotResetPassword.jsp" method="post">
                <input type="hidden" name="action" value="email">
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="Enter your email" required>
                </div>
                
                <button type="submit" class="btn">Continue</button>
            </form>
            
            <a href="login.jsp" class="back-link">
                <i class="fas fa-arrow-left"></i> Back to Login
            </a>
        <% } else if ("confirm".equals(step)) { %>
            <div class="form-title">
                <h1>Verify Your Email</h1>
                <p>We've found an account associated with this email address</p>
            </div>
            
            <div class="confirmation-box">
                <i class="fas fa-envelope"></i>
                <p>A password reset link will be sent to:</p>
                <div class="email-display"><%= resetEmail %></div>
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="notification notification-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>
            
            <form action="forgotResetPassword.jsp" method="post">
                <input type="hidden" name="action" value="confirm">
                <button type="submit" class="btn">Reset Password</button>
                <button type="button" class="btn btn-secondary" onclick="window.location.href='forgotResetPassword.jsp'">Cancel</button>
            </form>
            
            <a href="login.jsp" class="back-link">
                <i class="fas fa-arrow-left"></i> Back to Login
            </a>
        <% } else if ("reset".equals(step)) { %>
            <div class="form-title">
                <h1>Reset Password</h1>
                <p>Reset your password for <%= resetEmail %></p>
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="notification notification-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>
            
            <form action="forgotResetPassword.jsp" method="post">
                <input type="hidden" name="action" value="reset">
                <div class="form-group">
                    <label for="newPassword">New Password</label>
                    <input type="password" id="newPassword" name="newPassword" class="form-control" placeholder="Enter new password" required>
                    <div id="passwordStrength" class="password-strength"></div>
                </div>
                
                <div class="form-group">
                    <label for="confirmPassword">Confirm New Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Confirm new password" required>
                </div>
                
                <button type="submit" class="btn">Reset Password</button>
            </form>
            
            <a href="login.jsp" class="back-link">
                <i class="fas fa-arrow-left"></i> Back to Login
            </a>
        <% } %>
    </div>
    
    <% if ("reset".equals(step)) { %>
    <script>
        // Password strength checker
        document.getElementById('newPassword').addEventListener('input', function() {
            var password = this.value;
            var strengthElement = document.getElementById('passwordStrength');
            
            if (password.length < 6) {
                strengthElement.textContent = 'Weak - At least 6 characters required';
                strengthElement.className = 'password-strength strength-weak';
            } else if (password.length < 10) {
                strengthElement.textContent = 'Medium';
                strengthElement.className = 'password-strength strength-medium';
            } else {
                strengthElement.textContent = 'Strong';
                strengthElement.className = 'password-strength strength-strong';
            }
        });
        
        // Check if new password and confirm password match
        document.getElementById('confirmPassword').addEventListener('input', function() {
            var newPassword = document.getElementById('newPassword').value;
            var confirmPassword = this.value;
            
            if (newPassword !== confirmPassword) {
                this.setCustomValidity('Passwords do not match');
            } else {
                this.setCustomValidity('');
            }
        });
    </script>
    <% } %>
</body>
</html>