<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.restaurant.util.DBConnection" %>
<%
    // Fetch quick stats
    int totalTables = 0, occupiedTables = 0, totalOrders = 0, pendingOrders = 0;
    double todayRevenue = 0;
    Connection con = null;
    try {
        con = DBConnection.getConnection();
        ResultSet rs;

        rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM tables_info");
        if (rs.next()) totalTables = rs.getInt(1);

        rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM tables_info WHERE status='occupied'");
        if (rs.next()) occupiedTables = rs.getInt(1);

        rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM orders WHERE DATE(order_date)=CURDATE()");
        if (rs.next()) totalOrders = rs.getInt(1);

        rs = con.createStatement().executeQuery("SELECT COUNT(*) FROM orders WHERE status IN ('pending','preparing') AND DATE(order_date)=CURDATE()");
        if (rs.next()) pendingOrders = rs.getInt(1);

        rs = con.createStatement().executeQuery("SELECT COALESCE(SUM(total),0) FROM bills WHERE DATE(bill_date)=CURDATE()");
        if (rs.next()) todayRevenue = rs.getDouble(1);
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBConnection.close(con);
    }
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Dashboard</h2>
    <p>Welcome back — here's today's overview</p>
  </div>
</div>

<div class="stats-grid">
  <div class="stat-card">
    <div class="stat-label">Today's Revenue</div>
    <div class="stat-value">₹<%= String.format("%.0f", todayRevenue) %></div>
    <div class="stat-sub">From billed orders</div>
  </div>
  <div class="stat-card">
    <div class="stat-label">Today's Orders</div>
    <div class="stat-value"><%= totalOrders %></div>
    <div class="stat-sub"><%= pendingOrders %> still active</div>
  </div>
  <div class="stat-card">
    <div class="stat-label">Tables</div>
    <div class="stat-value"><%= occupiedTables %>/<%= totalTables %></div>
    <div class="stat-sub">Occupied right now</div>
  </div>
  <div class="stat-card">
    <div class="stat-label">Pending</div>
    <div class="stat-value"><%= pendingOrders %></div>
    <div class="stat-sub">Orders need attention</div>
  </div>
</div>

<div class="card">
  <div class="card-title">Recent Orders Today</div>
  <table>
    <thead>
      <tr>
        <th>Order #</th><th>Customer</th><th>Table</th>
        <th>Amount</th><th>Status</th><th>Time</th>
      </tr>
    </thead>
    <tbody>
    <%
      Connection con2 = null;
      try {
          con2 = DBConnection.getConnection();
          String sql = "SELECT o.order_id, c.name, t.table_number, o.total_amount, o.status, o.order_date " +
                       "FROM orders o JOIN customers c ON o.customer_id=c.customer_id " +
                       "JOIN tables_info t ON o.table_id=t.table_id " +
                       "WHERE DATE(o.order_date)=CURDATE() ORDER BY o.order_date DESC LIMIT 10";
          ResultSet rs2 = con2.createStatement().executeQuery(sql);
          boolean hasRows = false;
          while (rs2.next()) {
              hasRows = true;
              String status = rs2.getString("status");
    %>
      <tr>
        <td>#<%= rs2.getInt("order_id") %></td>
        <td><%= rs2.getString("name") %></td>
        <td>Table <%= rs2.getInt("table_number") %></td>
        <td>₹<%= String.format("%.2f", rs2.getDouble("total_amount")) %></td>
        <td><span class="badge badge-<%= status %>"><%= status %></span></td>
        <td><%= rs2.getString("order_date").substring(11, 16) %></td>
      </tr>
    <% } if (!hasRows) { %>
      <tr><td colspan="6" style="text-align:center;color:var(--muted);padding:30px">No orders today yet</td></tr>
    <% } } catch (Exception e) { e.printStackTrace(); } finally { DBConnection.close(con2); } %>
    </tbody>
  </table>
</div>

</main>
</body>
</html>
