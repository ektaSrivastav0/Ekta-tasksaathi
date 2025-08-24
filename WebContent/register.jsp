<%@ page import="java.sql.*" %>
<%
String name = request.getParameter("name");
String company = request.getParameter("company_name");
String email = request.getParameter("email");
String password = request.getParameter("password");
String role = request.getParameter("role");
String dbURL = "jdbc:mysql://localhost:3306/tasksaathi";
String dbUser = "root";
String dbPass = "Ekta2323";
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(dbURL, dbUser, dbPass);
    
    // Check if user already exists
    ps = con.prepareStatement("SELECT id FROM users WHERE email = ?");
    ps.setString(1, email);
    rs = ps.executeQuery();
    
    if (rs.next()) {
        response.sendRedirect("index.jsp?error=User with this email already exists");
        return;
    }
    
    rs.close();
    ps.close();
    
    // Start transaction
    con.setAutoCommit(false);
    
    // Insert user into DB
    String sql = "INSERT INTO users (name, company_name, email, password, role) VALUES (?, ?, ?, ?, ?)";
    ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
    ps.setString(1, name);
    ps.setString(2, company);
    ps.setString(3, email);
    ps.setString(4, password);
    ps.setString(5, role);
    int rows = ps.executeUpdate();
    
    if (rows > 0) {
        // Get the generated user ID
        rs = ps.getGeneratedKeys();
        int userId = -1;
        if (rs.next()) {
            userId = rs.getInt(1);
        }
        
        rs.close();
        ps.close();
        
        // If role is admin, create a company and link the admin to it
        if ("admin".equalsIgnoreCase(role)) {
            // Create company
            ps = con.prepareStatement("INSERT INTO companies (name) VALUES (?)", Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, company);
            ps.executeUpdate();
            
            // Get company ID
            rs = ps.getGeneratedKeys();
            int companyId = -1;
            if (rs.next()) {
                companyId = rs.getInt(1);
            }
            
            rs.close();
            ps.close();
            
            // Update user with company_id
            ps = con.prepareStatement("UPDATE users SET company_id = ? WHERE id = ?");
            ps.setInt(1, companyId);
            ps.setInt(2, userId);
            ps.executeUpdate();
            
            ps.close();
            
            // Link admin to company
            ps = con.prepareStatement("INSERT INTO company_admins (admin_id, company_id) VALUES (?, ?)");
            ps.setInt(1, userId);
            ps.setInt(2, companyId);
            ps.executeUpdate();
            
            ps.close();
        } else {
            // For employees, assign to the default company (ID 1)
            ps = con.prepareStatement("UPDATE users SET company_id = 1 WHERE id = ?");
            ps.setInt(1, userId);
            ps.executeUpdate();
            ps.close();
        }
        
        // Commit transaction
        con.commit();
        
        // Save user session
        session.setAttribute("user_id", userId);
        session.setAttribute("email", email);
        session.setAttribute("role", role);
        session.setAttribute("company_name", company);
        session.setAttribute("name", name);
        
        // For admin, also set company_id in session
        if ("admin".equalsIgnoreCase(role)) {
            ps = con.prepareStatement("SELECT company_id FROM users WHERE id = ?");
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                session.setAttribute("company_id", rs.getInt("company_id"));
            }
            rs.close();
            ps.close();
        }
        
        // Redirect
        if ("admin".equalsIgnoreCase(role)) {
            response.sendRedirect("adminDashboard.jsp");
        } else {
            response.sendRedirect("employeeDashboard.jsp");
        }
    } else {
        out.println("<h3 style='color:red;'>Signup failed!</h3>");
    }
} catch (Exception e) {
    try {
        if (con != null) con.rollback();
    } catch (Exception ex) {}
    out.println("<h3 style='color:red;'>Error: " + e.getMessage() + "</h3>");
} finally {
    try {
        if (con != null) {
            con.setAutoCommit(true);
            con.close();
        }
    } catch (Exception e) {}
    try { if (rs != null) rs.close(); } catch(Exception e) {}
    try { if (ps != null) ps.close(); } catch(Exception e) {}
}
%>