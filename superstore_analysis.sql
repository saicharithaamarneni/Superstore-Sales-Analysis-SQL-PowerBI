CREATE DATABASE superstore_db;
USE superstore_db;

CREATE TABLE superstore_sales (
    row_id INT,
    order_id VARCHAR(50),
    order_date VARCHAR(20),
    ship_date VARCHAR(20),
    ship_mode VARCHAR(50),
    customer_id VARCHAR(50),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(50),
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(20),
    region VARCHAR(50),
    product_id VARCHAR(50),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales DECIMAL(10, 2)
);
-- 1. Check total records & fix date format
SELECT COUNT(*) AS total_rows FROM superstore_sales;

SET SQL_SAFE_UPDATES = 0;
UPDATE superstore_sales 
SET order_date = STR_TO_DATE(order_date, '%d/%m/%Y'),
    ship_date = STR_TO_DATE(ship_date, '%d/%m/%Y');

-- 2. Total Sales & Total Orders by Category
SELECT category, 
       COUNT(DISTINCT order_id) AS total_orders, 
       ROUND(SUM(sales), 2) AS total_sales
FROM superstore_sales
GROUP BY category
ORDER BY total_sales DESC;

-- 3. Top 5 Customers by Revenue (Window Function - Interview Favourite)
WITH CustomerSales AS (
    SELECT customer_id, customer_name, segment,
           ROUND(SUM(sales), 2) AS total_spent
    FROM superstore_sales
    GROUP BY customer_id, customer_name, segment
)
SELECT *, DENSE_RANK() OVER(ORDER BY total_spent DESC) AS customer_rank
FROM CustomerSales
LIMIT 5;

-- 4. Year-over-Year (YoY) Sales Growth (CTE + LAG Function)
WITH YearlySales AS (
    SELECT YEAR(order_date) AS order_year,
           ROUND(SUM(sales), 2) AS current_year_sales
    FROM superstore_sales
    GROUP BY YEAR(order_date)
)
SELECT order_year,
       current_year_sales,
       LAG(current_year_sales) OVER(ORDER BY order_year) AS prev_year_sales,
       ROUND(((current_year_sales - LAG(current_year_sales) OVER(ORDER BY order_year)) / 
       LAG(current_year_sales) OVER(ORDER BY order_year)) * 100, 2) AS yoy_growth_pct
FROM YearlySales;

