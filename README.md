# 🍽 Restaurant Management System
## JSP + JDBC + MySQL — Setup Guide

---

## ✅ PREREQUISITES

Install these if you don't have them:
- **Java JDK 11+** → https://adoptium.net
- **Apache Tomcat 10** → https://tomcat.apache.org/download-10.cgi
- **MySQL 8+** → https://dev.mysql.com/downloads/mysql/
- **Maven** → https://maven.apache.org/download.cgi
- **VS Code Extensions:**
  - Extension Pack for Java
  - Tomcat for Java (by Wei Shen)
  - Maven for Java

---

## 🗄 STEP 1: Set Up the Database

1. Open MySQL Workbench or MySQL CLI
2. Run the file: `database.sql`
   ```sql
   source /path/to/RestaurantMS/database.sql;
   ```
3. This creates the `restaurant_db` database with all tables + sample data

---

## 🔧 STEP 2: Configure Database Password

Open this file:
```
src/main/java/com/restaurant/util/DBConnection.java
```

Change this line to your MySQL root password:
```java
private static final String PASSWORD = "your_password"; // ← Change this
```

---

## 📦 STEP 3: Build the Project

In VS Code terminal:
```bash
cd RestaurantMS
mvn clean package
```

This creates: `target/RestaurantMS.war`

---

## 🚀 STEP 4: Deploy to Tomcat

### Option A — Tomcat for Java Extension (Easiest in VS Code):
1. Install "Tomcat for Java" extension
2. Click the Tomcat icon in the sidebar
3. Add your Tomcat 10 installation folder
4. Right-click on Tomcat server → "Add Deployment" → select `target/RestaurantMS.war`
5. Click ▶ Run

### Option B — Manual:
1. Copy `target/RestaurantMS.war` to Tomcat's `webapps/` folder
2. Start Tomcat: `./bin/startup.sh` (Mac/Linux) or `bin\startup.bat` (Windows)

---

## 🌐 STEP 5: Open the App

Go to: **http://localhost:8080/RestaurantMS**

---

## 📁 PROJECT STRUCTURE

```
RestaurantMS/
├── pom.xml                          ← Maven config
├── database.sql                     ← Run this first!
└── src/main/
    ├── java/com/restaurant/
    │   ├── util/
    │   │   └── DBConnection.java    ← DB connection
    │   ├── model/
    │   │   └── Models.java          ← Data models
    │   └── dao/
    │       ├── MenuDAO.java         ← Menu CRUD
    │       └── OrderDAO.java        ← Order/Bill/Table/Customer logic
    └── webapp/
        ├── WEB-INF/
        │   ├── web.xml              ← App config
        │   └── nav.jsp              ← Shared sidebar
        ├── css/
        │   └── style.css            ← All styling
        ├── index.jsp                ← Dashboard
        └── pages/
            ├── menu.jsp             ← Menu Management
            ├── tables.jsp           ← Table Management
            ├── customers.jsp        ← Customer Management
            ├── orders.jsp           ← Order Management
            └── billing.jsp          ← Billing & Invoices
```

---

## 🎯 FEATURES IMPLEMENTED

| Feature | Description |
|---|---|
| 📊 Dashboard | Today's revenue, orders, table occupancy |
| 🍕 Menu Management | Add, delete, enable/disable items by category |
| 🪑 Table Management | Visual grid, status updates (available/occupied/reserved) |
| 👥 Customer Management | Add, search, delete customers |
| 🧾 Order Management | Create orders, add items, update status |
| 💳 Billing | Generate bill with 5% GST, print invoice |

---

## ❗ COMMON ERRORS & FIXES

| Error | Fix |
|---|---|
| `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | MySQL JAR not in classpath. Run `mvn clean package` |
| `Access denied for user 'root'` | Wrong password in `DBConnection.java` |
| `Communications link failure` | MySQL not running. Start MySQL service |
| `404 Not Found` | WAR not deployed. Check Tomcat logs |
| `Table doesn't exist` | Run `database.sql` first |

---

## 💡 JDBC CONCEPTS USED (For your assignment explanation)

1. **`Class.forName()`** — Loads MySQL JDBC driver
2. **`DriverManager.getConnection()`** — Opens DB connection
3. **`PreparedStatement`** — Prevents SQL injection, executes queries
4. **`ResultSet`** — Iterates through query results
5. **`Statement.RETURN_GENERATED_KEYS`** — Gets auto-generated IDs
6. **Connection pooling pattern** — Open, use, always close in `finally`
