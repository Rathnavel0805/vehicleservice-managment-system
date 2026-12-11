<%@ page contentType="application/json;charset=UTF-8" import="java.sql.*" %>
<%@ include file="dbconnect.jsp" %>
<%!
    String j(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
    }
%>
<%
    response.setHeader("Cache-Control", "no-store");
    Object cid = session.getAttribute("cid");
    if (cid == null) {
        out.print("{\"loggedIn\":false}");
        con.close();
        return;
    }
    StringBuilder sb = new StringBuilder("{\"loggedIn\":true,\"name\":\""
        + j((String) session.getAttribute("cname")) + "\",\"vehicles\":[");
    try {
        PreparedStatement ps = con.prepareStatement("SELECT * FROM vehicle WHERE customer_id=? ORDER BY id");
        ps.setInt(1, (Integer) cid);
        ResultSet rs = ps.executeQuery();
        boolean first = true;
        while (rs.next()) {
            if (!first) sb.append(",");
            first = false;
            sb.append("{\"id\":").append(rs.getInt("id"))
              .append(",\"vno\":\"").append(j(rs.getString("vehicle_no")))
              .append("\",\"type\":\"").append(j(rs.getString("vehicle_type")))
              .append("\",\"model\":\"").append(j(rs.getString("model")))
              .append("\"}");
        }
    } catch (Exception e) {
        // return what we have
    } finally {
        con.close();
    }
    sb.append("]}");
    out.print(sb.toString());
%>