<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
Integer adminId = (Integer) session.getAttribute("user_id");
String adminName = (String) session.getAttribute("name");
Integer companyId = (Integer) session.getAttribute("company_id");
String companyName = (String) session.getAttribute("company_name");

if (role == null || !"admin".equalsIgnoreCase(role) || adminId == null) {
    response.sendRedirect("login.jsp");
    return;
}

String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

// If company_id is not in session, get it from database
if (companyId == null) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        ps = con.prepareStatement("SELECT company_id FROM users WHERE id = ?");
        ps.setInt(1, adminId);
        rs = ps.executeQuery();
        if (rs.next()) {
            companyId = rs.getInt("company_id");
            session.setAttribute("company_id", companyId);
        }
        rs.close();
        ps.close();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }
}

// If still no company found, create one
if (companyId == null) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        
        // Get admin's company name from session
        String adminCompany = (companyName != null && !companyName.isEmpty()) ? companyName : "Default Company";
        
        // Insert company
        ps = con.prepareStatement("INSERT INTO companies (name) VALUES (?)", Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, adminCompany);
        ps.executeUpdate();
        
        // Get company ID
        rs = ps.getGeneratedKeys();
        if (rs.next()) {
            companyId = rs.getInt(1);
            session.setAttribute("company_id", companyId);
        }
        rs.close();
        ps.close();
        
        // Update user with company_id
        ps = con.prepareStatement("UPDATE users SET company_id = ? WHERE id = ?");
        ps.setInt(1, companyId);
        ps.setInt(2, adminId);
        ps.executeUpdate();
        ps.close();
        
        // Link admin to company
        ps = con.prepareStatement("INSERT INTO company_admins (admin_id, company_id) VALUES (?, ?)");
        ps.setInt(1, adminId);
        ps.setInt(2, companyId);
        ps.executeUpdate();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }
}

// If still no company found, use default company
if (companyId == null) {
    companyId = 1; // Default company ID
    session.setAttribute("company_id", companyId);
}

// Get company name if not already in session
if (companyName == null || companyName.isEmpty()) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        ps = con.prepareStatement("SELECT name FROM companies WHERE id = ?");
        ps.setInt(1, companyId);
        rs = ps.executeQuery();
        if (rs.next()) {
            companyName = rs.getString("name");
            session.setAttribute("company_name", companyName);
        }
        rs.close();
        ps.close();
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }
}

