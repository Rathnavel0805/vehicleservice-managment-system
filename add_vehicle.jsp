<%@ page import="java.sql.*" contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    String h(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    Object cid = session.getAttribute("cid");
    if (cid == null) {
        response.sendRedirect("customer_login.jsp");
        return;
    }
    request.setCharacterEncoding("UTF-8");
    String error = null;
    String vno = "", model = "";
    boolean more = "1".equals(request.getParameter("more"));

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        vno = request.getParameter("vno").trim().toUpperCase();
        String vtype = request.getParameter("vtype");
        model = request.getParameter("model").trim();

        if (!vno.matches("[A-Z]{2}\\s?[0-9]{1,2}\\s?[A-Z]{1,3}\\s?[0-9]{4}")) {
            error = "Enter the vehicle number like TN 01 AB 1234.";
        }

        if (error == null) {
%>
<%@ include file="dbconnect.jsp" %>
<%
            try {
                PreparedStatement pv = con.prepareStatement(
                    "INSERT INTO vehicle(customer_id, vehicle_no, vehicle_type, model) VALUES (?,?,?,?)");
                pv.setInt(1, (Integer) cid);
                pv.setString(2, vno);
                pv.setString(3, vtype);
                pv.setString(4, model);
                pv.executeUpdate();
                con.close();
                response.sendRedirect("booking.html");
                return;
            } catch (Exception e) {
                error = "Error: " + e;
            }
        }
    }
%>
<%@ include file="header.jsp" %>
<style>
.veh-card { max-width: 520px; margin: 40px auto; background: #fff; border-radius: 14px; padding: 36px 40px;
    box-shadow: 0 14px 40px rgba(15,42,67,.15); }
.veh-card .steps { text-align: center; font-size: 13px; font-weight: 600; letter-spacing: 1px; text-transform: uppercase; color: #2563EB; }
.veh-card h2 { margin: 8px 0 6px; text-align: center; color: #0f2a43; font-size: 28px; }
.veh-card h2::after { content: ""; display: block; width: 44px; height: 4px; margin: 10px auto 0; background: #F28C28; border-radius: 2px; }
.veh-card .hint { text-align: center; color: #64748b; font-size: 14px; margin: 10px 0 14px; }
.veh-card input, .veh-card select { width: 100%; padding: 12px 14px; margin: 6px 0; border: none; border-radius: 8px;
    background: #eef2f7; font-size: 14px; color: #1f2937; }
.veh-card input:focus, .veh-card select:focus { outline: 2px solid #2563EB; background: #fff; }
.veh-card .auth-btn { display: block; width: 100%; margin: 18px 0 0; padding: 13px; border: none; border-radius: 24px;
    background: #2563EB; color: #fff; font-weight: 600; font-size: 13px; letter-spacing: 1px; text-transform: uppercase; cursor: pointer; }
.veh-card .auth-btn:hover { background: #1d4ed8; }
.veh-card .auth-err { background: #fee2e2; color: #991b1b; padding: 10px 12px; border-radius: 8px; font-size: 13px; margin: 8px 0 4px; }
.veh-card .back { text-align: center; margin-top: 16px; font-size: 14px; }
.veh-card .back a { color: #2563EB; text-decoration: none; }
</style>

<div class="veh-card">
    <div class="steps"><%= more ? "New vehicle" : "Step 2 of 2" %></div>
    <h2><%= more ? "Add another vehicle" : "Add your vehicle" %></h2>
    <p class="hint">Hello, <%= h((String) session.getAttribute("cname")) %>. Enter your vehicle details to continue.</p>
    <% if (error != null) { %><div class="auth-err"><%= error %></div><% } %>
    <form action="add_vehicle.jsp" method="post">
        <input type="hidden" name="more" value="<%= more ? "1" : "0" %>">
        <input type="text" name="vno" placeholder="Vehicle number (TN 01 AB 1234)" value="<%= h(vno) %>" required autofocus>
        <select name="vtype">
            <option>Car</option><option>Bike</option><option>Truck</option><option>Auto</option>
        </select>
        <input type="text" name="model" placeholder="Make and model (e.g. Honda City)" value="<%= h(model) %>">
        <button class="auth-btn" type="submit">Save Vehicle and Continue</button>
    </form>
    <% if (more) { %><div class="back"><a href="booking.html">Back to booking</a></div><% } %>
</div>
<%@ include file="footer.jsp" %>