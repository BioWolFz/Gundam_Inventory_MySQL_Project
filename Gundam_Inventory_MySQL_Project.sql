-- Finding all products with a stock quantity less than or equal to 5 (our "reorder point").
Select p.model_name, p.stock_quantity, c.category_name
From products p
Join categories c ON
	p.category_id = c.category_id
Where stock_quantity <= 5
Order by stock_quantity ASC;

-- Inventory Update
SET SQL_SAFE_UPDATES = 0;
Update
	products p
Join (
	Select
		product_id,
        SUM(quantity_ordered) AS total_sold
	From Orderdetails
    Group by product_id) AS SalesData ON p.product_id = SalesData.product_id
SET
	p.stock_quantity = p.stock_quantity - SalesData.total_sold;
SET SQL_SAFE_UPDATES = 1;

-- Stock_quantity for product went to negative
ALTER TABLE Products
ADD CONSTRAINT check_stock_positive CHECK (stock_quantity >= 0); -- can be used to prevent overselling
-- This query has not been executed yet!!

-- Customers with most money spent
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

-- Full Invoice for a Specific Order
Select
	o.order_id,
	c.customer_id,
	c.first_name,
    c.last_name,
    o.order_date,
    p.model_name,
    od.quantity_ordered,
    od.price_at_sale,
    (od.quantity_ordered * od.price_at_sale) AS Subtotal
From customers c
Join orders o ON
	c.customer_id = o.customer_id
Join orderdetails od ON
	o.order_id = od.order_id
Join products p ON
	p.product_id = od.product_id
Where o.order_id = 2;

-- Sales Analysis: Most Popular Product
Select
	p.product_id,
	p.model_name,
    c.category_name,
    p.price,
    sum(od.quantity_ordered) As TotalUnitsSold
From products p
Join categories c ON
	p.category_id = c.category_id
Join orderdetails od ON
	p.product_id = od.product_id
Group by p.product_id, p.model_name, c.category_name,p.price
Order by TotalUnitsSold Desc;

-- Sales Analysis: Most Popular Product Category
Select
    c.category_name,
    SUM(od.quantity_ordered) As MostSelling
From products p
Join categories c ON
	p.category_id = c.category_id
Join orderdetails od ON
	p.product_id = od.product_id
Group by c.category_name
Order by MostSelling Desc;

-- Sales Analysis: Most Revenue Category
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