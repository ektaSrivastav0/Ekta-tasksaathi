<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
Integer adminId = (Integer) session.getAttribute("user_id");
String adminName = (String) session.getAttribute("name");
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

// Get company ID for this admin
int companyId = -1;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    ps = con.prepareStatement("SELECT company_id FROM company_admins WHERE admin_id = ?");
    ps.setInt(1, adminId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        companyId = rs.getInt("company_id");
    }
    
    rs.close();
    ps.close();
} catch (Exception e) {
    out.println("Error: " + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}

// If no company found, redirect to error page
if (companyId == -1) {
    response.sendRedirect("error.jsp?msg=Company not found for admin");
    return;
}

// Get company name
String companyName = "";
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    ps = con.prepareStatement("SELECT name FROM companies WHERE id = ?");
    ps.setInt(1, companyId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        companyName = rs.getString("name");
    }
    
    rs.close();
    ps.close();
} catch (Exception e) {
    out.println("Error: " + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}

// Check if department column exists in users table, add it if not
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Check if department column exists
    DatabaseMetaData metaData = con.getMetaData();
    rs = metaData.getColumns(null, null, "users", "department");
    
    if (!rs.next()) {
        // Column doesn't exist, add it
        ps = con.prepareStatement("ALTER TABLE users ADD COLUMN department VARCHAR(100)");
        ps.executeUpdate();
        ps.close();
    }
    
    rs.close();
} catch (Exception e) {
    out.println("Error checking/adding department column: " + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}

// Process form submission
String message = "";
String messageType = "";
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String department = request.getParameter("department");
    
    if (name != null && !name.isEmpty() && email != null && !email.isEmpty() && department != null && !department.isEmpty()) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            
            // Check if email already exists as an EMPLOYEE in the same company
            ps = con.prepareStatement("SELECT id FROM users WHERE email = ? AND role = 'employee' AND company_id = ?");
            ps.setString(1, email);
            ps.setInt(2, companyId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                message = "This employee already exists in your company!";
                messageType = "error";
            } else {
                // Generate a default password
                String defaultPassword = "password123";
                
                // Insert new employee
                ps = con.prepareStatement("INSERT INTO users (name, email, password, role, company_id, department) VALUES (?, ?, ?, 'employee', ?, ?)");
                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, defaultPassword);
                ps.setInt(4, companyId);
                ps.setString(5, department);
                
                int result = ps.executeUpdate();
                
                if (result > 0) {
                    message = "Employee added successfully!";
                    messageType = "success";
                } else {
                    message = "Failed to add employee!";
                    messageType = "error";
                }
            }
            
            rs.close();
            ps.close();
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
            messageType = "error";
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (ps != null) ps.close(); } catch (Exception e) {}
            try { if (con != null) con.close(); } catch (Exception e) {}
        }
    } else {
        message = "Please fill in all fields!";
        messageType = "error";
    }
}
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Manage Employees - TaskSaathi</title>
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
        .content-section {
            background-color: white;
            border-radius: 8px;
            padding: 20px;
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
        .btn-primary {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-block;
        }
        .btn-primary:hover {
            background-color: #2980b9;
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
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        th, td {
            padding: 12px 15px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background-color: #3B7463;
            color: white;
            font-weight: 600;
        }
        tr:nth-child(even) {
            background-color: #f2f2f2;
        }
        tr:hover {
            background-color: #e9f7ef;
        }
        .no-employees {
            text-align: center;
            padding: 20px;
            color: #666;
            font-style: italic;
        }
        .action-btn {
            background: none;
            border: none;
            color: #3498db;
            cursor: pointer;
            font-size: 14px;
            margin-right: 10px;
        }
        .action-btn:hover {
            color: #2980b9;
        }
        .delete-btn {
            color: #e74c3c;
        }
        .delete-btn:hover {
            color: #c0392b;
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
                <li><a href="manageEmployees.jsp" class="active"><i class="fas fa-users"></i> Manage Employees</a></li>
                <li><a href="assignTask.jsp"><i class="fas fa-tasks"></i> Assign Task</a></li>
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
                <h1>Manage Employees</h1>
                <div class="user-info">
                    <span><strong><%= adminName %></strong> | <%= companyName %></span>
                    <a href="logout.jsp" class="logout-btn">Logout</a>
                </div>
            </div>
            
            <!-- Notification for success/error messages -->
            <% if (!message.isEmpty()) { %>
                <div class="notification notification-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>
            
            <!-- Add Employee Section -->
            <div class="content-section">
                <div class="section-header">
                    <h2>Add New Employee</h2>
                </div>
                <form action="manageEmployees.jsp" method="post">
                    <div class="form-group">
                        <label for="name">Full Name</label>
                        <input type="text" id="name" name="name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="email">Email ID</label>
                        <input type="email" id="email" name="email" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="department">Department</label>
                        <input type="text" id="department" name="department" class="form-control" required>
                    </div>
                    <button type="submit" class="btn-primary">Add Employee</button>
                </form>
            </div>
            
            <!-- Employees List Section -->
            <div class="content-section">
                <div class="section-header">
                    <h2>Employees List</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Department</th>
                            <th>Tasks Assigned</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                            
                            // Get employees for this company
                            ps = con.prepareStatement(
                                "SELECT u.id, u.name, u.email, u.department, " +
                                "(SELECT COUNT(*) FROM tasks WHERE employee_id = u.id) AS task_count " +
                                "FROM users u " +
                                "WHERE u.company_id = ? AND u.role = 'employee' " +
                                "ORDER BY u.name"
                            );
                            ps.setInt(1, companyId);
                            rs = ps.executeQuery();
                            
                            boolean hasEmployees = false;
                            while (rs.next()) {
                                hasEmployees = true;
                                int employeeId = rs.getInt("id");
                                String name = rs.getString("name");
                                String email = rs.getString("email");
                                String department = rs.getString("department");
                                int taskCount = rs.getInt("task_count");
                        %>
                        <tr>
                            <td><%= name %></td>
                            <td><%= email %></td>
                            <td><%= department != null ? department : "Not specified" %></td>
                            <td><%= taskCount %></td>
                            <td>
                                <button class="action-btn" onclick="viewEmployeeTasks(<%= employeeId %>)">View Tasks</button>
                                <button class="action-btn" onclick="assignTaskToEmployee(<%= employeeId %>, '<%= name %>')">Assign Task</button>
                                <button class="action-btn delete-btn" onclick="deleteEmployee(<%= employeeId %>, '<%= name %>')">Delete</button>
                            </td>
                        </tr>
                        <%
                            }
                            
                            if (!hasEmployees) {
                        %>
                        <tr>
                            <td colspan="5" class="no-employees">No employees found</td>
                        </tr>
                        <%
                            }
                            
                            rs.close();
                            ps.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='5' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
                        } finally {
                            try { if (rs != null) rs.close(); } catch (Exception e) {}
                            try { if (ps != null) ps.close(); } catch (Exception e) {}
                            try { if (con != null) con.close(); } catch (Exception e) {}
                        }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <script>
        function viewEmployeeTasks(employeeId) {
            window.location.href = 'viewEmployeeTasks.jsp?employeeId=' + employeeId;
        }
        
        function assignTaskToEmployee(employeeId, employeeName) {
            window.location.href = 'assignTask.jsp?employeeId=' + employeeId + '&employeeName=' + encodeURIComponent(employeeName);
        }
        
        function deleteEmployee(employeeId, employeeName) {
            if (confirm('Are you sure you want to delete ' + employeeName + '? This will also delete all tasks assigned to this employee.')) {
                // Create a form to submit the deletion
                var form = document.createElement('form');
                form.method = 'POST';
                form.action = 'deleteEmployee.jsp';
                
                var employeeIdInput = document.createElement('input');
                employeeIdInput.type = 'hidden';
                employeeIdInput.name = 'employeeId';
                employeeIdInput.value = employeeId;
                
                form.appendChild(employeeIdInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
    </script>
</body>
</html>