// Process form submission
String message = "";
String messageType = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    String taskName = request.getParameter("taskName");
    String taskDescription = request.getParameter("taskDescription");
    String employeeEmail = request.getParameter("employeeEmail");
    String dueDateStr = request.getParameter("dueDate");
    String priority = request.getParameter("priority");
    String instructions = request.getParameter("instructions");
    
    // Validate inputs
    if (taskName != null && !taskName.isEmpty() && 
        employeeEmail != null && !employeeEmail.isEmpty()) {
        
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            
            // Get employee ID
            int employeeId = -1;
            ps = con.prepareStatement("SELECT id FROM users WHERE email = ? AND company_id = ?");
            ps.setString(1, employeeEmail);
            ps.setInt(2, companyId);
            rs = ps.executeQuery();
            if (rs.next()) {
                employeeId = rs.getInt("id");
            }
            rs.close();
            ps.close();
            
            if (employeeId != -1) {
                // Convert due date string to Date object
                java.sql.Date dueDate = null;
                if (dueDateStr != null && !dueDateStr.isEmpty()) {
                    dueDate = java.sql.Date.valueOf(dueDateStr);
                }
                
                // Get current date for start_date
                java.sql.Date startDate = new java.sql.Date(System.currentTimeMillis());
                
                // Set finish_date to due date (assuming task will be finished by due date)
                java.sql.Date finishDate = dueDate != null ? dueDate : startDate;
                
                // FIXED: Include all required fields with proper values
                ps = con.prepareStatement(
                    "INSERT INTO tasks (task_name, employee_email, task, due_date, priority, instructions, assigned_by, start_date, finish_date, admin_id, employee_id) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
                
                ps.setString(1, taskName);
                ps.setString(2, employeeEmail);
                ps.setString(3, taskDescription);
                ps.setDate(4, dueDate);
                ps.setString(5, priority);
                ps.setString(6, instructions);
                ps.setString(7, adminName);
                ps.setDate(8, startDate);      // Set start_date to current date
                ps.setDate(9, finishDate);     // Set finish_date to due date or current date
                ps.setInt(10, adminId);
                ps.setInt(11, employeeId);
                
                int result = ps.executeUpdate();
                
                if (result > 0) {
                    message = "Task assigned successfully!";
                    messageType = "success";
                } else {
                    message = "Failed to assign task";
                    messageType = "error";
                }
                ps.close();
            } else {
                message = "Employee not found!";
                messageType = "error";
            }
        } catch (Exception e) {
            message = "Error assigning task: " + e.getMessage();
            messageType = "error";
            e.printStackTrace();
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (con != null) con.close(); } catch (Exception e) {}
        }
    } else {
        message = "Please fill in all required fields!";
        messageType = "error";
    }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Assign Task - TaskSaathi</title>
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
        }
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }
        .sidebar {
            width: 250px;
            background-color: #2c3e50;
            color: white;
            padding: 20px 0;
            position: fixed;
            height: 100vh;
            overflow-y: auto;
        }
        .sidebar-header {
            padding: 0 20px 20px;
            border-bottom: 1px solid #34495e;
            margin-bottom: 20px;
        }
        .sidebar-header h2 {
            font-size: 22px;
            font-weight: 600;
        }
        .sidebar-menu {
            list-style: none;
        }
        .sidebar-menu li {
            margin-bottom: 5px;
        }
        .sidebar-menu a {
            display: block;
            padding: 12px 20px;
            color: #ecf0f1;
            text-decoration: none;
            transition: all 0.3s;
        }
        .sidebar-menu a:hover, .sidebar-menu a.active {
            background-color: #3498db;
            border-left: 4px solid #2980b9;
        }
        .sidebar-menu i {
            margin-right: 10px;
            width: 20px;
            text-align: center;
        }
        .main-content {
            margin-left: 250px;
            padding: 20px;
            width: calc(100% - 250px);
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            background-color: white;
            padding: 15px 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
        }
        .header h1 {
            font-size: 24px;
            color: #2c3e50;
        }
        .user-info {
            display: flex;
            align-items: center;
        }
        .user-info span {
            margin-right: 15px;
        }
        .logout-btn {
            background-color: #e74c3c;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
            transition: background-color 0.3s;
        }
        .logout-btn:hover {
            background-color: #c0392b;
        }
        .form-container {
            background-color: white;
            border-radius: 8px;
            padding: 30px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            margin-bottom: 30px;
        }
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            border-bottom: 1px solid #eee;
            padding-bottom: 10px;
        }
        .section-header h2 {
            font-size: 20px;
            color: #2c3e50;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 500;
        }
        .form-control {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 14px;
        }
        .notification {
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 4px;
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
        .btn {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
        }
        .btn:hover {
            background-color: #2980b9;
        }
    </style>
</head>
<body>
<div class="dashboard-container">
    <!-- Sidebar -->
    <div class="sidebar">
        <div class="sidebar-header">
            <h2>TaskSaathi</h2>
        </div>
        <ul class="sidebar-menu">
            <li><a href="adminDashboard.jsp"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
            <li><a href="manageEmployees.jsp"><i class="fas fa-users"></i> Manage Employees</a></li>
            <li><a href="assignTask.jsp" class="active"><i class="fas fa-tasks"></i> Assign Task</a></li>
            <li><a href="viewAllTasks.jsp"><i class="fas fa-list"></i> View All Tasks</a></li>
            <li><a href="adminDeletedTasks.jsp"><i class="fas fa-trash-alt"></i> Deleted Tasks</a></li>
            <li><a href="#"><i class="fas fa-chart-bar"></i> Reports</a></li>
            <li><a href="#"><i class="fas fa-cog"></i> Settings</a></li>
        </ul>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <!-- Header -->
        <div class="header">
            <h1>Assign Task</h1>
            <div class="user-info">
                <span><strong><%= adminName %></strong> | <%= companyName %></span>
                <a href="logout.jsp" class="logout-btn">Logout</a>
            </div>
        </div>

        <!-- Form Container -->
        <div class="form-container">
            <div class="section-header">
                <h2>New Task Assignment</h2>
            </div>
            
            <%-- Display message if any --%>
            <% 
            if (message != null && !message.isEmpty()) {
            %>
            <div class="notification notification-<%= messageType %>">
                <%= message %>
            </div>
            <%
            }
            %>
            
            <form action="assignTask.jsp" method="post">
                <div class="form-group">
                    <label for="taskName">Task Name <span style="color: red;">*</span></label>
                    <input type="text" id="taskName" name="taskName" class="form-control" required>
                </div>
                
                <div class="form-group">
                    <label for="employeeEmail">Assign To <span style="color: red;">*</span></label>
                    <select id="employeeEmail" name="employeeEmail" class="form-control" required>
                        <option value="">Select Employee</option>
                        <%
                        // Reset variables for this query
                        Connection empCon = null;
                        PreparedStatement empPs = null;
                        ResultSet empRs = null;
                        
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            empCon = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                            empPs = empCon.prepareStatement("SELECT id, name, email FROM users WHERE company_id = ? AND role = 'employee' ORDER BY name");
                            empPs.setInt(1, companyId);
                            empRs = empPs.executeQuery();
                            
                            while (empRs.next()) {
                                String employeeName = empRs.getString("name");
                                String employeeEmailVal = empRs.getString("email");
                        %>
                        <option value="<%= employeeEmailVal %>"><%= employeeName %> (<%= employeeEmailVal %>)</option>
                        <%
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        } finally {
                            try { if (empRs != null) empRs.close(); } catch (Exception e) {}
                            try { if (empPs != null) empPs.close(); } catch (Exception e) {}
                            try { if (empCon != null) empCon.close(); } catch (Exception e) {}
                        }
                        %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="taskDescription">Task Description</label>
                    <textarea id="taskDescription" name="taskDescription" class="form-control"></textarea>
                </div>
                
                <div class="form-group">
                    <label for="dueDate">Due Date</label>
                    <input type="date" id="dueDate" name="dueDate" class="form-control">
                </div>
                
                <div class="form-group">
                    <label for="priority">Priority</label>
                    <select id="priority" name="priority" class="form-control">
                        <option value="Low">Low</option>
                        <option value="Medium" selected>Medium</option>
                        <option value="High">High</option>
                        <option value="Critical">Critical</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="instructions">Instructions</label>
                    <textarea id="instructions" name="instructions" class="form-control"></textarea>
                </div>
                
                <button type="submit" class="btn">Assign Task</button>
            </form>
        </div>
    </div>
</div>
</body>
</html>