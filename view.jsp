<%@ include file="check.jsp" %>
<%@ include file="header.jsp" %>
<%@ include file="dbconnect.jsp" %>
<%
    String q = request.getParameter("q");
    if (q == null) q = "";
    q = q.trim();
%>
<div class="card">
    <h2>All Service Records</h2>

    <form class="searchbar" action="view.jsp" method="get">
        <input type="text" name="q" value="<%= q.replace("\"", "&quot;") %>"
               placeholder="Search by ID, owner name or vehicle number">
        <button class="btn" type="submit">Search</button>
        <% if (!q.isEmpty()) { %>
            <a class="btn clear" href="view.jsp">Show All</a>
        <% } %>
    </form>

    <table>
        <tr>
            <th>ID</th><th>Owner</th><th>Vehicle No</th><th>Type</th>
            <th>Service</th><th>Date</th><th>Cost (₹)</th><th>Status</th><th>Actions</th>
        </tr>
<%
    try {
        PreparedStatement ps;
        if (q.isEmpty()) {
            ps = con.prepareStatement("SELECT * FROM service ORDER BY id DESC");
        } else {
            ps = con.prepareStatement(
                "SELECT * FROM service WHERE CAST(id AS CHAR) = ? " +
                "OR owner_name LIKE ? OR vehicle_no LIKE ? ORDER BY id DESC");
            ps.setString(1, q);
            ps.setString(2, "%" + q + "%");
            ps.setString(3, "%" + q + "%");
        }
        ResultSet rs = ps.executeQuery();
        boolean found = false;
        while (rs.next()) {
            found = true;
            String status = rs.getString("status");
            String css = status.equals("Completed") ? "completed"
                       : status.equals("In Progress") ? "progress" : "pending";
%>
        <tr>
            <td><%= rs.getInt("id") %></td>
            <td><%= rs.getString("owner_name") %></td>
            <td><%= rs.getString("vehicle_no") %></td>
            <td><%= rs.getString("vehicle_type") %></td>
            <td><%= rs.getString("service_type") %></td>
            <td><%= rs.getDate("service_date") %></td>
            <td><%= rs.getDouble("cost") %></td>
            <td><span class="badge <%= css %>"><%= status %></span></td>
            <td>
                <a class="action edit" href="update.jsp?id=<%= rs.getInt("id") %>&status=In Progress">Start</a>
                <a class="action edit" href="update.jsp?id=<%= rs.getInt("id") %>&status=Completed">Complete</a>
                <a class="action del" href="delete.jsp?id=<%= rs.getInt("id") %>"
                   onclick="return confirm('Delete this record?');">Delete</a>
            </td>
        </tr>
<%
        }
        if (!found) {
            out.println("<tr><td colspan='9'>No records found.</td></tr>");
        }
        con.close();
    } catch (Exception e) {
        out.println("<tr><td colspan='9'><div class='err'>Error: " + e + "</div></td></tr>");
    }
%>
    </table>
</div>
<%@ include file="footer.jsp" %>