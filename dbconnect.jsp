<%@ page import="java.sql.*" %>
<%
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/vehicleservice?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
        "root", "root");
%>