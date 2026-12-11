<%@ include file="check.jsp" %>
<%@ include file="dbconnect.jsp" %>
<%
    try {
        PreparedStatement ps = con.prepareStatement("DELETE FROM service WHERE id=?");
        ps.setInt(1, Integer.parseInt(request.getParameter("id")));
        ps.executeUpdate();
        con.close();
    } catch (Exception e) {
        out.println("Error: " + e);
        return;
    }
    response.sendRedirect("view.jsp");
%>