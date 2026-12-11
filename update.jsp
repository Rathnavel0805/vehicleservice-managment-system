<%@ include file="check.jsp" %>
<%@ include file="dbconnect.jsp" %>
<%
    try {
        PreparedStatement ps = con.prepareStatement("UPDATE service SET status=? WHERE id=?");
        ps.setString(1, request.getParameter("status"));
        ps.setInt(2, Integer.parseInt(request.getParameter("id")));
        ps.executeUpdate();
        con.close();
    } catch (Exception e) {
        out.println("Error: " + e);
        return;
    }
    response.sendRedirect("view.jsp");
%>