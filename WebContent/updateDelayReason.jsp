<%@ page import="java.sql.*" %>
<%
String taskId = request.getParameter("taskId");
String delayReason = request.getParameter("delayReason");
Integer employeeId = (Integer) session.getAttribute("employee_id");

if (taskId == null || delayReason == null || delayReason.isEmpty() || employeeId == null) {
    response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&error=Please provide a delay reason");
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
    
    // Update task status to Delayed and set delay reason
    ps = con.prepareStatement("UPDATE tasks SET status = 'Delayed', delay_reason = ? WHERE id = ? AND employee_id = ?");
    ps.setString(1, delayReason);
    ps.setInt(2, Integer.parseInt(taskId));
    ps.setInt(3, employeeId);
    int rowsUpdated = ps.executeUpdate();
    
    if (rowsUpdated > 0) {
        response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&success=Delay reason submitted successfully");
    } else {
        response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&error=Failed to update delay reason");
    }
} catch (Exception e) {
    response.sendRedirect("viewTask.jsp?taskId=" + taskId + "&error=" + e.getMessage());
} finally {
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>