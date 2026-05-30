<%-- nav.jsp - Include this in every page --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Restaurant MS</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<aside class="sidebar">
  <div class="sidebar-brand">
    <h1>🍽 Bella Vista</h1>
    <p>Management System</p>
  </div>
  <nav>
    <div class="nav-section">Main</div>
    <a href="${pageContext.request.contextPath}/index.jsp" class="nav-link">
      <span class="icon">📊</span> Dashboard
    </a>

    <div class="nav-section">Operations</div>
    <a href="${pageContext.request.contextPath}/pages/tables.jsp" class="nav-link">
      <span class="icon">🪑</span> Tables
    </a>
    <a href="${pageContext.request.contextPath}/pages/orders.jsp" class="nav-link">
      <span class="icon">🧾</span> Orders
    </a>
    <a href="${pageContext.request.contextPath}/pages/billing.jsp" class="nav-link">
      <span class="icon">💳</span> Billing
    </a>

    <div class="nav-section">Manage</div>
    <a href="${pageContext.request.contextPath}/pages/menu.jsp" class="nav-link">
      <span class="icon">🍕</span> Menu
    </a>
    <a href="${pageContext.request.contextPath}/pages/customers.jsp" class="nav-link">
      <span class="icon">👥</span> Customers
    </a>
  </nav>
</aside>

<main class="main-content">
