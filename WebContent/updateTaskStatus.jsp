<%@ page import="java.sql.*" %>
<%
String taskId = request.getParameter("taskId");
String status = request.getParameter("status");
Integer employeeId = (Integer) session.getAttribute("employee_id");

if (taskId == null || status == null || employeeId == null) {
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
    
    // Update task status
    ps = con.prepareStatement("UPDATE tasks SET status = ? WHERE id = ? AND employee_id = ?");
    ps.setString(1, status);
    ps.setInt(2, Integer.parseInt(taskId));
    ps.setInt(3, employeeId);
    int rowsUpdated = ps.executeUpdate();
    
    if (rowsUpdated > 0) {
        // If task is completed, set finish date
        if ("Completed".equals(status)) {
            ps = con.prepareStatement("UPDATE tasks SET finish_date = CURDATE() WHERE id = ?");
            ps.setInt(1, Integer.parseInt(taskId));
            ps.executeUpdate();
        }
        
        // Redirect back to dashboard
        response.sendRedirect("employeeDashboard.jsp");
    } else {
        out.println("<script>alert('Failed to update task status'); window.location='employeeDashboard.jsp';</script>");
    }
} catch (Exception e) {
    out.println("<script>alert('Error: " + e.getMessage() + "'); window.location='employeeDashboard.jsp';</script>");
} finally {
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>