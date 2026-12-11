<%
    session.removeAttribute("cid");
    session.removeAttribute("cname");
    response.sendRedirect("customer_login.jsp");
%>