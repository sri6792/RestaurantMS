package com.restaurant.dao;

import com.restaurant.util.DBConnection;
import java.sql.*;
import java.util.*;

// =================== CustomerDAO ===================
class CustomerDAO {

    public boolean addCustomer(String name, String phone, String email) {
        String sql = "INSERT INTO customers (name, phone, email) VALUES (?, ?, ?)";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name); ps.setString(2, phone); ps.setString(3, email);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }

    public List<Map<String, String>> getAllCustomers() {
        List<Map<String, String>> list = new ArrayList<>();
        String sql = "SELECT * FROM customers ORDER BY created_at DESC";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            ResultSet rs = con.prepareStatement(sql).executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("customer_id", rs.getString("customer_id"));
                row.put("name", rs.getString("name"));
                row.put("phone", rs.getString("phone"));
                row.put("email", rs.getString("email"));
                row.put("created_at", rs.getString("created_at"));
                list.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return list;
    }

    public boolean deleteCustomer(int id) {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("DELETE FROM customers WHERE customer_id=?");
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }
}

// =================== TableDAO ===================
class TableDAO {

    public List<Map<String, String>> getAllTables() {
        List<Map<String, String>> list = new ArrayList<>();
        String sql = "SELECT * FROM tables_info ORDER BY table_number";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            ResultSet rs = con.prepareStatement(sql).executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("table_id", rs.getString("table_id"));
                row.put("table_number", rs.getString("table_number"));
                row.put("capacity", rs.getString("capacity"));
                row.put("status", rs.getString("status"));
                list.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return list;
    }

    public boolean updateTableStatus(int tableId, String status) {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("UPDATE tables_info SET status=? WHERE table_id=?");
            ps.setString(1, status); ps.setInt(2, tableId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }

    public boolean addTable(int tableNumber, int capacity) {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("INSERT INTO tables_info (table_number, capacity) VALUES (?, ?)");
            ps.setInt(1, tableNumber); ps.setInt(2, capacity);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }
}

// =================== OrderDAO ===================
public class OrderDAO {

    // Create new order, returns generated order_id
    public int createOrder(int tableId, int customerId) {
        String sql = "INSERT INTO orders (table_id, customer_id, status) VALUES (?, ?, 'pending')";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, tableId); ps.setInt(2, customerId);
            ps.executeUpdate();
            // Mark table as occupied
            new TableDAO().updateTableStatus(tableId, "occupied");
            ResultSet rs = ps.getGeneratedKeys();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return -1;
    }

    // Add item to order
    public boolean addOrderItem(int orderId, int itemId, int quantity, double price) {
        String sql = "INSERT INTO order_items (order_id, item_id, quantity, price) VALUES (?, ?, ?, ?)";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, orderId); ps.setInt(2, itemId);
            ps.setInt(3, quantity); ps.setDouble(4, price);
            boolean result = ps.executeUpdate() > 0;
            // Update total
            updateOrderTotal(orderId);
            return result;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }

    // Recalculate order total
    private void updateOrderTotal(int orderId) {
        String sql = "UPDATE orders SET total_amount = (SELECT SUM(quantity * price) FROM order_items WHERE order_id = ?) WHERE order_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, orderId); ps.setInt(2, orderId);
            ps.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
    }

    // Get all orders
    public List<Map<String, String>> getAllOrders() {
        List<Map<String, String>> list = new ArrayList<>();
        String sql = "SELECT o.*, c.name as customer_name, t.table_number " +
                     "FROM orders o JOIN customers c ON o.customer_id = c.customer_id " +
                     "JOIN tables_info t ON o.table_id = t.table_id ORDER BY o.order_date DESC";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            ResultSet rs = con.prepareStatement(sql).executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("order_id", rs.getString("order_id"));
                row.put("customer_name", rs.getString("customer_name"));
                row.put("table_number", rs.getString("table_number"));
                row.put("status", rs.getString("status"));
                row.put("total_amount", rs.getString("total_amount"));
                row.put("order_date", rs.getString("order_date"));
                list.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return list;
    }

    // Get order items for a specific order
    public List<Map<String, String>> getOrderItems(int orderId) {
        List<Map<String, String>> list = new ArrayList<>();
        String sql = "SELECT oi.*, m.item_name FROM order_items oi " +
                     "JOIN menu_items m ON oi.item_id = m.item_id WHERE oi.order_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("item_name", rs.getString("item_name"));
                row.put("quantity", rs.getString("quantity"));
                row.put("price", rs.getString("price"));
                row.put("subtotal", String.valueOf(rs.getInt("quantity") * rs.getDouble("price")));
                list.add(row);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return list;
    }

    // Update order status
    public boolean updateOrderStatus(int orderId, String status) {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement("UPDATE orders SET status=? WHERE order_id=?");
            ps.setString(1, status); ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }

    // Generate Bill
    public boolean generateBill(int orderId, String paymentMethod) {
        String sql = "INSERT INTO bills (order_id, subtotal, tax, total, payment_method) " +
                     "SELECT order_id, total_amount, ROUND(total_amount * 0.05, 2), " +
                     "ROUND(total_amount * 1.05, 2), ? FROM orders WHERE order_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, paymentMethod); ps.setInt(2, orderId);
            boolean result = ps.executeUpdate() > 0;
            if (result) updateOrderStatus(orderId, "billed");
            return result;
        } catch (SQLException e) { e.printStackTrace(); return false; }
        finally { DBConnection.close(con); }
    }

    // Get bill details
    public Map<String, String> getBillDetails(int orderId) {
        Map<String, String> bill = new LinkedHashMap<>();
        String sql = "SELECT b.*, o.order_date, c.name as customer_name, t.table_number " +
                     "FROM bills b JOIN orders o ON b.order_id = o.order_id " +
                     "JOIN customers c ON o.customer_id = c.customer_id " +
                     "JOIN tables_info t ON o.table_id = t.table_id WHERE b.order_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, orderId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                bill.put("bill_id", rs.getString("bill_id"));
                bill.put("order_id", rs.getString("order_id"));
                bill.put("customer_name", rs.getString("customer_name"));
                bill.put("table_number", rs.getString("table_number"));
                bill.put("subtotal", rs.getString("subtotal"));
                bill.put("tax", rs.getString("tax"));
                bill.put("total", rs.getString("total"));
                bill.put("payment_method", rs.getString("payment_method"));
                bill.put("bill_date", rs.getString("bill_date"));
            }
        } catch (SQLException e) { e.printStackTrace(); }
        finally { DBConnection.close(con); }
        return bill;
    }
}
