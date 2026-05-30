<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.restaurant.dao.MenuDAO, com.restaurant.model.MenuItem, java.util.*" %>
<%
    MenuDAO menuDAO = new MenuDAO();
    String msg = "", msgType = "";

    // Handle POST actions
    String action = request.getParameter("action");
    if ("add".equals(action)) {
        MenuItem item = new MenuItem();
        item.setItemName(request.getParameter("item_name"));
        item.setCategoryId(Integer.parseInt(request.getParameter("category_id")));
        item.setPrice(Double.parseDouble(request.getParameter("price")));
        item.setDescription(request.getParameter("description"));
        item.setAvailable(true);
        if (menuDAO.addMenuItem(item)) { msg = "Menu item added successfully!"; msgType = "success"; }
        else { msg = "Failed to add item. Try again."; msgType = "error"; }
    } else if ("delete".equals(action)) {
        int itemId = Integer.parseInt(request.getParameter("item_id"));
        if (menuDAO.deleteMenuItem(itemId)) { msg = "Item deleted."; msgType = "success"; }
        else { msg = "Could not delete item."; msgType = "error"; }
    } else if ("toggle".equals(action)) {
        int itemId = Integer.parseInt(request.getParameter("item_id"));
        MenuItem item = menuDAO.getMenuItemById(itemId);
        if (item != null) {
            item.setAvailable(!item.isAvailable());
            menuDAO.updateMenuItem(item);
            msg = "Item availability updated."; msgType = "success";
        }
    }

    List<MenuItem> menuItems = menuDAO.getAllMenuItems();
    List<String[]> categories = menuDAO.getAllCategories();
%>
<%@ include file="/WEB-INF/nav.jsp" %>

<div class="page-header">
  <div>
    <h2>Menu Management</h2>
    <p>Add, edit, and manage all menu items</p>
  </div>
</div>

<% if (!msg.isEmpty()) { %>
  <div class="alert alert-<%= msgType %>"><%= msg %></div>
<% } %>

<!-- Add Item Form -->
<div class="card">
  <div class="card-title">➕ Add New Menu Item</div>
  <form method="post" action="menu.jsp">
    <input type="hidden" name="action" value="add">
    <div class="form-grid">
      <div class="form-group">
        <label>Item Name</label>
        <input type="text" name="item_name" placeholder="e.g. Butter Chicken" required>
      </div>
      <div class="form-group">
        <label>Category</label>
        <select name="category_id" required>
          <option value="">Select Category</option>
          <% for (String[] cat : categories) { %>
            <option value="<%= cat[0] %>"><%= cat[1] %></option>
          <% } %>
        </select>
      </div>
      <div class="form-group">
        <label>Price (₹)</label>
        <input type="number" name="price" step="0.01" min="0" placeholder="0.00" required>
      </div>
      <div class="form-group">
        <label>Description</label>
        <input type="text" name="description" placeholder="Short description...">
      </div>
    </div>
    <br>
    <button type="submit" class="btn btn-primary">Add to Menu</button>
  </form>
</div>

<!-- Menu Items Table -->
<div class="card">
  <div class="card-title">🍽 All Menu Items (<%= menuItems.size() %>)</div>
  <table>
    <thead>
      <tr>
        <th>#</th><th>Item Name</th><th>Category</th>
        <th>Price</th><th>Description</th><th>Status</th><th>Actions</th>
      </tr>
    </thead>
    <tbody>
    <% if (menuItems.isEmpty()) { %>
      <tr><td colspan="7" style="text-align:center;padding:30px;color:var(--muted)">No items yet. Add one above.</td></tr>
    <% } %>
    <% for (MenuItem item : menuItems) { %>
      <tr>
        <td><%= item.getItemId() %></td>
        <td><strong><%= item.getItemName() %></strong></td>
        <td><%= item.getCategoryName() %></td>
        <td>₹<%= String.format("%.2f", item.getPrice()) %></td>
        <td style="color:var(--muted);font-size:13px"><%= item.getDescription() != null ? item.getDescription() : "-" %></td>
        <td>
          <span class="badge <%= item.isAvailable() ? "badge-available" : "badge-billed" %>">
            <%= item.isAvailable() ? "Available" : "Unavailable" %>
          </span>
        </td>
        <td style="display:flex;gap:6px;flex-wrap:wrap">
          <!-- Toggle availability -->
          <form method="post" action="menu.jsp" style="display:inline">
            <input type="hidden" name="action" value="toggle">
            <input type="hidden" name="item_id" value="<%= item.getItemId() %>">
            <button class="btn btn-outline btn-sm" type="submit">
              <%= item.isAvailable() ? "Disable" : "Enable" %>
            </button>
          </form>
          <!-- Delete -->
          <form method="post" action="menu.jsp" style="display:inline"
                onsubmit="return confirm('Delete this item?')">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="item_id" value="<%= item.getItemId() %>">
            <button class="btn btn-danger btn-sm" type="submit">Delete</button>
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
