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
    StringBuilder sb = new StringBuilder("[");
    try {
        if (cid != null) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM service WHERE customer_id=? ORDER BY id DESC LIMIT 8");
            ps.setInt(1, (Integer) cid);
            ResultSet rs = ps.executeQuery();
            boolean first = true;
            while (rs.next()) {
                if (!first) sb.append(",");
                first = false;
                sb.append("{\"id\":").append(rs.getInt("id"))
                  .append(",\"vno\":\"").append(j(rs.getString("vehicle_no")))
                  .append("\",\"service\":\"").append(j(rs.getString("service_type")))
                  .append("\",\"date\":\"").append(rs.getDate("service_date"))
                  .append("\",\"cost\":").append(rs.getDouble("cost"))
                  .append(",\"status\":\"").append(j(rs.getString("status")))
                  .append("\"}");
            }
        }
    } catch (Exception e) {
        // return whatever we have
    } finally {
        con.close();
    }
    sb.append("]");
    out.print(sb.toString());
%>