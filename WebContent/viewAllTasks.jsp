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

// Get filter parameters
String statusFilter = request.getParameter("status");
String employeeFilter = request.getParameter("employee");
String priorityFilter = request.getParameter("priority");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>View All Tasks - TaskSaathi</title>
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
        .filter-section {
            display: flex;
            gap: 15px;
            margin-bottom: 20px;
        }
        .filter-group {
            flex: 1;
        }
        .filter-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 500;
        }
        .filter-control {
            width: 100%;
            padding: 8px;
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
        .no-tasks {
            text-align: center;
            padding: 20px;
            color: #666;
            font-style: italic;
        }
        .status-pending {
            color: #f59e0b;
            font-weight: 600;
        }
        .status-completed {
            color: #10b981;
            font-weight: 600;
        }
        .status-delayed {
            color: #ef4444;
            font-weight: 600;
        }
        .priority-high {
            color: #ef4444;
            font-weight: 600;
        }
        .priority-medium {
            color: #f59e0b;
            font-weight: 600;
        }
        .priority-low {
            color: #10b981;
            font-weight: 600;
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
                <li><a href="manageEmployees.jsp"><i class="fas fa-users"></i> Manage Employees</a></li>
                <li><a href="assignTask.jsp"><i class="fas fa-tasks"></i> Assign Task</a></li>
                <li><a href="viewAllTasks.jsp" class="active"><i class="fas fa-list"></i> View All Tasks</a></li>
                <li><a href="adminDeletedTasks.jsp"><i class="fas fa-trash-alt"></i> Deleted Tasks</a></li>
                <li><a href="#"><i class="fas fa-chart-bar"></i> Reports</a></li>
                <li><a href="#"><i class="fas fa-cog"></i> Settings</a></li>
            </ul>
        </div>
        
        <!-- Main Content -->
        <div class="main-content">
            <!-- Header -->
            <div class="header">
                <h1>View All Tasks</h1>
                <div class="user-info">
                    <span><strong><%= adminName %></strong></span>
                    <a href="logout.jsp" class="logout-btn">Logout</a>
                </div>
            </div>
            
            <!-- Notification for success/error messages -->
            <% if (request.getParameter("success") != null) { %>
                <div class="notification notification-success">
                    <%= request.getParameter("success") %>
                </div>
            <% } %>
            <% if (request.getParameter("error") != null) { %>
                <div class="notification notification-error">
                    <%= request.getParameter("error") %>
                </div>
            <% } %>
            
            <!-- Filters Section -->
            <div class="content-section">
                <div class="section-header">
                    <h2>Filter Tasks</h2>
                </div>
                <form method="get" action="viewAllTasks.jsp">
                    <div class="filter-section">
                        <div class="filter-group">
                            <label for="status">Status</label>
                            <select id="status" name="status" class="filter-control">
                                <option value="">All Statuses</option>
                                <option value="New" <%= "New".equals(statusFilter) ? "selected" : "" %>>New</option>
                                <option value="In Progress" <%= "In Progress".equals(statusFilter) ? "selected" : "" %>>In Progress</option>
                                <option value="Completed" <%= "Completed".equals(statusFilter) ? "selected" : "" %>>Completed</option>
                                <option value="Delayed" <%= "Delayed".equals(statusFilter) ? "selected" : "" %>>Delayed</option>
                                <option value="Pending" <%= "Pending".equals(statusFilter) ? "selected" : "" %>>Pending</option>
                            </select>
                        </div>
                        <div class="filter-group">
                            <label for="employee">Employee</label>
                            <select id="employee" name="employee" class="filter-control">
                                <option value="">All Employees</option>
                                <%
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                                    
                                    // Get employees for this company
                                    ps = con.prepareStatement(
                                        "SELECT id, name FROM users WHERE company_id = ? AND role = 'employee' ORDER BY name"
                                    );
                                    ps.setInt(1, companyId);
                                    rs = ps.executeQuery();
                                    
                                    while (rs.next()) {
                                        int employeeId = rs.getInt("id");
                                        String name = rs.getString("name");
                                        
                                        String selected = "";
                                        if (employeeFilter != null && employeeFilter.equals(String.valueOf(employeeId))) {
                                            selected = "selected";
                                        }
                                %>
                                <option value="<%= employeeId %>" <%= selected %>><%= name %></option>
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
                            </select>
                        </div>
                        <div class="filter-group">
                            <label for="priority">Priority</label>
                            <select id="priority" name="priority" class="filter-control">
                                <option value="">All Priorities</option>
                                <option value="High" <%= "High".equals(priorityFilter) ? "selected" : "" %>>High</option>
                                <option value="Medium" <%= "Medium".equals(priorityFilter) ? "selected" : "" %>>Medium</option>
                                <option value="Low" <%= "Low".equals(priorityFilter) ? "selected" : "" %>>Low</option>
                            </select>
                        </div>
                        <div class="filter-group" style="display: flex; align-items: flex-end;">
                            <button type="submit" class="btn-primary">Apply Filters</button>
                        </div>
                    </div>
                </form>
            </div>
            
            <!-- Tasks List Section -->
            <div class="content-section">
                <div class="section-header">
                    <h2>Tasks List</h2>
                    <a href="assignTask.jsp" class="btn-primary">Assign New Task</a>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Task Name</th>
                            <th>Employee</th>
                            <th>Priority</th>
                            <th>Due Date</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                            
                            // Build the query with filters
                            String query = 
                                "SELECT t.id, t.task_name, t.priority, t.due_date, t.status, u.name AS employee_name, u.id AS employee_id " +
                                "FROM tasks t " +
                                "JOIN users u ON t.employee_id = u.id " +
                                "WHERE t.admin_id IN (SELECT admin_id FROM company_admins WHERE company_id = ?) ";
                            
                            if (statusFilter != null && !statusFilter.isEmpty()) {
                                query += "AND t.status = ? ";
                            }
                            
                            if (employeeFilter != null && !employeeFilter.isEmpty()) {
                                query += "AND t.employee_id = ? ";
                            }
                            
                            if (priorityFilter != null && !priorityFilter.isEmpty()) {
                                query += "AND t.priority = ? ";
                            }
                            
                            query += "ORDER BY t.due_date ASC";
                            
                            ps = con.prepareStatement(query);
                            
                            int paramIndex = 1;
                            ps.setInt(paramIndex++, companyId);
                            
                            if (statusFilter != null && !statusFilter.isEmpty()) {
                                ps.setString(paramIndex++, statusFilter);
                            }
                            
                            if (employeeFilter != null && !employeeFilter.isEmpty()) {
                                ps.setInt(paramIndex++, Integer.parseInt(employeeFilter));
                            }
                            
                            if (priorityFilter != null && !priorityFilter.isEmpty()) {
                                ps.setString(paramIndex++, priorityFilter);
                            }
                            
                            rs = ps.executeQuery();
                            
                            boolean hasTasks = false;
                            while (rs.next()) {
                                hasTasks = true;
                                int taskId = rs.getInt("id");
                                String taskName = rs.getString("task_name");
                                String employeeName = rs.getString("employee_name");
                                int employeeId = rs.getInt("employee_id");
                                String priority = rs.getString("priority");
                                Date dueDate = rs.getDate("due_date");
                                String status = rs.getString("status");
                                
                                String statusClass = "";
                                if ("New".equalsIgnoreCase(status)) {
                                    statusClass = "status-pending";
                                } else if ("In Progress".equalsIgnoreCase(status)) {
                                    statusClass = "status-pending";
                                } else if ("Completed".equalsIgnoreCase(status)) {
                                    statusClass = "status-completed";
                                } else if ("Delayed".equalsIgnoreCase(status)) {
                                    statusClass = "status-delayed";
                                } else if ("Pending".equalsIgnoreCase(status)) {
                                    statusClass = "status-pending";
                                }
                                
                                String priorityClass = "";
                                if ("High".equalsIgnoreCase(priority)) {
                                    priorityClass = "priority-high";
                                } else if ("Medium".equalsIgnoreCase(priority)) {
                                    priorityClass = "priority-medium";
                                } else if ("Low".equalsIgnoreCase(priority)) {
                                    priorityClass = "priority-low";
                                }
                        %>
                        <tr>
                            <td><%= taskName %></td>
                            <td><%= employeeName %></td>
                            <td class="<%= priorityClass %>"><%= priority %></td>
                            <td><%= dueDate != null ? dueDate.toString() : "N/A" %></td>
                            <td class="<%= statusClass %>"><%= status %></td>
                            <td>
                                <button class="action-btn" onclick="viewTaskDetails(<%= taskId %>)">View</button>
                                <button class="action-btn" onclick="editTask(<%= taskId %>)">Edit</button>
                                <button class="action-btn delete-btn" onclick="deleteTask(<%= taskId %>)">Delete</button>
                            </td>
                        </tr>
                        <%
                            }
                            
                            if (!hasTasks) {
                        %>
                        <tr>
                            <td colspan="6" class="no-tasks">No tasks found</td>
                        </tr>
                        <%
                            }
                            
                            rs.close();
                            ps.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='6' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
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
        function viewTaskDetails(taskId) {
            window.location.href = 'viewTaskDetails.jsp?taskId=' + taskId;
        }
        
        function editTask(taskId) {
            window.location.href = 'editTask.jsp?taskId=' + taskId;
        }
        
        function deleteTask(taskId) {
            if (confirm('Are you sure you want to delete this task?')) {
                // Create a form to submit the deletion
                var form = document.createElement('form');
                form.method = 'POST';
                form.action = 'deleteTask.jsp';
                
                var taskIdInput = document.createElement('input');
                taskIdInput.type = 'hidden';
                taskIdInput.name = 'taskId';
                taskIdInput.value = taskId;
                
                form.appendChild(taskIdInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
    </script>
</body>
</html>