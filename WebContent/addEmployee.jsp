<%@ page import="java.sql.*" %>
<%
String role = (String) session.getAttribute("role");
Integer adminId = (Integer) session.getAttribute("user_id");

if (role == null || !"admin".equalsIgnoreCase(role) || adminId == null) {
    response.sendRedirect("login.jsp");
    return;
}

String name = request.getParameter("name");
String email = request.getParameter("email");
String password = request.getParameter("password");

if (name == null || email == null || password == null) {
    response.sendRedirect("manageEmployees.jsp?error=All fields are required");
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
    
    // Get company ID for this admin
    int companyId = -1;
    ps = con.prepareStatement("SELECT company_id FROM company_admins WHERE admin_id = ?");
    ps.setInt(1, adminId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        companyId = rs.getInt("company_id");
    }
    
    rs.close();
    ps.close();
    
    // Check if employee already exists
    ps = con.prepareStatement("SELECT id FROM users WHERE email = ?");
    ps.setString(1, email);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        response.sendRedirect("manageEmployees.jsp?error=Employee with this email already exists");
        return;
    }
    
    rs.close();
    ps.close();
    
    // Check if company has reached employee limit (30)
    ps = con.prepareStatement("SELECT COUNT(*) FROM users WHERE company_id = ? AND role = 'employee'");
    ps.setInt(1, companyId);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        int employeeCount = rs.getInt(1);
        if (employeeCount >= 30) {
            response.sendRedirect("manageEmployees.jsp?error=Your company has reached the maximum limit of 30 employees");
            return;
        }
    }
    
    rs.close();
    ps.close();
    
    // Add employee
    ps = con.prepareStatement(
        "INSERT INTO users (name, email, password, role, company_id) VALUES (?, ?, ?, 'employee', ?)"
    );
    ps.setString(1, name);
    ps.setString(2, email);
    ps.setString(3, password);
    ps.setInt(4, companyId);
    ps.executeUpdate();
    
    response.sendRedirect("manageEmployees.jsp?success=Employee added successfully");
} catch (Exception e) {
    response.sendRedirect("manageEmployees.jsp?error=" + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (ps != null) ps.close(); } catch (Exception e) {}
    try { if (con != null) con.close(); } catch (Exception e) {}
}
%>