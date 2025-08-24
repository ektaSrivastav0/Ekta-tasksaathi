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
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }
}

// Get statistics
int employeeCount = 0;
int newTasksCount = 0;
int inProgressCount = 0;
int completedCount = 0;
int delayedCount = 0;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Get employee count for this company
    ps = con.prepareStatement("SELECT COUNT(*) FROM users WHERE company_id = ? AND role = 'employee'");
    ps.setInt(1, companyId);
    rs = ps.executeQuery();
    if (rs.next()) {
        employeeCount = rs.getInt(1);
    }
    rs.close();
    ps.close();
    
    // Get task counts by status for this company
    ps = con.prepareStatement(
            "SELECT status, COUNT(*) as count FROM tasks t " +
            "JOIN users u ON t.admin_id = u.id " +
            "WHERE u.company_id = ? " +
            "GROUP BY status");
    ps.setInt(1, companyId);
    rs = ps.executeQuery();
    while (rs.next()) {
        String status = rs.getString("status");
        int count = rs.getInt("count");
        
        if ("New".equalsIgnoreCase(status)) {
            newTasksCount = count;
        } else if ("In Progress".equalsIgnoreCase(status)) {
            inProgressCount = count;
        } else if ("Completed".equalsIgnoreCase(status)) {
            completedCount = count;
        } else if ("Delayed".equalsIgnoreCase(status)) {
            delayedCount = count;
        }
    }
} catch (Exception e) {
    e.printStackTrace();
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Admin Dashboard - TaskSaathi</title>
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
        .stats-container {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }
        .stat-card {
            background-color: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            display: flex;
            align-items: center;
        }
        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            font-size: 24px;
            color: white;
        }
        .employees .stat-icon {
            background-color: #3498db;
        }
        .new-tasks .stat-icon {
            background-color: #9b59b6;
        }
        .in-progress .stat-icon {
            background-color: #f39c12;
        }
        .completed .stat-icon {
            background-color: #2ecc71;
        }
        .delayed .stat-icon {
            background-color: #e74c3c;
        }
        .stat-info h3 {
            font-size: 32px;
            margin-bottom: 5px;
        }
        .stat-info p {
            color: #7f8c8d;
            font-size: 14px;
        }
        .tasks-section {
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
        .view-all-btn {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 6px 12px;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            transition: background-color 0.3s;
        }
        .view-all-btn:hover {
            background-color: #2980b9;
        }
        .task-list {
            list-style: none;
        }
        .task-item {
            padding: 15px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .task-item:last-child {
            border-bottom: none;
        }
        .task-info {
            flex: 1;
        }
        .task-title {
            font-weight: 600;
            margin-bottom: 5px;
        }
        .task-meta {
            font-size: 13px;
            color: #7f8c8d;
        }
        .task-status {
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }
        .status-new {
            background-color: #d4e6f1;
            color: #2874a6;
        }
        .status-progress {
            background-color: #fdebd0;
            color: #d68910;
        }
        .status-completed {
            background-color: #d5f4e6;
            color: #27ae60;
        }
        .status-delayed {
            background-color: #fadbd8;
            color: #c0392b;
        }
        .status-pending {
            background-color: #fadbd8;
            color: #c0392b;
        }
        .empty-state {
            text-align: center;
            padding: 30px;
            color: #7f8c8d;
        }
        .empty-state i {
            font-size: 48px;
            margin-bottom: 15px;
            color: #bdc3c7;
        }
        .quick-actions {
            display: flex;
            gap: 20px;
            margin-bottom: 30px;
        }
        .quick-action-card {
            flex: 1;
            background-color: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            text-align: center;
            cursor: pointer;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        .quick-action-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .quick-action-icon {
            font-size: 36px;
            color: #3498db;
            margin-bottom: 15px;
        }
        .quick-action-title {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 10px;
        }
        .quick-action-desc {
            color: #7f8c8d;
            font-size: 14px;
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
            <li><a href="#" class="active"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
            <li><a href="manageEmployees.jsp"><i class="fas fa-users"></i> Manage Employees</a></li>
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
            <h1>Admin Dashboard</h1>
            <div class="user-info">
                <span><strong><%= adminName %></strong> | <%= companyName %></span>
                <a href="logout.jsp" class="logout-btn">Logout</a>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-container">
            <div class="stat-card employees">
                <div class="stat-icon">
                    <i class="fas fa-users"></i>
                </div>
                <div class="stat-info">
                    <h3><%= employeeCount %></h3>
                    <p>Employees</p>
                </div>
            </div>
            <div class="stat-card new-tasks">
                <div class="stat-icon">
                    <i class="fas fa-clipboard-list"></i>
                </div>
                <div class="stat-info">
                    <h3><%= newTasksCount %></h3>
                    <p>New Tasks</p>
                </div>
            </div>
            <div class="stat-card in-progress">
                <div class="stat-icon">
                    <i class="fas fa-spinner"></i>
                </div>
                <div class="stat-info">
                    <h3><%= inProgressCount %></h3>
                    <p>In Progress</p>
                </div>
            </div>
            <div class="stat-card completed">
                <div class="stat-icon">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-info">
                    <h3><%= completedCount %></h3>
                    <p>Completed</p>
                </div>
            </div>
            <div class="stat-card delayed">
                <div class="stat-icon">
                    <i class="fas fa-exclamation-circle"></i>
                </div>
                <div class="stat-info">
                    <h3><%= delayedCount %></h3>
                    <p>Delayed</p>
                </div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="quick-actions">
            <div class="quick-action-card" onclick="window.location.href='manageEmployees.jsp'">
                <div class="quick-action-icon">
                    <i class="fas fa-user-plus"></i>
                </div>
                <div class="quick-action-title">Add Employee</div>
                <div class="quick-action-desc">Add a new employee to your company</div>
            </div>
            <div class="quick-action-card" onclick="window.location.href='assignTask.jsp'">
                <div class="quick-action-icon">
                    <i class="fas fa-tasks"></i>
                </div>
                <div class="quick-action-title">Assign Task</div>
                <div class="quick-action-desc">Assign a new task to an employee</div>
            </div>
            <div class="quick-action-card" onclick="window.location.href='viewAllTasks.jsp'">
                <div class="quick-action-icon">
                    <i class="fas fa-list"></i>
                </div>
                <div class="quick-action-title">View All Tasks</div>
                <div class="quick-action-desc">View and manage all tasks</div>
            </div>
        </div>

        <!-- Recent Tasks Section -->
        <div class="tasks-section">
            <div class="section-header">
                <h2>Recent Tasks</h2>
                <button class="view-all-btn" onclick="window.location.href='viewAllTasks.jsp'">View All</button>
            </div>
            <ul class="task-list">
                <%
                // Reset variables for this query
                con = null;
                ps = null;
                rs = null;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                    ps = con.prepareStatement(
                        "SELECT t.id, t.task_name, t.priority, t.due_date, t.status, u.name AS employee_name " +
                        "FROM tasks t " +
                        "JOIN users u ON t.employee_id = u.id " +
                        "JOIN users a ON t.admin_id = a.id " +
                        "WHERE a.company_id = ? " +
                        "ORDER BY t.created_at DESC LIMIT 5");
                    
                    ps.setInt(1, companyId);
                    rs = ps.executeQuery();
                    
                    boolean hasTasks = false;
                    while (rs.next()) {
                        hasTasks = true;
                        int taskId = rs.getInt("id");
                        String taskName = rs.getString("task_name");
                        String priority = rs.getString("priority");
                        Date dueDate = rs.getDate("due_date");
                        String status = rs.getString("status");
                        String employeeName = rs.getString("employee_name");
                        
                        String statusClass = "";
                        if ("New".equalsIgnoreCase(status)) {
                            statusClass = "status-new";
                        } else if ("In Progress".equalsIgnoreCase(status)) {
                            statusClass = "status-progress";
                        } else if ("Completed".equalsIgnoreCase(status)) {
                            statusClass = "status-completed";
                        } else if ("Delayed".equalsIgnoreCase(status)) {
                            statusClass = "status-delayed";
                        } else if ("Pending".equalsIgnoreCase(status)) {
                            statusClass = "status-pending";
                        }
                %>
                <li class="task-item">
                    <div class="task-info">
                        <div class="task-title"><%= taskName %></div>
                        <div class="task-meta">Assigned to: <%= employeeName %> | Due: <%= dueDate != null ? dueDate.toString() : "N/A" %></div>
                    </div>
                    <div class="task-status <%= statusClass %>"><%= status %></div>
                </li>
                <%
                    }
                    
                    if (!hasTasks) {
                %>
                <li class="empty-state">
                    <i class="fas fa-tasks"></i>
                    <p>No tasks assigned yet</p>
                </li>
                <%
                    }
                } catch (Exception e) {
                    out.println("<li class='empty-state'><p style='color:red;'>Error loading tasks: " + e.getMessage() + "</p></li>");
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception e) {}
                    try { if (ps != null) ps.close(); } catch (Exception e) {}
                    try { if (con != null) con.close(); } catch (Exception e) {}
                }
                %>
            </ul>
        </div>
    </div>
</div>

<script>
function updateTaskStatus(taskId, newStatus) {
    if (confirm('Are you sure you want to update this task status to ' + newStatus + '?')) {
        var form = document.createElement('form');
        form.method = 'POST';
        form.action = 'updateTaskStatus.jsp';
        
        var taskIdInput = document.createElement('input');
        taskIdInput.type = 'hidden';
        taskIdInput.name = 'taskId';
        taskIdInput.value = taskId;
        
        var statusInput = document.createElement('input');
        statusInput.type = 'hidden';
        statusInput.name = 'status';
        statusInput.value = newStatus;
        
        form.appendChild(taskIdInput);
        form.appendChild(statusInput);
        document.body.appendChild(form);
        form.submit();
    }
}

function viewTaskDetails(taskId) {
    window.location.href = 'viewTask.jsp?taskId=' + taskId;
}
</script>
</body>
</html>