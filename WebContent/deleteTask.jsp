<%@ page import="java.sql.*" %>
<%
String taskId = request.getParameter("taskId");
Integer employeeId = (Integer) session.getAttribute("employee_id");

if (taskId == null || employeeId == null) {
    response.sendRedirect("viewTasks.jsp");
    return;
}

String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // First, get task details to store in deleted_tasks table
    ps = con.prepareStatement(
        "SELECT task_name, priority, start_date, finish_date, due_date, status, assigned_by " +
        "FROM tasks WHERE id = ? AND employee_id = ?"
    );
    ps.setInt(1, Integer.parseInt(taskId));
    ps.setInt(2, employeeId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        String taskName = rs.getString("task_name");
        String priority = rs.getString("priority");
        Date startDate = rs.getDate("start_date");
        Date finishDate = rs.getDate("finish_date");
        Date dueDate = rs.getDate("due_date");
        String status = rs.getString("status");
        String assignedBy = rs.getString("assigned_by");
        
        rs.close();
        ps.close();
        
        // Insert into deleted_tasks table
        ps = con.prepareStatement(
            "INSERT INTO deleted_tasks (task_id, employee_id, task_name, priority, start_date, finish_date, due_date, status, assigned_by, deleted_at) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())"
        );
        ps.setInt(1, Integer.parseInt(taskId));
        ps.setInt(2, employeeId);
        ps.setString(3, taskName);
        ps.setString(4, priority);
        ps.setDate(5, startDate);
        ps.setDate(6, finishDate);
        ps.setDate(7, dueDate);
        ps.setString(8, status);
        ps.setString(9, assignedBy);
        ps.executeUpdate();
        ps.close();
        
        // Delete from tasks table
        ps = con.prepareStatement("DELETE FROM tasks WHERE id = ?");
        ps.setInt(1, Integer.parseInt(taskId));
        ps.executeUpdate();
        
        response.sendRedirect("viewTasks.jsp?success=Task deleted successfully");
    } else {
        response.sendRedirect("viewTasks.jsp?error=Task not found");
    }
} catch (Exception e) {
    response.sendRedirect("viewTasks.jsp?error=" + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>