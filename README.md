#Gundam Model Shop Inventory and Sales Analysis (MySQL)

##Project Overview

This project implements a fully functional relational database for a hypothetical e-commerce store specializing in **Gundam model kits**, Gunpla in short. The system is designed to manage product catalogs, track complex customer orders, and provide data-driven insights for inventory management and sales strategy.

**Key Skills Demonstrated:** Database Design (Normalization), Complex Multi-Table JOINs, Aggregate Functions (SUM, COUNT), and Data Manipulation (UPDATE).

---

##Database Schema & Design

The database uses five tables connected by **Foreign Keys** to manage the many-to-many relationship between Orders and Products.

| Table Name | Purpose | Relationship |
| :--- | :--- | :--- |
| **Categories** | Defines product grades (HG, MG, PG, RG). | 1-to-Many with Products |
| **Products** | The core inventory (Model Name, Price, Stock). | Many-to-1 with Categories |
| **Customers** | Stores customer data, including location (Dhaka, Beppu, etc.). | 1-to-Many with Orders |
| **Orders** | Records unique sales transactions (Date, Status). | Many-to-1 with Customers |
| **OrderDetails** | Links Orders to Products; records quantity and price at time of sale. | Many-to-Many link between Orders and Products |

### Entity-Relationship Diagram (ERD)

![Gundam Inventory Database ERD](Gundam_Inventory_MySQL_Project.png)

---

##Key Analytical Insights

The following insights were derived by running analytical queries on the sales data:

### 1. Customer Performance (Data Personalization)

We identified the top-spending customer and analyzed key locations (like Dhaka and Beppu).

* **Business Question:** Which customer has spent the most money (total revenue)?
* **Result:** The customer is **Tariq Miah** from **Kyoto**, spending a total of **33,000 (JPY)**.
* **Query Code:**
Select
	c.customer_id,
	concat(first_name,' ', last_name) AS CustomerName,
	c.city,
	sum(quantity_ordered * price_at_sale) As TotalSpent
From Orders o
Join Orderdetails od On
	o.order_id = od.order_id
Join Customers c ON
	c.customer_id = o.customer_id
Group by c.customer_id, c.first_name, c.last_name, c.city
Order by TotalSpent DESC;

### 2. Inventory and Data Integrity (Update)

The inventory was updated by subtracting sold units. The result highlighted a crucial business problem:

* **Problem:** After running the update, the **Perfect Strike Gundam** product showed a **stock quantity of -1**.
* **Insight:** This result demonstrates that the system lacks an **application-side constraint** to prevent overselling. The `-1` serves as a flag for a pending cancellation or backorder. This validates the need for a `CHECK (stock_quantity >= 0)` constraint or front-end logic.

### 3. Category Sales Performance (Combined)

This analysis determines which product grades are the most profitable.

* **Business Question:** Which model category generates the highest revenue and highest unit volume?
* **Result (Revenue):** The highest revenue category is **Perfect Grade(PG)** with **60,500 (JPY)** in sales.
* **Result (Units):** The highest unit volume category is **High Grade(HG)** with **10** units.
* **Query Code:**
Select
    c.category_name,
    SUM(od.quantity_ordered) As TotalQuantitySold,
    SUM(od.quantity_ordered * price_at_sale) As TotalRevenue
From products p
Join categories c ON
	p.category_id = c.category_id
Join orderdetails od ON
	p.product_id = od.product_id
Group by c.category_name
Order by TotalRevenue Desc;

---

##Project Execution (Setup Instructions)

### Prerequisites
* MySQL Server (version 8.0+)
* MySQL Workbench

### How to Rebuild the Database

1.  Open MySQL Workbench and connect to your local instance.
2.  Open the **`gundam_inventory_db.sql`** file.
3.  Execute the script sequentially. This will create the database, define the schema, insert all product/customer data, and run the `UPDATE` query (Q2) to sync inventory.
4.  All seven analytical queries are included in the script for easy analysis.

```sql
-- Example of the Q3 Top Spender Query (Full code in gundam_inventory_db.sql)
SELECT
    c.first_name,
    SUM(od.quantity_ordered * od.price_at_sale) AS total_spent_jpy

...
