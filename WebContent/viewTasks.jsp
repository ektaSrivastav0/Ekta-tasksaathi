<!-- Add this code after the navbar section and before the container section -->
<%
String success = request.getParameter("success");
String error = request.getParameter("error");
%>

<% if (success != null && !success.isEmpty()) { %>
<div class="alert alert-success">
    <%= success %>
</div>
<% } %>

<% if (error != null && !error.isEmpty()) { %>
<div class="alert alert-danger">
    <%= error %>
</div>
<% } %>

<!-- Add these styles to the <head> section -->
<style>
.alert {
    padding: 15px;
    margin-bottom: 20px;
    border: 1px solid transparent;
    border-radius: 4px;
}
.alert-success {
    color: #155724;
    background-color: #d4edda;
    border-color: #c3e6cb;
}
.alert-danger {
    color: #721c24;
    background-color: #f8d7da;
    border-color: #f5c6cb;
}
</style>