<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.restaurant.dao.*, java.sql.*, com.restaurant.util.DBConnection, java.util.*" %>
<%
    String msg = "", msgType = "";
    String action = request.getParameter("action");

    if ("add".equals(action)) {
        int tableNum  = Integer.parseInt(request.getParameter("table_number"));
        int capacity  = Integer.parseInt(request.getParameter("capacity"));
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("INSERT INTO tables_info (table_number, capacity) VALUES (?,?)");
            ps.setInt(1, tableNum); ps.setInt(2, capacity);
            if (ps.executeUpdate() > 0) { msg = "Table added!"; msgType = "success"; }
            else { msg = "Failed to add table."; msgType = "error"; }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    } else if ("update".equals(action)) {
        int tableId = Integer.parseInt(request.getParameter("table_id"));
        String status = request.getParameter("status");
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("UPDATE tables_info SET status=? WHERE table_id=?");
            ps.setString(1, status); ps.setInt(2, tableId);
            if (ps.executeUpdate() > 0) { msg = "Table status updated!"; msgType = "success"; }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    } else if ("delete".equals(action)) {
        int tableId = Integer.parseInt(request.getParameter("table_id"));
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("DELETE FROM tables_info WHERE table_id=?");
            ps.setInt(1, tableId);
            if (ps.executeUpdate() > 0) { msg = "Table removed."; msgType = "success"; }
        } catch (Exception e) { msg = "Error: " + e.getMessage(); msgType = "error"; }
        finally { DBConnection.close(con); }
    }

    // Load tables
    List<Map<String, String>> tables = new ArrayList<>();
    Connection con = null;
    try {
        con = DBConnection.getConnection();
        ResultSet rs = con.createStatement().executeQuery("SELECT * FROM tables_info ORDER BY table_number");
        while (rs.next()) {
            Map<String, String> row = new LinkedHashMap<>();
            row.put("table_id",     rs.getString("table_id"));
            row.put("table_number", rs.getString("table_number"));
            row.put("capacity",     rs.getString("capacity"));
            row.put("status",       rs.getString("status"));
            tables.add(row);
        }
    } catch (Exception e) { e.printStackTrace(); }
    finally { DBConnection.close(con); }
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Table Management</h2>
    <p>Monitor and manage restaurant seating</p>
  </div>
</div>

<% if (!msg.isEmpty()) { %><div class="alert alert-<%= msgType %>"><%= msg %></div><% } %>

<!-- Visual Table Grid -->
<div class="card">
  <div class="card-title">🪑 Current Table Status</div>
  <div class="tables-grid">
  <% for (Map<String, String> t : tables) { %>
    <div class="table-box <%= t.get("status") %>">
      <div class="t-num"><%= t.get("table_number") %></div>
      <div class="t-cap">👥 <%= t.get("capacity") %> seats</div>
      <div style="margin-top:8px">
        <span class="badge badge-<%= t.get("status") %>"><%= t.get("status") %></span>
      </div>
    </div>
  <% } %>
  </div>
</div>

<!-- Add Table -->
<div class="card">
  <div class="card-title">➕ Add New Table</div>
  <form method="post" action="tables.jsp">
    <input type="hidden" name="action" value="add">
    <div class="form-grid">
      <div class="form-group">
        <label>Table Number</label>
        <input type="number" name="table_number" min="1" placeholder="e.g. 7" required>
      </div>
      <div class="form-group">
        <label>Seating Capacity</label>
        <input type="number" name="capacity" min="1" max="20" placeholder="e.g. 4" required>
      </div>
    </div>
    <br>
    <button type="submit" class="btn btn-primary">Add Table</button>
  </form>
</div>

<!-- Table List -->
<div class="card">
  <div class="card-title">📋 All Tables</div>
  <table>
    <thead>
      <tr><th>Table #</th><th>Capacity</th><th>Status</th><th>Update Status</th><th>Delete</th></tr>
    </thead>
    <tbody>
    <% for (Map<String, String> t : tables) { %>
      <tr>
        <td><strong>Table <%= t.get("table_number") %></strong></td>
        <td><%= t.get("capacity") %> seats</td>
        <td><span class="badge badge-<%= t.get("status") %>"><%= t.get("status") %></span></td>
        <td>
          <form method="post" action="tables.jsp" style="display:flex;gap:6px;align-items:center">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="table_id" value="<%= t.get("table_id") %>">
            <select name="status" style="padding:5px 8px;font-size:13px">
              <option value="available" <%= "available".equals(t.get("status")) ? "selected" : "" %>>Available</option>
              <option value="occupied"  <%= "occupied".equals(t.get("status"))  ? "selected" : "" %>>Occupied</option>
              <option value="reserved"  <%= "reserved".equals(t.get("status"))  ? "selected" : "" %>>Reserved</option>
            </select>
            <button class="btn btn-outline btn-sm" type="submit">Update</button>
          </form>
        </td>
        <td>
          <form method="post" action="tables.jsp" onsubmit="return confirm('Remove this table?')">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="table_id" value="<%= t.get("table_id") %>">
            <button class="btn btn-danger btn-sm">Remove</button>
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
