-- ============================================
--   RESTAURANT MANAGEMENT SYSTEM - DATABASE
-- ============================================

CREATE DATABASE IF NOT EXISTS restaurant_db;
USE restaurant_db;

-- TABLES
CREATE TABLE IF NOT EXISTS tables_info (
    table_id INT AUTO_INCREMENT PRIMARY KEY,
    table_number INT NOT NULL UNIQUE,
    capacity INT NOT NULL,
    status ENUM('available', 'occupied', 'reserved') DEFAULT 'available'
);

-- CUSTOMERS
CREATE TABLE IF NOT EXISTS customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- MENU CATEGORIES
CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
);

-- MENU ITEMS
CREATE TABLE IF NOT EXISTS menu_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    category_id INT,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT,
    is_available BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- ORDERS
CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    table_id INT,
    customer_id INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'preparing', 'served', 'billed') DEFAULT 'pending',
    total_amount DECIMAL(10, 2) DEFAULT 0,
    FOREIGN KEY (table_id) REFERENCES tables_info(table_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ORDER ITEMS
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    item_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

-- BILLS
CREATE TABLE IF NOT EXISTS bills (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNIQUE,
    subtotal DECIMAL(10, 2),
    tax DECIMAL(10, 2),
    total DECIMAL(10, 2),
    payment_method ENUM('cash', 'card', 'upi') DEFAULT 'cash',
    bill_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ============================================
--   SAMPLE DATA
-- ============================================

INSERT INTO tables_info (table_number, capacity) VALUES
(1, 2), (2, 4), (3, 4), (4, 6), (5, 6), (6, 8);

INSERT INTO categories (category_name) VALUES
('Starters'), ('Main Course'), ('Beverages'), ('Desserts'), ('Breads');

INSERT INTO menu_items (item_name, category_id, price, description) VALUES
('Veg Spring Roll', 1, 120.00, 'Crispy veggie rolls'),
('Paneer Tikka', 1, 180.00, 'Grilled cottage cheese'),
('Chicken Wings', 1, 200.00, 'Spicy chicken wings'),
('Dal Makhani', 2, 150.00, 'Creamy black lentils'),
('Paneer Butter Masala', 2, 200.00, 'Rich tomato-based curry'),
('Chicken Biryani', 2, 280.00, 'Aromatic rice dish'),
('Veg Fried Rice', 2, 160.00, 'Stir fried vegetable rice'),
('Masala Chai', 3, 40.00, 'Spiced Indian tea'),
('Cold Coffee', 3, 80.00, 'Chilled coffee with ice cream'),
('Fresh Lime Soda', 3, 60.00, 'Refreshing lime drink'),
('Gulab Jamun', 4, 80.00, 'Sweet milk dumplings'),
('Chocolate Brownie', 4, 120.00, 'Warm chocolate brownie'),
('Butter Naan', 5, 40.00, 'Soft butter bread'),
('Tandoori Roti', 5, 30.00, 'Whole wheat tandoor bread');
