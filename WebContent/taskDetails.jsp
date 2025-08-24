<%@ page import="java.sql.*" %>
<%
String taskIdParam = request.getParameter("taskId");
Integer employeeId = (Integer) session.getAttribute("employee_id");
String role = (String) session.getAttribute("role");

if (taskIdParam == null || employeeId == null || !"employee".equalsIgnoreCase(role)) {
    response.sendRedirect("employeeDashboard.jsp");
    return;
}

int taskId = Integer.parseInt(taskIdParam);
String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

// Task details
String taskName = "";
String taskDescription = "";
Date startDate = null;
Date dueDate = null;
Date finishDate = null;
String priority = "";
String status = "";
String adminName = "";
String adminEmail = "";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Task Details - TaskSaathi</title>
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
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        .header h1 {
            font-size: 24px;
            color: #2c3e50;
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
        }
        .back-btn:hover {
            background-color: #2980b9;
        }
        .task-card {
            background-color: white;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            padding: 20px;
            margin-bottom: 20px;
        }
        .task-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 20px;
        }
        .task-title {
            font-size: 22px;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 5px;
        }
        .task-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin-top: 10px;
        }
        .meta-item {
            display: flex;
            align-items: center;
        }
        .meta-item i {
            margin-right: 5px;
            color: #7f8c8d;
        }
        .status-badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 14px;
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
        .priority-high {
            color: #e74c3c;
        }
        .priority-medium {
            color: #f39c12;
        }
        .priority-low {
            color: #2ecc71;
        }
        .task-description {
            margin: 20px 0;
            line-height: 1.6;
        }
        .task-actions {
            display: flex;
            gap: 10px;
            margin-top: 20px;
        }
        .task-actions button {
            padding: 8px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
        }
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        .btn-primary:hover {
            background-color: #2980b9;
        }
        .btn-success {
            background-color: #2ecc71;
            color: white;
        }
        .btn-success:hover {
            background-color: #27ae60;
        }
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 15px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }
        .comments-section, .attachments-section {
            background-color: white;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
            padding: 20px;
            margin-bottom: 20px;
        }
        .comment-form, .attachment-form {
            margin-top: 15px;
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
        textarea.form-control {
            min-height: 100px;
            resize: vertical;
        }
        .btn-submit {
            background-color: #3498db;
            color: white;
            border: none;
            padding: 10px 15px;
            border-radius: 4px;
            cursor: pointer;
            font-weight: 500;
        }
        .btn-submit:hover {
            background-color: #2980b9;
        }
        .comment-list {
            margin-top: 20px;
        }
        .comment-item {
            padding: 15px;
            border-bottom: 1px solid #eee;
        }
        .comment-item:last-child {
            border-bottom: none;
        }
        .comment-header {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
        }
        .comment-author {
            font-weight: 600;
        }
        .comment-date {
            font-size: 12px;
            color: #7f8c8d;
        }
        .comment-text {
            line-height: 1.5;
        }
        .attachment-list {
            margin-top: 20px;
        }
        .attachment-item {
            display: flex;
            align-items: center;
            padding: 10px 0;
            border-bottom: 1px solid #eee;
        }
        .attachment-item:last-child {
            border-bottom: none;
        }
        .attachment-icon {
            width: 40px;
            height: 40px;
            background-color: #f8f9fa;
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            color: #3498db;
        }
        .attachment-info {
            flex: 1;
        }
        .attachment-name {
            font-weight: 500;
            margin-bottom: 3px;
        }
        .attachment-meta {
            font-size: 12px;
            color: #7f8c8d;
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
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Task Details</h1>
            <a href="employeeDashboard.jsp" class="back-btn"><i class="fas fa-arrow-left"></i> Back to Dashboard</a>
        </div>
        
        <div class="task-card">
            <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                
                // Get task details
                ps = con.prepareStatement(
                    "SELECT t.task_name, t.task, t.start_date, t.due_date, t.finish_date, t.priority, t.status, " +
                    "u.name AS admin_name, u.email AS admin_email " +
                    "FROM tasks t " +
                    "JOIN users u ON t.admin_id = u.id " +
                    "WHERE t.id = ? AND t.employee_id = ?"
                );
                ps.setInt(1, taskId);
                ps.setInt(2, employeeId);
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    taskName = rs.getString("task_name");
                    taskDescription = rs.getString("task");
                    startDate = rs.getDate("start_date");
                    dueDate = rs.getDate("due_date");
                    finishDate = rs.getDate("finish_date");
                    priority = rs.getString("priority");
                    status = rs.getString("status");
                    adminName = rs.getString("admin_name");
                    adminEmail = rs.getString("admin_email");
                    
                    String statusClass = "";
                    if ("New".equalsIgnoreCase(status)) {
                        statusClass = "status-new";
                    } else if ("In Progress".equalsIgnoreCase(status)) {
                        statusClass = "status-progress";
                    } else if ("Completed".equalsIgnoreCase(status)) {
                        statusClass = "status-completed";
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
            <div class="task-header">
                <div>
                    <div class="task-title"><%= taskName %></div>
                    <div class="task-meta">
                        <div class="meta-item">
                            <i class="fas fa-calendar-alt"></i>
                            <span>Start: <%= startDate != null ? startDate.toString() : "N/A" %></span>
                        </div>
                        <div class="meta-item">
                            <i class="fas fa-calendar-check"></i>
                            <span>Due: <%= dueDate != null ? dueDate.toString() : "N/A" %></span>
                        </div>
                        <div class="meta-item">
                            <i class="fas fa-flag"></i>
                            <span class="<%= priorityClass %>">Priority: <%= priority %></span>
                        </div>
                        <div class="meta-item">
                            <i class="fas fa-user"></i>
                            <span>Assigned by: <%= adminName %> (<%= adminEmail %>)</span>
                        </div>
                    </div>
                </div>
                <div class="status-badge <%= statusClass %>"><%= status %></div>
            </div>
            
            <div class="task-description">
                <h3>Description</h3>
                <p><%= taskDescription != null ? taskDescription : "No description provided" %></p>
            </div>
            
            <div class="task-actions">
                <% if ("New".equals(status)) { %>
                    <button class="btn-primary" onclick="updateTaskStatus('In Progress')">
                        <i class="fas fa-play"></i> Start Task
                    </button>
                <% } else if ("In Progress".equals(status)) { %>
                    <button class="btn-success" onclick="updateTaskStatus('Completed')">
                        <i class="fas fa-check"></i> Mark as Completed
                    </button>
                <% } %>
            </div>
            <%
                } else {
                    out.println("<div class='empty-state'><i class='fas fa-exclamation-circle'></i><p>Task not found or you don't have permission to view it</p></div>");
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
        </div>
        
        <!-- Comments Section -->
        <div class="comments-section">
            <h2 class="section-title"><i class="fas fa-comments"></i> Comments</h2>
            
            <div class="comment-form">
                <form action="addComment.jsp" method="post">
                    <input type="hidden" name="taskId" value="<%= taskId %>">
                    <div class="form-group">
                        <label for="comment">Add a Comment</label>
                        <textarea id="comment" name="comment" class="form-control" placeholder="Enter your comment here..."></textarea>
                    </div>
                    <button type="submit" class="btn-submit">Post Comment</button>
                </form>
            </div>
            
            <div class="comment-list">
                <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                    
                    // Get comments for this task
                    ps = con.prepareStatement(
                        "SELECT c.comment, c.created_at, u.name " +
                        "FROM task_comments c " +
                        "JOIN users u ON c.employee_id = u.id " +
                        "WHERE c.task_id = ? " +
                        "ORDER BY c.created_at DESC"
                    );
                    ps.setInt(1, taskId);
                    rs = ps.executeQuery();
                    
                    boolean hasComments = false;
                    while (rs.next()) {
                        hasComments = true;
                        String comment = rs.getString("comment");
                        Timestamp createdAt = rs.getTimestamp("created_at");
                        String commenterName = rs.getString("name");
                %>
                <div class="comment-item">
                    <div class="comment-header">
                        <div class="comment-author"><%= commenterName %></div>
                        <div class="comment-date"><%= createdAt.toString() %></div>
                    </div>
                    <div class="comment-text"><%= comment %></div>
                </div>
                <%
                    }
                    
                    if (!hasComments) {
                %>
                <div class="empty-state">
                    <i class="fas fa-comments"></i>
                    <p>No comments yet. Be the first to comment!</p>
                </div>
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
            </div>
        </div>
        
        <!-- Attachments Section -->
        <div class="attachments-section">
            <h2 class="section-title"><i class="fas fa-paperclip"></i> Attachments</h2>
            
            <div class="attachment-form">
                <form action="uploadAttachment.jsp" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="taskId" value="<%= taskId %>">
                    <div class="form-group">
                        <label for="file">Upload a File</label>
                        <input type="file" id="file" name="file" class="form-control">
                    </div>
                    <button type="submit" class="btn-submit">Upload File</button>
                </form>
            </div>
            
            <div class="attachment-list">
                <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                    
                    // Get attachments for this task
                    ps = con.prepareStatement(
                        "SELECT a.file_name, a.file_path, a.uploaded_at, u.name " +
                        "FROM task_attachments a " +
                        "JOIN users u ON a.uploaded_by = u.id " +
                        "WHERE a.task_id = ? " +
                        "ORDER BY a.uploaded_at DESC"
                    );
                    ps.setInt(1, taskId);
                    rs = ps.executeQuery();
                    
                    boolean hasAttachments = false;
                    while (rs.next()) {
                        hasAttachments = true;
                        String fileName = rs.getString("file_name");
                        String filePath = rs.getString("file_path");
                        Timestamp uploadedAt = rs.getTimestamp("uploaded_at");
                        String uploaderName = rs.getString("name");
                %>
                <div class="attachment-item">
                    <div class="attachment-icon">
                        <i class="fas fa-file"></i>
                    </div>
                    <div class="attachment-info">
                        <div class="attachment-name"><a href="<%= filePath %>" target="_blank"><%= fileName %></a></div>
                        <div class="attachment-meta">Uploaded by <%= uploaderName %> on <%= uploadedAt.toString() %></div>
                    </div>
                </div>
                <%
                    }
                    
                    if (!hasAttachments) {
                %>
                <div class="empty-state">
                    <i class="fas fa-paperclip"></i>
                    <p>No attachments yet. Upload a file to get started!</p>
                </div>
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
            </div>
        </div>
    </div>

    <script>
        function updateTaskStatus(newStatus) {
            if (confirm('Are you sure you want to update this task status to ' + newStatus + '?')) {
                // Create a form to submit the update
                var form = document.createElement('form');
                form.method = 'POST';
                form.action = 'updateTaskStatus.jsp';
                
                var taskIdInput = document.createElement('input');
                taskIdInput.type = 'hidden';
                taskIdInput.name = 'taskId';
                taskIdInput.value = <%= taskId %>;
                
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
    </script>
</body>
</html>