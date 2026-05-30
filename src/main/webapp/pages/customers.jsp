<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.restaurant.util.DBConnection, java.util.*" %>
<%
    String msg = "", msgType = "";
    String action = request.getParameter("action");

    if ("add".equals(action)) {
        String name  = request.getParameter("name");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO customers (name, phone, email) VALUES (?,?,?)");
            ps.setString(1, name); ps.setString(2, phone); ps.setString(3, email);
            if (ps.executeUpdate() > 0) { msg = "Customer added!"; msgType = "success"; }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    } else if ("delete".equals(action)) {
        int id = Integer.parseInt(request.getParameter("customer_id"));
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("DELETE FROM customers WHERE customer_id=?");
            ps.setInt(1, id);
            if (ps.executeUpdate() > 0) { msg = "Customer removed."; msgType = "success"; }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    }

    // Search support
    String search = request.getParameter("search");
    List<Map<String, String>> customers = new ArrayList<>();
    Connection con = null;
    try {
        con = DBConnection.getConnection();
        String sql = "SELECT * FROM customers";
        if (search != null && !search.trim().isEmpty()) {
            sql += " WHERE name LIKE ? OR phone LIKE ?";
            PreparedStatement ps = con.prepareStatement(sql + " ORDER BY created_at DESC");
            ps.setString(1, "%" + search + "%");
            ps.setString(2, "%" + search + "%");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("customer_id", rs.getString("customer_id"));
                row.put("name",        rs.getString("name"));
                row.put("phone",       rs.getString("phone"));
                row.put("email",       rs.getString("email"));
                row.put("created_at",  rs.getString("created_at"));
                customers.add(row);
            }
        } else {
            ResultSet rs = con.createStatement().executeQuery(sql + " ORDER BY created_at DESC");
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("customer_id", rs.getString("customer_id"));
                row.put("name",        rs.getString("name"));
                row.put("phone",       rs.getString("phone"));
                row.put("email",       rs.getString("email"));
                row.put("created_at",  rs.getString("created_at"));
                customers.add(row);
            }
        }
    } catch (Exception e) { e.printStackTrace(); }
    finally { DBConnection.close(con); }
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Customer Management</h2>
    <p>Track and manage your restaurant's customers</p>
  </div>
</div>

<% if (!msg.isEmpty()) { %><div class="alert alert-<%= msgType %>"><%= msg %></div><% } %>

<!-- Add Customer -->
<div class="card">
  <div class="card-title">➕ Add New Customer</div>
  <form method="post" action="customers.jsp">
    <input type="hidden" name="action" value="add">
    <div class="form-grid">
      <div class="form-group">
        <label>Full Name</label>
        <input type="text" name="name" placeholder="Customer name" required>
      </div>
      <div class="form-group">
        <label>Phone Number</label>
        <input type="tel" name="phone" placeholder="+91 XXXXX XXXXX">
      </div>
      <div class="form-group">
        <label>Email Address</label>
        <input type="email" name="email" placeholder="customer@email.com">
      </div>
    </div>
    <br>
    <button type="submit" class="btn btn-primary">Add Customer</button>
  </form>
</div>

<!-- Search & List -->
<div class="card">
  <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:16px;flex-wrap:wrap;gap:10px">
    <div class="card-title" style="margin:0;border:none;padding:0">👥 Customers (<%= customers.size() %>)</div>
    <form method="get" action="customers.jsp" style="display:flex;gap:8px">
      <input type="text" name="search" placeholder="Search by name or phone..."
             value="<%= search != null ? search : "" %>"
             style="width:220px">
      <button class="btn btn-outline btn-sm" type="submit">Search</button>
      <% if (search != null && !search.isEmpty()) { %>
        <a href="customers.jsp" class="btn btn-sm" style="background:var(--border);color:var(--text)">Clear</a>
      <% } %>
    </form>
  </div>

  <table>
    <thead>
      <tr><th>ID</th><th>Name</th><th>Phone</th><th>Email</th><th>Joined</th><th>Delete</th></tr>
    </thead>
    <tbody>
    <% if (customers.isEmpty()) { %>
      <tr><td colspan="6" style="text-align:center;padding:30px;color:var(--muted)">No customers found.</td></tr>
    <% } %>
    <% for (Map<String, String> c : customers) { %>
      <tr>
        <td>#<%= c.get("customer_id") %></td>
        <td><strong><%= c.get("name") %></strong></td>
        <td><%= c.get("phone") != null ? c.get("phone") : "-" %></td>
        <td><%= c.get("email") != null ? c.get("email") : "-" %></td>
        <td style="color:var(--muted);font-size:13px">
          <%= c.get("created_at") != null ? c.get("created_at").substring(0,10) : "-" %>
        </td>
        <td>
          <form method="post" action="customers.jsp" onsubmit="return confirm('Delete this customer?')">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="customer_id" value="<%= c.get("customer_id") %>">
            <button class="btn btn-danger btn-sm">Delete</button>
          </form>
        </td>
      </tr>
    <% } %>
    </tbody>
  </table>
</div>

</main>
</body>
</html>
