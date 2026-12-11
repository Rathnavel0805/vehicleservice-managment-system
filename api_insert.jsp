<%@ page contentType="application/json;charset=UTF-8" import="java.sql.*,java.util.*" %>
<%@ include file="dbconnect.jsp" %>
<%!
    String j(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    Object cid = session.getAttribute("cid");
    if (cid == null) {
        out.print("{\"ok\":false,\"error\":\"Please log in first.\"}");
        con.close();
        return;
    }
    Map<String, Double> prices = new HashMap<String, Double>();
    prices.put("General Service", 1500.0);
    prices.put("Oil Change", 500.0);
    prices.put("Brake Repair", 1200.0);
    prices.put("Tyre Replacement", 3000.0);
    prices.put("Washing", 300.0);

    try {
        String stype = request.getParameter("stype");
        Double cost = prices.get(stype);
        if (cost == null) throw new Exception("Unknown service type");

        PreparedStatement pv = con.prepareStatement("SELECT * FROM vehicle WHERE id=? AND customer_id=?");
        pv.setInt(1, Integer.parseInt(request.getParameter("vid")));
        pv.setInt(2, (Integer) cid);
        ResultSet vr = pv.executeQuery();
        if (!vr.next()) throw new Exception("Vehicle not found");

        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO service(owner_name, vehicle_no, vehicle_type, service_type, service_date, cost, customer_id) VALUES (?,?,?,?,?,?,?)",
            Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, (String) session.getAttribute("cname"));
        ps.setString(2, vr.getString("vehicle_no"));
        ps.setString(3, vr.getString("vehicle_type"));
        ps.setString(4, stype);
        ps.setDate(5, java.sql.Date.valueOf(request.getParameter("sdate")));
        ps.setDouble(6, cost);
        ps.setInt(7, (Integer) cid);
        ps.executeUpdate();

        ResultSet keys = ps.getGeneratedKeys();
        int id = keys.next() ? keys.getInt(1) : 0;
        out.print("{\"ok\":true,\"id\":" + id + ",\"cost\":" + cost + "}");
    } catch (Exception e) {
        out.print("{\"ok\":false,\"error\":\"" + j(e.getMessage()) + "\"}");
    } finally {
        con.close();
    }
%>