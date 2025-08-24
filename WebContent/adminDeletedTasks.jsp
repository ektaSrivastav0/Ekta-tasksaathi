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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Deleted Tasks - TaskSaathi</title>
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
        .back-btn {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 8px 15px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-block;
            margin-bottom: 20px;
        }
        .back-btn:hover {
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
                <li><a href="assignTask.jsp"><i class="fas fa-tasks"></i> Assign Task</a></li>
                <li><a href="viewAllTasks.jsp"><i class="fas fa-list"></i> View All Tasks</a></li>
                <li><a href="adminDeletedTasks.jsp" class="active"><i class="fas fa-trash-alt"></i> Deleted Tasks</a></li>
                <li><a href="#"><i class="fas fa-chart-bar"></i> Reports</a></li>
                <li><a href="#"><i class="fas fa-cog"></i> Settings</a></li>
            </ul>
        </div>
        
        <!-- Main Content -->
        <div class="main-content">
            <!-- Header -->
            <div class="header">
                <h1>Deleted Tasks</h1>
                <div class="user-info">
                    <span><strong><%= adminName %></strong></span>
                    <a href="logout.jsp" class="logout-btn">Logout</a>
                </div>
            </div>
            
            <!-- Tasks List Section -->
            <div class="content-section">
                <div class="section-header">
                    <h2>Deleted Tasks List</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Task Name</th>
                            <th>Employee</th>
                            <th>Priority</th>
                            <th>Due Date</th>
                            <th>Status</th>
                            <th>Deleted By</th>
                            <th>Deleted At</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                        try {
                            Class.forName("com.mysql.cj.jdbc.Driver");
                            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                            
                            // Get deleted tasks for this company
                            ps = con.prepareStatement(
                                "SELECT dt.task_name, dt.priority, dt.due_date, dt.status, dt.deleted_at, " +
                                "u.name AS employee_name, a.name AS deleted_by_name " +
                                "FROM deleted_tasks dt " +
                                "JOIN users u ON dt.employee_id = u.id " +
                                "JOIN users a ON dt.assigned_by = a.email " +
                                "WHERE dt.employee_id IN (SELECT id FROM users WHERE company_id = ?) " +
                                "ORDER BY dt.deleted_at DESC"
                            );
                            ps.setInt(1, companyId);
                            rs = ps.executeQuery();
                            
                            boolean hasTasks = false;
                            while (rs.next()) {
                                hasTasks = true;
                                String taskName = rs.getString("task_name");
                                String employeeName = rs.getString("employee_name");
                                String priority = rs.getString("priority");
                                Date dueDate = rs.getDate("due_date");
                                String status = rs.getString("status");
                                Timestamp deletedAt = rs.getTimestamp("deleted_at");
                                String deletedByName = rs.getString("deleted_by_name");
                                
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
                            <td><%= deletedByName %></td>
                            <td><%= deletedAt.toString() %></td>
                        </tr>
                        <%
                            }
                            
                            if (!hasTasks) {
                        %>
                        <tr>
                            <td colspan="7" class="no-tasks">No deleted tasks found</td>
                        </tr>
                        <%
                            }
                            
                            rs.close();
                            ps.close();
                        } catch (Exception e) {
                            out.println("<tr><td colspan='7' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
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
</body>
</html>