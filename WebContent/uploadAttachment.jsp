<%@ page import="java.io.*, java.util.*, java.sql.*, org.apache.commons.fileupload.*, org.apache.commons.fileupload.disk.*, org.apache.commons.fileupload.servlet.*" %>
<%
// Check if we have a file upload request
boolean isMultipart = ServletFileUpload.isMultipartContent(request);

if (!isMultipart) {
    response.sendRedirect("viewTask.jsp?taskId=" + request.getParameter("taskId") + "&error=Invalid request");
    return;
}

// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
// Set factory constraints
factory.setSizeThreshold(1024 * 1024); // 1MB
factory.setRepository(new File(System.getProperty("java.io.tmpdir")));

// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
// Set overall request size constraint
upload.setSizeMax(1024 * 1024 * 10); // 10MB

String taskId = null;
List<String> uploadedFiles = new ArrayList<>();

try {
    // Parse the request
    List<FileItem> items = upload.parseRequest(request);
    
    // Process the uploaded items
    Iterator<FileItem> iter = items.iterator();
    while (iter.hasNext()) {
        FileItem item = iter.next();
        
        if (item.isFormField()) {
            // Process regular form field
            String name = item.getFieldName();
            String value = item.getString();
            if (name.equals("taskId")) {
                taskId = value;
            }
        } else {
            // Process file upload
            String fileName = item.getName();
            String contentType = item.getContentType();
            long sizeInBytes = item.getSize();
            
            // Skip empty files
            if (fileName.isEmpty() || sizeInBytes == 0) {
                continue;
            }
            
            // Check file type (PDF or image)
            if (!contentType.equals("application/pdf") && 
                !contentType.startsWith("image/")) {
                continue; // Skip unsupported file types
            }
            
            // Create a unique file name to avoid overwriting
            String uniqueFileName = System.currentTimeMillis() + "_" + fileName;
            String uploadPath = getServletContext().getRealPath("") + "uploads";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdir();
            }
            String filePath = uploadPath + File.separator + uniqueFileName;
            
            File storeFile = new File(filePath);
            item.write(storeFile);
            
            // Add to list of uploaded files
            uploadedFiles.add(uniqueFileName);
            
            // Save file info to database
            Integer employeeId = (Integer) session.getAttribute("employee_id");
            String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
            String DB_USER = "root";
            String DB_PASS = "Ekta2323";
            Connection con = null;
            PreparedStatement ps = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
                
                ps = con.prepareStatement("INSERT INTO task_attachments (task_id, file_name, file_path, uploaded_by) VALUES (?, ?, ?, ?)");
                ps.setInt(1, Integer.parseInt(taskId));
                ps.setString(2, fileName);
                ps.setString(3, "uploads/" + uniqueFileName); // Relative path for download
                ps.setInt(4, employeeId);
                ps.executeUpdate();
                
            } catch (Exception e) {
                // Log error but continue with other files
                System.err.println("Database error: " + e.getMessage());
            } finally {
                try { if (ps != null) ps.close(); } catch (Exception e) {}
                try { if (con != null) con.close(); } catch (Exception e) {}
            }
        }
    }
    
    if (taskId != null && !uploadedFiles.isEmpty()) {
        response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&success=" + uploadedFiles.size() + " files uploaded successfully");
    } else if (taskId != null) {
        response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&error=No valid files were uploaded");
    } else {
        response.sendRedirect("employeeDashboard.jsp?error=Invalid task ID");
    }
} catch (Exception e) {
    response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&error=" + e.getMessage());
}
%>