<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.restaurant.util.DBConnection, java.util.*" %>
<%
    String msg = "", msgType = "";
    String action = request.getParameter("action");
    int selectedOrderId = -1;

    if (request.getParameter("order_id") != null && !request.getParameter("order_id").isEmpty()) {
        selectedOrderId = Integer.parseInt(request.getParameter("order_id"));
    }

    if ("generate".equals(action)) {
        int orderId       = Integer.parseInt(request.getParameter("order_id"));
        String payment    = request.getParameter("payment_method");
        selectedOrderId   = orderId;
        Connection con    = null;
        try {
            con = DBConnection.getConnection();
            // Check if bill already exists
            PreparedStatement chk = con.prepareStatement("SELECT bill_id FROM bills WHERE order_id=?");
            chk.setInt(1, orderId);
            ResultSet chkRs = chk.executeQuery();
            if (chkRs.next()) {
                msg = "Bill already generated for this order."; msgType = "error";
            } else {
                PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO bills (order_id, subtotal, tax, total, payment_method) " +
                    "SELECT order_id, total_amount, ROUND(total_amount*0.05,2), " +
                    "ROUND(total_amount*1.05,2), ? FROM orders WHERE order_id=?");
                ps.setString(1, payment); ps.setInt(2, orderId);
                if (ps.executeUpdate() > 0) {
                    PreparedStatement ps2 = con.prepareStatement("UPDATE orders SET status='billed' WHERE order_id=?");
                    ps2.setInt(1, orderId); ps2.executeUpdate();
                    PreparedStatement ps3 = con.prepareStatement(
                        "UPDATE tables_info SET status='available' WHERE table_id=(SELECT table_id FROM orders WHERE order_id=?)");
                    ps3.setInt(1, orderId); ps3.executeUpdate();
                    msg = "Bill generated successfully! Table is now available."; msgType = "success";
                }
            }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    }

    // Load active orders (not yet billed) for dropdown
    List<Map<String, String>> activeOrders = new ArrayList<>();
    Connection con = null;
    try {
        con = DBConnection.getConnection();
        ResultSet rs = con.createStatement().executeQuery(
            "SELECT o.*, c.name, t.table_number FROM orders o " +
            "JOIN customers c ON o.customer_id=c.customer_id " +
            "JOIN tables_info t ON o.table_id=t.table_id " +
            "WHERE o.status != 'billed' ORDER BY o.order_date DESC");
        while (rs.next()) {
            Map<String, String> r = new LinkedHashMap<>();
            r.put("order_id",     rs.getString("order_id"));
            r.put("name",         rs.getString("name"));
            r.put("table_number", rs.getString("table_number"));
            r.put("total_amount", rs.getString("total_amount"));
            activeOrders.add(r);
        }
    } catch (Exception e) { e.printStackTrace(); }
    finally { DBConnection.close(con); }

    // Load bill + order items if order selected
    Map<String, String> bill         = new LinkedHashMap<>();
    Map<String, String> orderInfo    = new LinkedHashMap<>();
    List<Map<String, String>> items  = new ArrayList<>();

    if (selectedOrderId > 0) {
        con = null;
        try {
            con = DBConnection.getConnection();
            // Order info
            PreparedStatement ps = con.prepareStatement(
                "SELECT o.*, c.name, c.phone, t.table_number FROM orders o " +
                "JOIN customers c ON o.customer_id=c.customer_id " +
                "JOIN tables_info t ON o.table_id=t.table_id WHERE o.order_id=?");
            ps.setInt(1, selectedOrderId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                orderInfo.put("order_id",     rs.getString("order_id"));
                orderInfo.put("customer",     rs.getString("name"));
                orderInfo.put("phone",        rs.getString("phone"));
                orderInfo.put("table_number", rs.getString("table_number"));
                orderInfo.put("status",       rs.getString("status"));
                orderInfo.put("total",        rs.getString("total_amount"));
                orderInfo.put("order_date",   rs.getString("order_date"));
            }
            // Order items
            PreparedStatement ps2 = con.prepareStatement(
                "SELECT oi.*, m.item_name FROM order_items oi JOIN menu_items m ON oi.item_id=m.item_id WHERE oi.order_id=?");
            ps2.setInt(1, selectedOrderId);
            ResultSet rs2 = ps2.executeQuery();
            while (rs2.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("item_name", rs2.getString("item_name"));
                row.put("quantity",  rs2.getString("quantity"));
                row.put("price",     rs2.getString("price"));
                row.put("subtotal",  String.format("%.2f", rs2.getInt("quantity") * rs2.getDouble("price")));
                items.add(row);
            }
            // Bill info (if already billed)
            PreparedStatement ps3 = con.prepareStatement("SELECT * FROM bills WHERE order_id=?");
            ps3.setInt(1, selectedOrderId);
            ResultSet rs3 = ps3.executeQuery();
            if (rs3.next()) {
                bill.put("bill_id",         rs3.getString("bill_id"));
                bill.put("subtotal",        rs3.getString("subtotal"));
                bill.put("tax",             rs3.getString("tax"));
                bill.put("total",           rs3.getString("total"));
                bill.put("payment_method",  rs3.getString("payment_method"));
                bill.put("bill_date",       rs3.getString("bill_date"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
    }

    double subtotal = 0;
    for (Map<String, String> it : items) subtotal += Double.parseDouble(it.get("subtotal"));
    double tax   = Math.round(subtotal * 0.05 * 100.0) / 100.0;
    double total = subtotal + tax;
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Billing</h2>
    <p>Generate and print customer bills</p>
  </div>
</div>

<% if (!msg.isEmpty()) { %><div class="alert alert-<%= msgType %>"><%= msg %></div><% } %>

<div style="display:grid;grid-template-columns:340px 1fr;gap:20px;align-items:start">

<!-- LEFT: Select Order + Generate -->
<div>
  <div class="card">
    <div class="card-title">💳 Select Order to Bill</div>
    <form method="get" action="billing.jsp">
      <div class="form-group" style="margin-bottom:14px">
        <label>Active Orders</label>
        <select name="order_id" required onchange="this.form.submit()">
          <option value="">-- Select Order --</option>
          <% for (Map<String, String> o : activeOrders) { %>
            <option value="<%= o.get("order_id") %>"
              <%= String.valueOf(selectedOrderId).equals(o.get("order_id")) ? "selected" : "" %>>
              #<%= o.get("order_id") %> — <%= o.get("name") %> (Table <%= o.get("table_number") %>)
              — ₹<%= o.get("total_amount") != null ? o.get("total_amount") : "0" %>
            </option>
          <% } %>
        </select>
      </div>
    </form>

    <% if (selectedOrderId > 0 && bill.isEmpty()) { %>
    <hr style="border-color:var(--border);margin:16px 0">
    <form method="post" action="billing.jsp">
      <input type="hidden" name="action" value="generate">
      <input type="hidden" name="order_id" value="<%= selectedOrderId %>">
      <div class="form-group" style="margin-bottom:14px">
        <label>Payment Method</label>
        <select name="payment_method">
          <option value="cash">💵 Cash</option>
          <option value="card">💳 Card</option>
          <option value="upi">📱 UPI</option>
        </select>
      </div>
      <button type="submit" class="btn btn-primary" style="width:100%">
        Generate Bill
      </button>
    </form>
    <% } else if (!bill.isEmpty()) { %>
      <div class="alert alert-success" style="margin-top:16px">
        ✅ Bill #<%= bill.get("bill_id") %> generated via <%= bill.get("payment_method").toUpperCase() %>
      </div>
      <button onclick="window.print()" class="btn btn-outline" style="width:100%;margin-top:8px">
        🖨 Print Bill
      </button>
    <% } %>
  </div>
</div>

<!-- RIGHT: Bill Preview -->
<% if (selectedOrderId > 0 && !orderInfo.isEmpty()) { %>
<div class="bill-box">
  <h2>🍽 Bella Vista</h2>
  <div class="bill-meta">
    Restaurant Management System<br>
    <%= !bill.isEmpty() ? "Bill #" + bill.get("bill_id") + " | " : "" %>
    Order #<%= orderInfo.get("order_id") %><br>
    <%= orderInfo.get("order_date") != null ? orderInfo.get("order_date").substring(0, 16) : "" %>
  </div>
  <hr>
  <table>
    <tr style="background:#f5f5f5">
      <th style="text-align:left">Customer</th>
      <td colspan="3"><%= orderInfo.get("customer") %></td>
    </tr>
    <tr>
      <th style="text-align:left">Table</th>
      <td colspan="3">Table <%= orderInfo.get("table_number") %></td>
    </tr>
    <% if (!bill.isEmpty()) { %>
    <tr>
      <th style="text-align:left">Payment</th>
      <td colspan="3"><%= bill.get("payment_method").toUpperCase() %></td>
    </tr>
    <% } %>
  </table>
  <hr style="margin:12px 0">

  <!-- Items -->
  <table>
    <thead>
      <tr style="border-bottom:1px solid #ddd">
        <th style="text-align:left">Item</th>
        <th style="text-align:center">Qty</th>
        <th style="text-align:right">Price</th>
        <th style="text-align:right">Total</th>
      </tr>
    </thead>
    <tbody>
    <% for (Map<String, String> it : items) { %>
      <tr>
        <td><%= it.get("item_name") %></td>
        <td style="text-align:center"><%= it.get("quantity") %></td>
        <td style="text-align:right">₹<%= it.get("price") %></td>
        <td style="text-align:right">₹<%= it.get("subtotal") %></td>
      </tr>
    <% } %>
    </tbody>
    <tfoot>
      <tr style="border-top:1px solid #ddd">
        <td colspan="3" style="text-align:right;padding-top:8px">Subtotal:</td>
        <td style="text-align:right;padding-top:8px">₹<%= String.format("%.2f", subtotal) %></td>
      </tr>
      <tr>
        <td colspan="3" style="text-align:right">GST (5%):</td>
        <td style="text-align:right">₹<%= String.format("%.2f", tax) %></td>
      </tr>
      <tr class="bill-total">
        <td colspan="3" style="text-align:right">TOTAL:</td>
        <td style="text-align:right">₹<%= String.format("%.2f", total) %></td>
      </tr>
    </tfoot>
  </table>

  <div class="bill-footer">
    Thank you for dining with us! 🙏<br>
    Please visit again — Bella Vista
  </div>
</div>
<% } %>
</div>

</main>
</body>
</html>
