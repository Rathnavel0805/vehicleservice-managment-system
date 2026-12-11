<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Vehicle Service Management</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<div class="navbar">
    <h1>&#128663; Vehicle Service Management</h1>
    <div>
        <% if (session.getAttribute("admin") != null) { %>
            <a href="view.jsp">All Services</a>
            <a href="logout.jsp">Admin Logout</a>
        <% } else if (session.getAttribute("cid") != null) { %>
            <a href="booking.html">Book Service</a>
            <a href="customer_logout.jsp">Logout</a>
        <% } %>
    </div>
</div>
<div class="container">