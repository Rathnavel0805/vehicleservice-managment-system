<%@ include file="header.jsp" %>
<%@ include file="dbconnect.jsp" %>
<div class="card">
<%
    try {
        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO service(owner_name, vehicle_no, vehicle_type, service_type, service_date, cost) VALUES (?,?,?,?,?,?)");
        ps.setString(1, request.getParameter("owner"));
        ps.setString(2, request.getParameter("vno"));
        ps.setString(3, request.getParameter("vtype"));
        ps.setString(4, request.getParameter("stype"));
        ps.setDate(5, java.sql.Date.valueOf(request.getParameter("sdate")));
        ps.setDouble(6, Double.parseDouble(request.getParameter("cost")));
        ps.executeUpdate();
        out.println("<div class='msg'>Service booked successfully!</div>");
        con.close();
    } catch (Exception e) {
        out.println("<div class='err'>Error: " + e + "</div>");
    }
%>
    <a class="btn" href="index.jsp">Book Another</a>
    <a class="btn" href="view.jsp">View All</a>
</div>
<%@ include file="footer.jsp" %>