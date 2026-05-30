package com.restaurant.dao;

import com.restaurant.model.MenuItem;
import com.restaurant.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MenuDAO {

    // Get all menu items with category name
    public List<MenuItem> getAllMenuItems() {
        List<MenuItem> list = new ArrayList<>();
        String sql = "SELECT m.*, c.category_name FROM menu_items m " +
                     "JOIN categories c ON m.category_id = c.category_id ORDER BY c.category_name, m.item_name";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                MenuItem item = new MenuItem();
                item.setItemId(rs.getInt("item_id"));
                item.setItemName(rs.getString("item_name"));
                item.setCategoryId(rs.getInt("category_id"));
                item.setCategoryName(rs.getString("category_name"));
                item.setPrice(rs.getDouble("price"));
                item.setDescription(rs.getString("description"));
                item.setAvailable(rs.getBoolean("is_available"));
                list.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(con);
        }
        return list;
    }

    // Get item by ID
    public MenuItem getMenuItemById(int itemId) {
        MenuItem item = null;
        String sql = "SELECT m.*, c.category_name FROM menu_items m " +
                     "JOIN categories c ON m.category_id = c.category_id WHERE m.item_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, itemId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                item = new MenuItem();
                item.setItemId(rs.getInt("item_id"));
                item.setItemName(rs.getString("item_name"));
                item.setCategoryId(rs.getInt("category_id"));
                item.setCategoryName(rs.getString("category_name"));
                item.setPrice(rs.getDouble("price"));
                item.setDescription(rs.getString("description"));
                item.setAvailable(rs.getBoolean("is_available"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(con);
        }
        return item;
    }

    // Add new menu item
    public boolean addMenuItem(MenuItem item) {
        String sql = "INSERT INTO menu_items (item_name, category_id, price, description, is_available) VALUES (?, ?, ?, ?, ?)";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, item.getItemName());
            ps.setInt(2, item.getCategoryId());
            ps.setDouble(3, item.getPrice());
            ps.setString(4, item.getDescription());
            ps.setBoolean(5, item.isAvailable());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.close(con);
        }
    }

    // Update menu item
    public boolean updateMenuItem(MenuItem item) {
        String sql = "UPDATE menu_items SET item_name=?, category_id=?, price=?, description=?, is_available=? WHERE item_id=?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, item.getItemName());
            ps.setInt(2, item.getCategoryId());
            ps.setDouble(3, item.getPrice());
            ps.setString(4, item.getDescription());
            ps.setBoolean(5, item.isAvailable());
            ps.setInt(6, item.getItemId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.close(con);
        }
    }

    // Delete menu item
    public boolean deleteMenuItem(int itemId) {
        String sql = "DELETE FROM menu_items WHERE item_id = ?";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, itemId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBConnection.close(con);
        }
    }

    // Get all categories
    public List<String[]> getAllCategories() {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT * FROM categories ORDER BY category_name";
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new String[]{rs.getString("category_id"), rs.getString("category_name")});
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBConnection.close(con);
        }
        return list;
    }
}
