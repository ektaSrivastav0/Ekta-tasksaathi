<%@ page import="java.sql.*" %>
<%
String taskId = request.getParameter("taskId");
String comment = request.getParameter("comment");
Integer employeeId = (Integer) session.getAttribute("employee_id");

if (taskId == null || comment == null || employeeId == null) {
    response.sendRedirect("employeeDashboard.jsp");
    return;
}

String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Add comment
    ps = con.prepareStatement("INSERT INTO task_comments (task_id, employee_id, comment) VALUES (?, ?, ?)");
    ps.setInt(1, Integer.parseInt(taskId));
    ps.setInt(2, employeeId);
    ps.setString(3, comment);
    ps.executeUpdate();
    
    // Redirect back to task details
    response.sendRedirect("taskDetails.jsp?taskId=" + taskId);
} catch (Exception e) {
    out.println("<script>alert('Error: " + e.getMessage() + "'); window.location='taskDetails.jsp?taskId=" + taskId + "';</script>");
} finally {
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>