<%@ page import="java.sql.*" %>
<%
String email = request.getParameter("email");
String password = request.getParameter("password");
String DB_URL = "jdbc:mysql://localhost:3306/tasksaathi";
String DB_USER = "root";
String DB_PASS = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    
    // Get all required details for session
    ps = con.prepareStatement("SELECT id, name, role, company_id, company_name FROM users WHERE email=? AND password=?");
    ps.setString(1, email);
    ps.setString(2, password);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        int userId = rs.getInt("id");
        String name = rs.getString("name");
        String role = rs.getString("role");
        Integer companyId = rs.getInt("company_id");
        if (rs.wasNull()) {
            companyId = null;
        }
        String companyName = rs.getString("company_name");
        
        // Store in session
        session.setAttribute("user_id", userId);
        session.setAttribute("name", name);
        session.setAttribute("role", role);
        session.setAttribute("company_id", companyId);
        session.setAttribute("company_name", companyName);
        
        // If employee, also store as employee_id
        if ("employee".equalsIgnoreCase(role)) {
            session.setAttribute("employee_id", userId);
        }
        
        // Redirect based on role
        if ("admin".equalsIgnoreCase(role)) {
            response.sendRedirect("adminDashboard.jsp");
        } else {
            response.sendRedirect("employeeDashboard.jsp");
        }
    } else {
        out.println("<script>alert('Invalid credentials'); window.location='login.jsp';</script>");
    }
} catch(Exception e){
    out.println("<pre>Login error: " + e.getMessage() + "</pre>");
} finally {
    try{ if(rs!=null) rs.close(); }catch(Exception e){}
    try{ if(ps!=null) ps.close(); }catch(Exception e){}
    try{ if(con!=null) con.close(); }catch(Exception e){}
}
%>