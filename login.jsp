<%@ page import="java.sql.*" %>
<%
    if (session.getAttribute("admin") != null) {
        response.sendRedirect("view.jsp");
        return;
    }
    String error = null;
    if ("POST".equalsIgnoreCase(request.getMethod())) {
%>
<%@ include file="dbconnect.jsp" %>
<%
        try {
            PreparedStatement ps = con.prepareStatement(
                "SELECT id FROM admin WHERE username=? AND password=SHA2(?,256)");
            ps.setString(1, request.getParameter("username"));
            ps.setString(2, request.getParameter("password"));
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                session.setAttribute("admin", request.getParameter("username"));
                session.setMaxInactiveInterval(30 * 60);
                con.close();
                response.sendRedirect("view.jsp");
                return;
            }
            error = "Wrong username or password.";
            con.close();
        } catch (Exception e) {
            error = "Error: " + e;
        }
    }
%>
<%@ include file="header.jsp" %>
<div class="card" style="max-width:420px; margin:50px auto;">
    <h2> Admin Login</h2>
    <% if (error != null) { %>
        <div class="err"><%= error %></div>
    <% } %>
    <form action="login.jsp" method="post">
        <label>Username</label>
        <input type="text" name="username" required autofocus>
        <label>Password</label>
        <input type="password" name="password" required>
        <button class="btn" type="submit" style="width:100%">Login</button>
    </form>
</div>
<%@ include file="footer.jsp" %>