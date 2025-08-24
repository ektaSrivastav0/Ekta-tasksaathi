<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
if (role == null || !"employee".equalsIgnoreCase(role)) {
    response.sendRedirect("login.jsp");
    return;
}
String name = (String) session.getAttribute("name");
String company = (String) session.getAttribute("company_name");
Integer employeeId = (Integer) session.getAttribute("employee_id");
String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
// Get task counts
int newTasksCount = 0;
int inProgressCount = 0;
int completedCount = 0;
int pendingCount = 0;
int deletedTasksCount = 0;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Get task counts by status
    ps = con.prepareStatement("SELECT status, COUNT(*) as count FROM tasks WHERE employee_id = ? GROUP BY status");
    ps.setInt(1, employeeId);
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
        } else if ("Pending".equalsIgnoreCase(status)) {
            pendingCount = count;
        }
    }
    
    rs.close();
    ps.close();
    
    // Get deleted tasks count
    ps = con.prepareStatement("SELECT COUNT(*) as count FROM deleted_tasks WHERE employee_id = ?");
    ps.setInt(1, employeeId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        deletedTasksCount = rs.getInt("count");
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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Employee Dashboard - TaskSaathi</title>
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
        .new-tasks .stat-icon {
            background-color: #3498db;
        }
        .in-progress .stat-icon {
            background-color: #f39c12;
        }
        .completed .stat-icon {
            background-color: #2ecc71;
        }
        .pending .stat-icon {
            background-color: #e74c3c;
        }
        .deleted-tasks .stat-icon {
            background-color: #95a5a6;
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
        .task-actions {
            display: flex;
            gap: 10px;
        }
        .task-actions button {
            background: none;
            border: none;
            color: #3498db;
            cursor: pointer;
            font-size: 14px;
        }
        .task-actions button:hover {
            color: #2980b9;
        }
        .deleted-task-item {
            background-color: #f8f9fa;
            border-left: 4px solid #95a5a6;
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
                <li><a href="taskList.jsp"><i class="fas fa-tasks"></i> View My Tasks</a></li>
                <li><a href="#"><i class="fas fa-calendar-alt"></i> Calendar</a></li>
                <li><a href="#"><i class="fas fa-chart-bar"></i> Reports</a></li>
                <li><a href="#"><i class="fas fa-cog"></i> Settings</a></li>
            </ul>
        </div>
        
        <!-- Main Content -->
        <div class="main-content">
            <!-- Header -->
            <div class="header">
                <h1>Employee Dashboard</h1>
                <div class="user-info">
                    <span><strong><%= name %></strong> | <%= company %></span>
                    <a href="logout.jsp" class="logout-btn">Logout</a>
                </div>
            </div>
            
            <!-- Stats Cards -->
            <div class="stats-container">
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
                
                <div class="stat-card pending">
                    <div class="stat-icon">
                        <i class="fas fa-exclamation-circle"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= pendingCount %></h3>
                        <p>Pending</p>
                    </div>
                </div>
                
                <div class="stat-card deleted-tasks">
                    <div class="stat-icon">
                        <i class="fas fa-trash-alt"></i>
                    </div>
                    <div class="stat-info">
                        <h3><%= deletedTasksCount %></h3>
                        <p>Deleted Tasks</p>
                    </div>
                </div>
            </div>
            
            <!-- Deleted Tasks Section -->
            <div class="tasks-section">
                <div class="section-header">
                    <h2>Recently Deleted Tasks</h2>
                    <button class="view-all-btn" onclick="window.location.href='deletedTasks.jsp'">View All</button>
                </div>
                <ul class="task-list">
                    <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                        
                        // Get recently deleted tasks
                        ps = con.prepareStatement(
                            "SELECT task_name, priority, due_date, status, deleted_at " +
                            "FROM deleted_tasks " +
                            "WHERE employee_id = ? " +
                            "ORDER BY deleted_at DESC LIMIT 5"
                        );
                        ps.setInt(1, employeeId);
                        rs = ps.executeQuery();
                        
                        boolean hasDeletedTasks = false;
                        while (rs.next()) {
                            hasDeletedTasks = true;
                            String taskName = rs.getString("task_name");
                            String priority = rs.getString("priority");
                            Date dueDate = rs.getDate("due_date");
                            String status = rs.getString("status");
                            Timestamp deletedAt = rs.getTimestamp("deleted_at");
                    %>
                    <li class="task-item deleted-task-item">
                        <div class="task-info">
                            <div class="task-title"><%= taskName %></div>
                            <div class="task-meta">Due: <%= dueDate != null ? dueDate.toString() : "N/A" %> | Priority: <%= priority %> | Deleted: <%= deletedAt.toString() %></div>
                        </div>
                        <div class="task-status"><%= status %></div>
                    </li>
                    <%
                        }
                        
                        if (!hasDeletedTasks) {
                    %>
                    <li class="empty-state">
                        <i class="fas fa-trash-alt"></i>
                        <p>No deleted tasks</p>
                    </li>
                    <%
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
                    %>
                </ul>
            </div>
            
            <!-- New Tasks Section -->
            <div class="tasks-section">
                <div class="section-header">
                    <h2>New Tasks</h2>
                    <button class="view-all-btn" onclick="window.location.href='taskList.jsp?status=New'">View All</button>
                </div>
                <ul class="task-list">
                    <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                        
                        // Get new tasks
                        ps = con.prepareStatement("SELECT id, task_name, due_date, priority FROM tasks WHERE employee_id = ? AND status = 'New' ORDER BY due_date ASC LIMIT 5");
                        ps.setInt(1, employeeId);
                        rs = ps.executeQuery();
                        
                        boolean hasNewTasks = false;
                        while (rs.next()) {
                            hasNewTasks = true;
                            int taskId = rs.getInt("id");
                            String taskName = rs.getString("task_name");
                            Date dueDate = rs.getDate("due_date");
                            String priority = rs.getString("priority");
                    %>
                    <li class="task-item">
                        <div class="task-info">
                            <div class="task-title"><%= taskName %></div>
                            <div class="task-meta">Due: <%= dueDate.toString() %> | Priority: <%= priority %></div>
                        </div>
                        <div class="task-actions">
                            <button onclick="updateTaskStatus(<%= taskId %>, 'In Progress')"><i class="fas fa-play"></i> Start</button>
                            <button onclick="viewTaskDetails(<%= taskId %>)"><i class="fas fa-eye"></i> View</button>
                        </div>
                    </li>
                    <%
                        }
                        
                        if (!hasNewTasks) {
                    %>
                    <li class="empty-state">
                        <i class="fas fa-clipboard-list"></i>
                        <p>No new tasks assigned</p>
                    </li>
                    <%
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
                    %>
                </ul>
            </div>
            
            <!-- In Progress Tasks Section -->
            <div class="tasks-section">
                <div class="section-header">
                    <h2>In Progress</h2>
                    <button class="view-all-btn" onclick="window.location.href='taskList.jsp?status=In Progress'">View All</button>
                </div>
                <ul class="task-list">
                    <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                        
                        // Get in progress tasks
                        ps = con.prepareStatement("SELECT id, task_name, due_date, priority FROM tasks WHERE employee_id = ? AND status = 'In Progress' ORDER BY due_date ASC LIMIT 5");
                        ps.setInt(1, employeeId);
                        rs = ps.executeQuery();
                        
                        boolean hasInProgressTasks = false;
                        while (rs.next()) {
                            hasInProgressTasks = true;
                            int taskId = rs.getInt("id");
                            String taskName = rs.getString("task_name");
                            Date dueDate = rs.getDate("due_date");
                            String priority = rs.getString("priority");
                    %>
                    <li class="task-item">
                        <div class="task-info">
                            <div class="task-title"><%= taskName %></div>
                            <div class="task-meta">Due: <%= dueDate.toString() %> | Priority: <%= priority %></div>
                        </div>
                        <div class="task-actions">
                            <button onclick="updateTaskStatus(<%= taskId %>, 'Completed')"><i class="fas fa-check"></i> Complete</button>
                            <button onclick="viewTaskDetails(<%= taskId %>)"><i class="fas fa-eye"></i> View</button>
                        </div>
                    </li>
                    <%
                        }
                        
                        if (!hasInProgressTasks) {
                    %>
                    <li class="empty-state">
                        <i class="fas fa-spinner"></i>
                        <p>No tasks in progress</p>
                    </li>
                    <%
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
                    %>
                </ul>
            </div>
        </div>
    </div>
    <script>
        function updateTaskStatus(taskId, newStatus) {
            if (confirm('Are you sure you want to update this task status to ' + newStatus + '?')) {
                // Create a form to submit the update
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
            window.location.href = 'viewTasks.jsp?taskId=' + taskId;
        }
    </script>
</body>
</html>