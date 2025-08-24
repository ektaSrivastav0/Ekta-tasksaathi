<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
if (role == null || !"admin".equalsIgnoreCase(role)) {
    response.sendRedirect("login.jsp");
    return;
}

String employee_email = request.getParameter("employee_email");
String task = request.getParameter("task");
String due_date = request.getParameter("due_date");
String priority = request.getParameter("priority");
String instructions = request.getParameter("instructions");
String assigned_by = (String) session.getAttribute("email");

String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323"; // << change

Connection con = null;
PreparedStatement ps = null;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

    ps = con.prepareStatement("INSERT INTO tasks(employee_email, task, due_date, priority, instructions, assigned_by) VALUES(?,?,?,?,?,?)");
    ps.setString(1, employee_email);
    ps.setString(2, task);
    ps.setString(3, due_date);
    ps.setString(4, priority);
    ps.setString(5, instructions);
    ps.setString(6, assigned_by);
    ps.executeUpdate();

    out.println("<script>alert('Task assigned successfully'); window.location='adminDashboard.jsp';</script>");
} catch (Exception e) {
    out.println("<pre>Assign error: " + e.getMessage() + "</pre>");
} finally {
    try{ if(ps!=null) ps.close(); }catch(Exception e){}
    try{ if(con!=null) con.close(); }catch(Exception e){}
}
%>
