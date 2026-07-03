-- =========================================================
-- RETAIL SALES INSIGHTS PROJECT
-- SQL Fundamentals: SELECT, WHERE, ORDER BY, GROUP BY, Aggregations
-- Compatible with MySQL / PostgreSQL (minor syntax tweaks noted)
-- =========================================================

-- -------------------------
-- 1. CREATE DATABASE
-- -------------------------
-- MySQL:
CREATE DATABASE IF NOT EXISTS retail_sales_db;
USE retail_sales_db;

-- (PostgreSQL users: run `CREATE DATABASE retail_sales_db;` separately,
--  connect to it, then skip the USE statement — Postgres doesn't support it.)


-- -------------------------
-- 2. CREATE TABLES
-- -------------------------

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY AUTO_INCREMENT,   -- Postgres: use SERIAL PRIMARY KEY
    customer_name VARCHAR(100) NOT NULL,
    city          VARCHAR(50),
    signup_date   DATE
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY AUTO_INCREMENT,   -- Postgres: use SERIAL PRIMARY KEY
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50),
    price         DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id      INT PRIMARY KEY AUTO_INCREMENT,   -- Postgres: use SERIAL PRIMARY KEY
    customer_id   INT,
    product_id    INT,
    quantity      INT NOT NULL,
    order_date    DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- -------------------------
-- 3. INSERT SAMPLE DATA
-- -------------------------

INSERT INTO customers (customer_name, city, signup_date) VALUES
('Ali Raza',        'Lahore',     '2024-01-10'),
('Sara Khan',       'Karachi',    '2024-02-15'),
('Bilal Ahmed',     'Islamabad',  '2024-01-22'),
('Ayesha Malik',    'Lahore',     '2024-03-05'),
('Hamza Tariq',     'Faisalabad', '2024-02-28'),
('Fatima Noor',     'Karachi',    '2024-04-12'),
('Usman Sheikh',    'Lahore',     '2024-03-19'),
('Zainab Iqbal',    'Multan',     '2024-05-01');

INSERT INTO products (product_name, category, price) VALUES
('Wireless Mouse',      'Electronics', 1200.00),
('Bluetooth Speaker',   'Electronics', 3500.00),
('Office Chair',        'Furniture',   15000.00),
('Desk Lamp',           'Furniture',   2200.00),
('Notebook Set',        'Stationery',  450.00),
('Ballpoint Pens (10)', 'Stationery',  300.00),
('Laptop Stand',        'Electronics', 2800.00),
('Water Bottle',        'Accessories', 800.00);

INSERT INTO orders (customer_id, product_id, quantity, order_date) VALUES
(1, 1, 2, '2024-06-01'),
(1, 5, 3, '2024-06-03'),
(2, 3, 1, '2024-06-05'),
(3, 2, 1, '2024-06-06'),
(4, 4, 2, '2024-06-08'),
(2, 6, 5, '2024-06-10'),
(5, 1, 1, '2024-06-11'),
(6, 7, 1, '2024-06-12'),
(7, 8, 2, '2024-06-14'),
(1, 3, 1, '2024-06-15'),
(8, 2, 2, '2024-06-16'),
(3, 5, 4, '2024-06-18'),
(4, 6, 3, '2024-06-19'),
(6, 1, 2, '2024-06-20'),
(2, 8, 1, '2024-06-21');


-- =========================================================
-- 4. INSIGHT QUERIES
-- =========================================================

-- Q1: Basic SELECT — list all products with price above 1000
-- Insight: which products fall in the higher price bracket
SELECT * FROM products WHERE price > 1000
ORDER BY price DESC;

#Q2: WHERE + ORDER BY — orders placed in June, most recent first
Select order_id, product_id, quantity, order_date FROM orders 
WHERE order_date between '2024-06-01' AND '2024-06-30'
ORDER BY order_date DESC;

#Q3: GROUP BY + COUNT — number of orders placed by each customer
Select customer_id, COUNT(*) AS total_orders
from orders
GROUP BY customer_id
ORDER BY total_orders DESC;

#Q4: GROUP BY + SUM — total quantity sold per product
SELECT product_id, SUM(quantity) as total_units_sold
FROM orders
GROUP BY product_id
ORDER BY total_units_sold DESC;

#Q5: JOIN + SUM — total revenue generated per product
-- Insight: which products earn the most money (quantity * price)
SELECT p.product_name, p.category,
       SUM(o.quantity * p.price) AS total_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.product_name, p.category
ORDER BY total_revenue DESC;
SELECT c.customer_name,
       AVG(o.quantity * p.price) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
GROUP BY c.customer_name
ORDER BY avg_order_value DESC;
 
 
-- Q7: WHERE + GROUP BY + COUNT — number of Electronics orders per city
SELECT c.city, COUNT(*) AS electronics_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
WHERE p.category = 'Electronics'
GROUP BY c.city
ORDER BY electronics_orders DESC;
 
 
-- Q8: GROUP BY + HAVING — customers who placed more than 2 orders
-- (HAVING filters on aggregated results, unlike WHERE)
SELECT customer_id, COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 2
ORDER BY total_orders DESC;
 
 
-- Q9: Category-level summary — revenue, units sold, and avg price per category
SELECT p.category,
       COUNT(o.order_id)        AS num_orders,
       SUM(o.quantity)          AS total_units,
       SUM(o.quantity * p.price) AS total_revenue,
       AVG(p.price)             AS avg_product_price
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;
 
 
-- Q10: Top spending customers overall
SELECT c.customer_name, c.city,
       SUM(o.quantity * p.price) AS total_spent
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
GROUP BY c.customer_name, c.city
ORDER BY total_spent DESC
LIMIT 5;
