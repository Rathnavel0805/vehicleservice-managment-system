<%@ page import="java.sql.*" %>
<%
    String dbUrl = System.getenv("DB_URL");
    if (dbUrl == null || dbUrl.isEmpty()) {
        dbUrl = "jdbc:mysql://localhost:3306/vehicleservice?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    }
    String dbUser = System.getenv("DB_USER");
    if (dbUser == null || dbUser.isEmpty()) {
        dbUser = "root";
    }
    String dbPass = System.getenv("DB_PASS");
    if (dbPass == null || dbPass.isEmpty()) {
        dbPass = "root";
    }

    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(dbUrl, dbUser, dbPass);
%>