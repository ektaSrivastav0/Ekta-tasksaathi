<%@ page import="java.io.*, java.util.*, java.sql.*, javax.servlet.*, javax.servlet.http.*, org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%
String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";

// Get session details
Integer userId = (Integer) session.getAttribute("user_id");
String role = (String) session.getAttribute("role");

// Check if user is logged in
if (userId == null || role == null) {
    response.sendRedirect("login.jsp");
    return;
}

// File upload handling
String uploadPath = getServletContext().getRealPath("") + "uploads";
File uploadDir = new File(uploadPath);
if (!uploadDir.exists()) uploadDir.mkdir();

// Parse multipart request
boolean isMultipart = ServletFileUpload.isMultipartContent(request);
if (!isMultipart) {
    response.sendRedirect("taskList.jsp?error=Not a multipart request");
    return;
}

// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
factory.setSizeThreshold(1024 * 1024); // 1MB memory threshold
factory.setRepository(new File(System.getProperty("java.io.tmpdir")));

// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
upload.setSizeMax(1024 * 1024 * 10); // 10MB max file size

// Parse the request
List<FileItem> items = null;
try {
    items = upload.parseRequest(request);
} catch (Exception e) {
    response.sendRedirect("taskList.jsp?error=" + e.getMessage());
    return;
}

String taskIdStr = "";
String status = "";
String comment = "";
List<String> filePaths = new ArrayList<String>();

// Process the uploaded items
for (FileItem item : items) {
    if (item.isFormField()) {
        String fieldName = item.getFieldName();
        String value = item.getString();
        
        if ("taskId".equals(fieldName)) {
            taskIdStr = value;
        } else if ("status".equals(fieldName)) {
            status = value;
        } else if ("comment".equals(fieldName)) {
            comment = value;
        }
    } else {
        String fileName = new File(item.getName()).getName();
        if (!fileName.isEmpty()) { // Only process if a file was actually selected
            String filePath = uploadPath + File.separator + fileName;
            File storeFile = new File(filePath);
            try {
                item.write(storeFile);
                filePaths.add("uploads/" + fileName);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}

int taskId = 0;
try {
    taskId = Integer.parseInt(taskIdStr);
} catch (NumberFormatException e) {
    response.sendRedirect("taskList.jsp?error=Invalid task ID");
    return;
}

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Update task status
    ps = con.prepareStatement("UPDATE tasks SET status = ? WHERE id = ?");
    ps.setString(1, status);
    ps.setInt(2, taskId);
    ps.executeUpdate();
    ps.close();
    
    // If status is completed, set finish date
    if ("Completed".equals(status)) {
        ps = con.prepareStatement("UPDATE tasks SET finish_date = CURDATE() WHERE id = ?");
        ps.setInt(1, taskId);
        ps.executeUpdate();
        ps.close();
    }
    
    // Add comment if provided
    if (!comment.isEmpty()) {
        ps = con.prepareStatement("INSERT INTO task_comments (task_id, employee_id, comment) VALUES (?, ?, ?)");
        ps.setInt(1, taskId);
        ps.setInt(2, userId);
        ps.setString(3, comment);
        ps.executeUpdate();
        ps.close();
    }
    
    // Save file attachments
    for (String filePath : filePaths) {
        ps = con.prepareStatement("INSERT INTO task_attachments (task_id, file_name, file_path, uploaded_by) VALUES (?, ?, ?, ?)");
        ps.setInt(1, taskId);
        ps.setString(2, new File(filePath).getName());
        ps.setString(3, filePath);
        ps.setInt(4, userId);
        ps.executeUpdate();
        ps.close();
    }
    
    response.sendRedirect("viewTasks.jsp?taskId=" + taskId + "&success=Task updated successfully");
} catch (Exception e) {
    e.printStackTrace();
    response.sendRedirect("viewTasks.jsp?taskId=" + taskId + "&error=" + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>