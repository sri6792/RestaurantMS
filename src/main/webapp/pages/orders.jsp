<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.restaurant.util.DBConnection, java.util.*" %>
<%
    String msg = "", msgType = "";
    String action = request.getParameter("action");

    if ("create".equals(action)) {
        int tableId    = Integer.parseInt(request.getParameter("table_id"));
        int customerId = Integer.parseInt(request.getParameter("customer_id"));
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO orders (table_id, customer_id, status) VALUES (?,?,'pending')",
                Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, tableId); ps.setInt(2, customerId);
            ps.executeUpdate();
            // Mark table occupied
            PreparedStatement ps2 = con.prepareStatement(
                "UPDATE tables_info SET status='occupied' WHERE table_id=?");
            ps2.setInt(1, tableId);
            ps2.executeUpdate();
            ResultSet keys = ps.getGeneratedKeys();
            int newOrderId = -1;
            if (keys.next()) newOrderId = keys.getInt(1);
            msg = "Order #" + newOrderId + " created! Now add items below.";
            msgType = "success";
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }

    } else if ("additem".equals(action)) {
        int orderId  = Integer.parseInt(request.getParameter("order_id"));
        int itemId   = Integer.parseInt(request.getParameter("item_id"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            // Get price
            PreparedStatement ps0 = con.prepareStatement("SELECT price FROM menu_items WHERE item_id=?");
            ps0.setInt(1, itemId);
            ResultSet rs0 = ps0.executeQuery();
            if (rs0.next()) {
                double price = rs0.getDouble("price");
                PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO order_items (order_id, item_id, quantity, price) VALUES (?,?,?,?)");
                ps.setInt(1, orderId); ps.setInt(2, itemId);
                ps.setInt(3, quantity); ps.setDouble(4, price);
                ps.executeUpdate();
                // Update total
                PreparedStatement ps2 = con.prepareStatement(
                    "UPDATE orders SET total_amount=(SELECT SUM(quantity*price) FROM order_items WHERE order_id=?) WHERE order_id=?");
                ps2.setInt(1, orderId); ps2.setInt(2, orderId);
                ps2.executeUpdate();
                msg = "Item added to order #" + orderId; msgType = "success";
            }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }

    } else if ("updatestatus".equals(action)) {
        int orderId   = Integer.parseInt(request.getParameter("order_id"));
        String status = request.getParameter("status");
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("UPDATE orders SET status=? WHERE order_id=?");
            ps.setString(1, status); ps.setInt(2, orderId);
            ps.executeUpdate();
            // If served, free the table
            if ("served".equals(status)) {
                PreparedStatement ps2 = con.prepareStatement(
                    "UPDATE tables_info SET status='available' WHERE table_id=(SELECT table_id FROM orders WHERE order_id=?)");
                ps2.setInt(1, orderId);
                ps2.executeUpdate();
            }
            msg = "Order status updated."; msgType = "success";
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    }

    // Load data for forms
    List<Map<String, String>> availTables = new ArrayList<>();
    List<Map<String, String>> customers   = new ArrayList<>();
    List<Map<String, String>> menuItems   = new ArrayList<>();
    List<Map<String, String>> orders      = new ArrayList<>();

    Connection con = null;
    try {
        con = DBConnection.getConnection();

        ResultSet rs = con.createStatement().executeQuery(
            "SELECT * FROM tables_info WHERE status='available' ORDER BY table_number");
        while (rs.next()) {
            Map<String, String> r = new LinkedHashMap<>();
            r.put("table_id", rs.getString("table_id"));
            r.put("table_number", rs.getString("table_number"));
            r.put("capacity", rs.getString("capacity"));
            availTables.add(r);
        }

        rs = con.createStatement().executeQuery("SELECT * FROM customers ORDER BY name");
        while (rs.next()) {
            Map<String, String> r = new LinkedHashMap<>();
            r.put("customer_id", rs.getString("customer_id"));
            r.put("name", rs.getString("name"));
            customers.add(r);
        }

        rs = con.createStatement().executeQuery(
            "SELECT m.*, c.category_name FROM menu_items m JOIN categories c ON m.category_id=c.category_id WHERE m.is_available=1 ORDER BY c.category_name,m.item_name");
        while (rs.next()) {
            Map<String, String> r = new LinkedHashMap<>();
            r.put("item_id",   rs.getString("item_id"));
            r.put("item_name", rs.getString("item_name"));
            r.put("price",     rs.getString("price"));
            r.put("category",  rs.getString("category_name"));
            menuItems.add(r);
        }

        rs = con.createStatement().executeQuery(
            "SELECT o.*, c.name as customer_name, t.table_number FROM orders o " +
            "JOIN customers c ON o.customer_id=c.customer_id " +
            "JOIN tables_info t ON o.table_id=t.table_id ORDER BY o.order_date DESC LIMIT 30");
        while (rs.next()) {
            Map<String, String> r = new LinkedHashMap<>();
            r.put("order_id",      rs.getString("order_id"));
            r.put("customer_name", rs.getString("customer_name"));
            r.put("table_number",  rs.getString("table_number"));
            r.put("status",        rs.getString("status"));
            r.put("total_amount",  rs.getString("total_amount"));
            r.put("order_date",    rs.getString("order_date"));
            orders.add(r);
        }
    } catch (Exception e) { e.printStackTrace(); }
    finally { DBConnection.close(con); }
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Order Management</h2>
    <p>Create orders, add items, and update status</p>
  </div>
</div>

<% if (!msg.isEmpty()) { %><div class="alert alert-<%= msgType %>"><%= msg %></div><% } %>

<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;flex-wrap:wrap">

<!-- New Order -->
<div class="card">
  <div class="card-title">🧾 Create New Order</div>
  <form method="post" action="orders.jsp">
    <input type="hidden" name="action" value="create">
    <div class="form-group" style="margin-bottom:12px">
      <label>Select Table (Available Only)</label>
      <select name="table_id" required>
        <option value="">-- Select Table --</option>
        <% for (Map<String, String> t : availTables) { %>
          <option value="<%= t.get("table_id") %>">
            Table <%= t.get("table_number") %> (Capacity: <%= t.get("capacity") %>)
          </option>
        <% } %>
      </select>
    </div>
    <div class="form-group" style="margin-bottom:16px">
      <label>Select Customer</label>
      <select name="customer_id" required>
        <option value="">-- Select Customer --</option>
        <% for (Map<String, String> c : customers) { %>
          <option value="<%= c.get("customer_id") %>"><%= c.get("name") %></option>
        <% } %>
      </select>
    </div>
    <button type="submit" class="btn btn-primary">Create Order</button>
    <a href="customers.jsp" class="btn btn-outline" style="margin-left:8px">+ New Customer</a>
  </form>
</div>

<!-- Add Item to Order -->
<div class="card">
  <div class="card-title">🍕 Add Item to Existing Order</div>
  <form method="post" action="orders.jsp">
    <input type="hidden" name="action" value="additem">
    <div class="form-group" style="margin-bottom:12px">
      <label>Order #</label>
      <select name="order_id" required>
        <option value="">-- Select Order --</option>
        <% for (Map<String, String> o : orders) {
               if (!"billed".equals(o.get("status"))) { %>
          <option value="<%= o.get("order_id") %>">
            Order #<%= o.get("order_id") %> — <%= o.get("customer_name") %> (Table <%= o.get("table_number") %>)
          </option>
        <% }} %>
      </select>
    </div>
    <div class="form-group" style="margin-bottom:12px">
      <label>Menu Item</label>
      <select name="item_id" required>
        <option value="">-- Select Item --</option>
        <% String lastCat = "";
           for (Map<String, String> m : menuItems) {
               if (!m.get("category").equals(lastCat)) {
                   if (!lastCat.isEmpty()) out.print("</optgroup>");
                   out.print("<optgroup label='" + m.get("category") + "'>");
                   lastCat = m.get("category");
               } %>
          <option value="<%= m.get("item_id") %>">
            <%= m.get("item_name") %> — ₹<%= m.get("price") %>
          </option>
        <% } if (!lastCat.isEmpty()) out.print("</optgroup>"); %>
      </select>
    </div>
    <div class="form-group" style="margin-bottom:16px">
      <label>Quantity</label>
      <input type="number" name="quantity" min="1" value="1" required style="width:100px">
    </div>
    <button type="submit" class="btn btn-success">Add Item</button>
  </form>
</div>
</div>

<!-- Orders List -->
<div class="card">
  <div class="card-title">📋 Recent Orders</div>
  <table>
    <thead>
      <tr><th>Order #</th><th>Customer</th><th>Table</th><th>Amount</th><th>Status</th><th>Date</th><th>Update / Bill</th></tr>
    </thead>
    <tbody>
    <% if (orders.isEmpty()) { %>
      <tr><td colspan="7" style="text-align:center;padding:30px;color:var(--muted)">No orders yet.</td></tr>
    <% } %>
    <% for (Map<String, String> o : orders) { %>
      <tr>
        <td><strong>#<%= o.get("order_id") %></strong></td>
        <td><%= o.get("customer_name") %></td>
        <td>Table <%= o.get("table_number") %></td>
        <td>₹<%= o.get("total_amount") != null ? String.format("%.2f", Double.parseDouble(o.get("total_amount"))) : "0.00" %></td>
        <td><span class="badge badge-<%= o.get("status") %>"><%= o.get("status") %></span></td>
        <td style="font-size:13px;color:var(--muted)">
          <%= o.get("order_date") != null ? o.get("order_date").substring(0,16) : "" %>
        </td>
        <td style="display:flex;gap:6px;flex-wrap:wrap">
          <% if (!"billed".equals(o.get("status"))) { %>
          <form method="post" action="orders.jsp" style="display:flex;gap:4px;align-items:center">
            <input type="hidden" name="action" value="updatestatus">
            <input type="hidden" name="order_id" value="<%= o.get("order_id") %>">
            <select name="status" style="padding:4px 6px;font-size:12px">
              <option value="pending"   <%= "pending".equals(o.get("status"))   ? "selected":"" %>>Pending</option>
              <option value="preparing" <%= "preparing".equals(o.get("status")) ? "selected":"" %>>Preparing</option>
              <option value="served"    <%= "served".equals(o.get("status"))    ? "selected":"" %>>Served</option>
            </select>
            <button class="btn btn-outline btn-sm">Update</button>
          </form>
          <a href="billing.jsp?order_id=<%= o.get("order_id") %>" class="btn btn-primary btn-sm">💳 Bill</a>
          <% } else { %>
            <a href="billing.jsp?order_id=<%= o.get("order_id") %>" class="btn btn-outline btn-sm">🧾 View Bill</a>
          <% } %>
        </td>
      </tr>
    <% } %>
    </tbody>
  </table>
</div>

</main>
</body>
</html>
