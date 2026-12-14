-- SQL Interview Practice Workbook - all 50 solutions (PostgreSQL)
-- Rowline Studio, by Saidur Rahman. Companion to the workbook; dataset:
-- https://github.com/saidurrahman01/sql-interview-workbook
-- Run setup_postgresql.sql first (empty database), then run any solution below.
-- Expected output for each problem is printed in the workbook and summarised
-- in VALIDATION_REPORT.md. Solutions were originally executed on
-- PostgreSQL 16.2; the 14 Dec 2026 corrections (Problems 11, 16, 19, 20, 22,
-- 30, 36, 37, 40, 42, 45) were re-derived from the published dataset and
-- cross-checked in SQLite where the syntax allows.
-- Licence: personal learning (or one classroom/teaching use you run yourself).
-- Do not resell, re-upload or share. Short excerpts with credit are fine.


-- ============================================================
-- Problem 1. Cheapest products [Level 1 - Basics]
-- List the 5 cheapest products with name, category and price.
-- Expected: 5 row(s); first row: Sticky Notes Pack, Stationery, 9.00
-- ============================================================
SELECT product_name, category, unit_price
FROM products
ORDER BY unit_price, product_name
LIMIT 5;


-- ============================================================
-- Problem 2. Customers in one country [Level 1 - Basics]
-- Show first name, last name and city of all customers from Canada, sorted by last name then first name.
-- Expected: 102 row(s); first row: Chioma, Adeyemi, Toronto
-- ============================================================
SELECT first_name, last_name, city
FROM customers
WHERE country = 'Canada'
ORDER BY last_name, first_name;


-- ============================================================
-- Problem 3. Price band [Level 1 - Basics]
-- Which products cost between $30 and $50 (inclusive)? Most expensive first.
-- Expected: 11 row(s); first row: Portable Charger 20000mAh, 49.00
-- ============================================================
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 30 AND 50
ORDER BY unit_price DESC, product_name;


-- ============================================================
-- Problem 4. Missing emails [Level 1 - Basics]
-- How many customers have no email address?
-- Expected: 1 row(s); first row: 47
-- ============================================================
SELECT COUNT(*) AS customers_without_email
FROM customers
WHERE email IS NULL;


-- ============================================================
-- Problem 5. Distinct values [Level 1 - Basics]
-- List every distinct acquisition channel, alphabetically.
-- Expected: 6 row(s); first row: Email
-- ============================================================
SELECT DISTINCT acquisition_channel
FROM customers
ORDER BY acquisition_channel;


-- ============================================================
-- Problem 6. Pattern search [Level 1 - Basics]
-- Find products whose name contains 'Desk' (any position, case-insensitive).
-- Expected: 4 row(s); first row: 1, Ergonomic Desk Chair
-- ============================================================
SELECT product_id, product_name
FROM products
WHERE product_name ILIKE '%desk%'
ORDER BY product_id;


-- ============================================================
-- Problem 7. Margin per unit [Level 1 - Basics]
-- For each product show price, cost, profit per unit and margin % (profit / price x 100, 1 decimal). Top 5 by margin %.
-- Expected: 5 row(s); first row: Sticky Notes Pack, 9.00, 2.10, 6.90, 76.7
-- ============================================================
SELECT product_name,
       unit_price,
       unit_cost,
       unit_price - unit_cost                               AS unit_profit,
       ROUND(100 * (unit_price - unit_cost) / unit_price, 1) AS margin_pct
FROM products
ORDER BY margin_pct DESC, product_name
LIMIT 5;


-- ============================================================
-- Problem 8. Promo orders [Level 1 - Basics]
-- How many orders used any promo code, and how many used none?
-- Expected: 1 row(s); first row: 693, 2296
-- ============================================================
SELECT COUNT(promo_code)            AS with_promo,
       COUNT(*) - COUNT(promo_code) AS without_promo
FROM orders;


-- ============================================================
-- Problem 9. Label with CASE [Level 1 - Basics]
-- Label every product as 'Budget' (< $25), 'Mid' ($25 to under $75) or 'Premium' ($75+). Show name, price and label, sorted by price.
-- Expected: 30 row(s); first row: Sticky Notes Pack, 9.00, Budget
-- ============================================================
SELECT product_name,
       unit_price,
       CASE WHEN unit_price < 25 THEN 'Budget'
            WHEN unit_price < 75 THEN 'Mid'
            ELSE 'Premium' END AS price_band
FROM products
ORDER BY unit_price;


-- ============================================================
-- Problem 10. Recent sign-ups [Level 1 - Basics]
-- List customers who signed up in June 2026 (customer id, name, signup date), oldest first.
-- Expected: 1 row(s); first row: 39, Ben, Walker, 2026-06-09
-- ============================================================
SELECT customer_id, first_name, last_name, signup_date
FROM customers
WHERE signup_date >= DATE '2026-06-01'
  AND signup_date <  DATE '2026-07-01'
ORDER BY signup_date, customer_id;


-- ============================================================
-- Problem 11. Orders by status [Level 2 - Aggregation]
-- Count orders per status, biggest first.
-- Expected: 5 row(s); first row: Delivered, 2367
-- ============================================================
SELECT status, COUNT(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC, status;


-- ============================================================
-- Problem 12. Customers per country [Level 2 - Aggregation]
-- Which countries have at least 40 customers? Show the count.
-- Expected: 9 row(s); first row: United States, 265
-- ============================================================
SELECT country, COUNT(*) AS customers
FROM customers
GROUP BY country
HAVING COUNT(*) >= 40
ORDER BY customers DESC;


-- ============================================================
-- Problem 13. Net sales total [Level 2 - Aggregation]
-- What is the total net sales (Delivered orders only), rounded to 2 decimals?
-- Expected: 1 row(s); first row: 341391.85
-- ============================================================
SELECT ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_sales
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status = 'Delivered';


-- ============================================================
-- Problem 14. Monthly orders [Level 2 - Aggregation]
-- Number of orders per month in 2025 (all statuses).
-- Expected: 12 row(s); first row: 2025-01-01, 152
-- ============================================================
SELECT DATE_TRUNC('month', order_date)::date AS month,
       COUNT(*) AS orders
FROM orders
WHERE order_date >= DATE '2025-01-01'
  AND order_date <  DATE '2026-01-01'
GROUP BY 1
ORDER BY 1;


-- ============================================================
-- Problem 15. Average basket [Level 2 - Aggregation]
-- Average number of items (sum of quantity) per order, for Delivered orders, 2 decimals.
-- Expected: 1 row(s); first row: 3.01
-- ============================================================
SELECT ROUND(AVG(units), 2) AS avg_units_per_order
FROM (
  SELECT oi.order_id, SUM(oi.quantity) AS units
  FROM order_items oi
  JOIN orders o ON o.order_id = oi.order_id
  WHERE o.status = 'Delivered'
  GROUP BY oi.order_id
) t;


-- ============================================================
-- Problem 16. Unique buyers [Level 2 - Aggregation]
-- How many different customers placed at least one order in 2025, and how many in the first half of 2026?
-- Expected: 1 row(s); first row: 430, 403
-- ============================================================
SELECT COUNT(DISTINCT customer_id) FILTER (
         WHERE order_date >= DATE '2025-01-01' AND order_date < DATE '2026-01-01') AS buyers_2025,
       COUNT(DISTINCT customer_id) FILTER (
         WHERE order_date >= DATE '2026-01-01' AND order_date < DATE '2026-07-01') AS buyers_h1_2026
FROM orders;


-- ============================================================
-- Problem 17. Cancellation rate [Level 2 - Aggregation]
-- Cancelled + Returned share of orders (%) by payment method, 1 decimal, highest first.
-- Expected: 4 row(s); first row: Bank Transfer, 230, 13.0
-- ============================================================
SELECT payment_method,
       COUNT(*) AS orders,
       ROUND(100.0 * SUM(CASE WHEN status IN ('Cancelled', 'Returned') THEN 1 ELSE 0 END) / COUNT(*), 1) AS bad_pct
FROM orders
GROUP BY payment_method
ORDER BY bad_pct DESC;


-- ============================================================
-- Problem 18. Promo performance [Level 2 - Aggregation]
-- For each promo code (ignore no-promo orders): number of orders and average shipping fee (2 decimals).
-- Expected: 4 row(s); first row: FREESHIP, 302, 0.00
-- ============================================================
SELECT promo_code,
       COUNT(*) AS orders,
       ROUND(AVG(shipping_fee), 2) AS avg_shipping_fee
FROM orders
WHERE promo_code IS NOT NULL
GROUP BY promo_code
ORDER BY orders DESC;


-- ============================================================
-- Problem 19. Shipping speed [Level 2 - Aggregation]
-- Average days from order to shipment, by country of the customer, for shipped/delivered orders (1 decimal). Slowest first.
-- Expected: 9 row(s); first row: Germany, 3.8, 188
-- ============================================================
SELECT c.country,
       ROUND(AVG(o.ship_date - o.order_date), 1) AS avg_days_to_ship,
       COUNT(*) AS orders
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status IN ('Shipped', 'Delivered')
  AND o.ship_date IS NOT NULL
GROUP BY c.country
ORDER BY avg_days_to_ship DESC, c.country;


-- ============================================================
-- Problem 20. Weekday pattern [Level 2 - Aggregation]
-- Delivered orders and their net sales by day of the week (Monday first).
-- Expected: 7 row(s); first row: 1, Monday, 329, 50412.85
-- ============================================================
SELECT EXTRACT(ISODOW FROM o.order_date)  AS dow_num,
       TO_CHAR(o.order_date, 'FMDay')       AS weekday,
       COUNT(DISTINCT o.order_id)           AS orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2)               AS net_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY 1, 2
ORDER BY 1;


-- ============================================================
-- Problem 21. Sales by category [Level 3 - Joins & Subqueries]
-- Net sales and units by product category, biggest sales first.
-- Expected: 6 row(s); first row: Home Office, 1649, 127507.55
-- ============================================================
SELECT p.category,
       SUM(oi.quantity)             AS units,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_sales
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY net_sales DESC;


-- ============================================================
-- Problem 22. Never ordered [Level 3 - Joins & Subqueries]
-- How many customers have never placed an order? List the first 10 by customer_id.
-- Expected: 10 row(s); first row: 2, Sara, Evans, 2025-09-12
-- ============================================================
SELECT c.customer_id, c.first_name, c.last_name, c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id
LIMIT 10;


-- ============================================================
-- Problem 23. Product never sold [Level 3 - Joins & Subqueries]
-- Which product has never appeared in any order?
-- Expected: 1 row(s); first row: 30, Travel Desk Kit, 2026-06-20
-- ============================================================
SELECT p.product_id, p.product_name, p.launch_date
FROM products p
WHERE NOT EXISTS (
  SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
);


-- ============================================================
-- Problem 24. Employee and manager [Level 3 - Joins & Subqueries]
-- List each employee with their manager's name (the CEO shows NULL).
-- Expected: 15 row(s); first row: Hannah Cole, CEO, NULL
-- ============================================================
SELECT e.full_name AS employee,
       e.job_title,
       m.full_name AS manager
FROM employees e
LEFT JOIN employees m ON m.employee_id = e.manager_id
ORDER BY e.employee_id;


-- ============================================================
-- Problem 25. Earns more than manager [Level 3 - Joins & Subqueries]
-- Which employees earn more than their own manager?
-- Expected: 1 row(s); first row: Sophie Martin, 126000, Aditi Rao, 124000
-- ============================================================
SELECT e.full_name AS employee, e.salary,
       m.full_name AS manager,  m.salary AS manager_salary
FROM employees e
JOIN employees m ON m.employee_id = e.manager_id
WHERE e.salary > m.salary;


-- ============================================================
-- Problem 26. Above-average products [Level 3 - Joins & Subqueries]
-- Which products have a list price above the average list price of their own category?
-- Expected: 11 row(s); first row: Electronics, Wireless Earbuds, 79.00
-- ============================================================
SELECT p.category, p.product_name, p.unit_price
FROM products p
WHERE p.unit_price > (
  SELECT AVG(p2.unit_price) FROM products p2 WHERE p2.category = p.category
)
ORDER BY p.category, p.unit_price DESC;


-- ============================================================
-- Problem 27. Country revenue [Level 3 - Joins & Subqueries]
-- Top 5 countries by net sales, with number of buying customers.
-- Expected: 5 row(s); first row: United States, 152, 105620.85
-- ============================================================
SELECT c.country,
       COUNT(DISTINCT c.customer_id) AS buyers,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2)  AS net_sales
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.country
ORDER BY net_sales DESC
LIMIT 5;


-- ============================================================
-- Problem 28. Bought A not B [Level 3 - Joins & Subqueries]
-- Which customers bought a 'Yoga Mat' but never a 'Foam Roller' (any status except Cancelled)? Count them.
-- Expected: 1 row(s); first row: 85
-- ============================================================
SELECT COUNT(*) AS customers
FROM customers c
WHERE EXISTS (
        SELECT 1 FROM orders o
        JOIN order_items oi ON oi.order_id = o.order_id
        JOIN products p     ON p.product_id = oi.product_id
        WHERE o.customer_id = c.customer_id AND o.status <> 'Cancelled' AND p.product_name = 'Yoga Mat')
  AND NOT EXISTS (
        SELECT 1 FROM orders o
        JOIN order_items oi ON oi.order_id = o.order_id
        JOIN products p     ON p.product_id = oi.product_id
        WHERE o.customer_id = c.customer_id AND o.status <> 'Cancelled' AND p.product_name = 'Foam Roller');


-- ============================================================
-- Problem 29. Gross profit by category [Level 3 - Joins & Subqueries]
-- Gross profit (net sales minus quantity x unit_cost) and margin % by category, Delivered only.
-- Expected: 6 row(s); first row: Stationery, 19282.55, 13257.65, 68.8
-- ============================================================
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_sales,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) - oi.quantity * p.unit_cost), 2) AS gross_profit,
       ROUND(100 * SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) - oi.quantity * p.unit_cost) / SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 1) AS margin_pct
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY margin_pct DESC;


-- ============================================================
-- Problem 30. Basket pairs [Level 3 - Joins & Subqueries]
-- Which two products are most often bought in the same order (counting orders of any status)? Top 5 pairs.
-- Expected: 5 row(s); first row: Monitor Light Bar, Resistance Bands Set, 23
-- ============================================================
SELECT p1.product_name AS product_a,
       p2.product_name AS product_b,
       COUNT(*)        AS orders_together
FROM order_items a
JOIN order_items b ON b.order_id = a.order_id AND a.product_id < b.product_id
JOIN products p1   ON p1.product_id = a.product_id
JOIN products p2   ON p2.product_id = b.product_id
GROUP BY p1.product_name, p2.product_name
ORDER BY orders_together DESC, product_a, product_b
LIMIT 5;


-- ============================================================
-- Problem 31. Customer value CTE [Level 4 - CTEs & Window Functions]
-- Using a CTE, list the top 5 customers by net sales, with their country and number of delivered orders.
-- Expected: 5 row(s); first row: 96, Jack, Nguyen, United Kingdom, 58, 7442.90
-- ============================================================
WITH order_value AS (
  SELECT o.order_id, o.customer_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS value
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY o.order_id, o.customer_id
)
SELECT c.customer_id, c.first_name, c.last_name, c.country,
       COUNT(*)              AS orders,
       ROUND(SUM(v.value), 2) AS net_sales
FROM order_value v
JOIN customers c ON c.customer_id = v.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.country
ORDER BY net_sales DESC
LIMIT 5;


-- ============================================================
-- Problem 32. Running total [Level 4 - CTEs & Window Functions]
-- Monthly net sales for 2025 with a running (cumulative) total.
-- Expected: 12 row(s); first row: 2025-01-01, 18924.40, 18924.40
-- ============================================================
WITH m AS (
  SELECT DATE_TRUNC('month', o.order_date)::date AS month, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
    AND o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2026-01-01'
  GROUP BY 1
)
SELECT month,
       ROUND(sales, 2)                         AS net_sales,
       ROUND(SUM(sales) OVER (ORDER BY month), 2) AS running_total
FROM m
ORDER BY month;


-- ============================================================
-- Problem 33. Month-over-month [Level 4 - CTEs & Window Functions]
-- For every month in the data: net sales and % change vs the previous month (1 decimal).
-- Expected: 18 row(s); first row: 2025-01-01, 18924.40, NULL
-- ============================================================
WITH m AS (
  SELECT DATE_TRUNC('month', o.order_date)::date AS month, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY 1
)
SELECT month,
       ROUND(sales, 2) AS net_sales,
       ROUND(100 * (sales - LAG(sales) OVER (ORDER BY month)) / LAG(sales) OVER (ORDER BY month), 1) AS mom_pct
FROM m
ORDER BY month;


-- ============================================================
-- Problem 34. Best product per category [Level 4 - CTEs & Window Functions]
-- The single best-selling product (by net sales) in each category.
-- Expected: 6 row(s); first row: Home Office, Ergonomic Desk Chair, 48818.70
-- ============================================================
WITH prod AS (
  SELECT p.category, p.product_name, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM order_items oi
  JOIN orders o   ON o.order_id = oi.order_id
  JOIN products p ON p.product_id = oi.product_id
  WHERE o.status = 'Delivered'
  GROUP BY p.category, p.product_name
), ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY sales DESC) AS rn
  FROM prod
)
SELECT category, product_name, ROUND(sales, 2) AS net_sales
FROM ranked
WHERE rn = 1
ORDER BY net_sales DESC;


-- ============================================================
-- Problem 35. Top 3 per country [Level 4 - CTEs & Window Functions]
-- For the United States and the United Kingdom, the top 3 customers by net sales in each country (ties share a rank).
-- Expected: 6 row(s); first row: United Kingdom, Jack Nguyen, 7442.90, 1
-- ============================================================
WITH cust AS (
  SELECT c.country, c.customer_id, c.first_name || ' ' || c.last_name AS customer, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM customers c
  JOIN orders o       ON o.customer_id = c.customer_id
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered' AND c.country IN ('United States', 'United Kingdom')
  GROUP BY c.country, c.customer_id, customer
)
SELECT country, customer, ROUND(sales, 2) AS net_sales, rnk
FROM (SELECT *, DENSE_RANK() OVER (PARTITION BY country ORDER BY sales DESC) AS rnk FROM cust) r
WHERE rnk <= 3
ORDER BY country, rnk, customer;


-- ============================================================
-- Problem 36. Share of total [Level 4 - CTEs & Window Functions]
-- Each category's share (%) of total net sales, 1 decimal.
-- Expected: 6 row(s); first row: Home Office, 127507.55, 37.3
-- ============================================================
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS net_sales,
       ROUND(100 * SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) / SUM(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))) OVER (), 1) AS share_pct
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY share_pct DESC, net_sales DESC, p.category;


-- ============================================================
-- Problem 37. 7-day moving average [Level 4 - CTEs & Window Functions]
-- Daily delivered orders in March 2026 with a 7-day moving average (2 decimals).
-- Expected: 31 row(s); first row: 2026-03-01, 7, 5.29
-- ============================================================
WITH days AS (
  SELECT d::date AS day
  FROM generate_series(DATE '2026-02-23', DATE '2026-03-31', INTERVAL '1 day') AS d
), daily AS (
  SELECT d.day, COUNT(o.order_id) AS orders
  FROM days d
  LEFT JOIN orders o ON o.order_date = d.day AND o.status = 'Delivered'
  GROUP BY d.day
), calc AS (
  SELECT day, orders,
         ROUND(AVG(orders) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS moving_avg_7d
  FROM daily
)
SELECT day, orders, moving_avg_7d
FROM calc
WHERE day >= DATE '2026-03-01'
ORDER BY day;


-- ============================================================
-- Problem 38. Remove duplicates [Level 4 - CTEs & Window Functions]
-- Some people signed up twice with the same email in different letter case. Find each duplicate group and keep the earliest account.
-- Expected: 8 row(s); first row: 12, daniel.adeyemi12@example.com, 2025-03-04, keep
-- ============================================================
WITH ranked AS (
  SELECT customer_id, email, signup_date,
         ROW_NUMBER() OVER (PARTITION BY LOWER(email) ORDER BY signup_date, customer_id) AS rn,
         COUNT(*)     OVER (PARTITION BY LOWER(email))                                  AS copies
  FROM customers
  WHERE email IS NOT NULL
)
SELECT customer_id, email, signup_date,
       CASE WHEN rn = 1 THEN 'keep' ELSE 'duplicate' END AS action
FROM ranked
WHERE copies > 1
ORDER BY LOWER(email), rn;


-- ============================================================
-- Problem 39. Order sequence [Level 4 - CTEs & Window Functions]
-- For customer 7, number their orders 1, 2, 3... by date and show days since their previous order.
-- Expected: 7 row(s); first row: 1061, 2025-08-26, Delivered, 1, NULL
-- ============================================================
SELECT order_id, order_date, status,
       ROW_NUMBER() OVER (ORDER BY order_date, order_id)            AS order_number,
       order_date - LAG(order_date) OVER (ORDER BY order_date, order_id) AS days_since_previous
FROM orders
WHERE customer_id = 7
ORDER BY order_date, order_id;


-- ============================================================
-- Problem 40. Spend quartiles [Level 4 - CTEs & Window Functions]
-- Split buying customers into 4 equal groups (quartiles) by lifetime net sales. Show each quartile's customers, min, max and average spend.
-- Expected: 4 row(s); first row: 1, 129, 884.55, 7442.90, 1712.90
-- ============================================================
WITH spend AS (
  SELECT o.customer_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY o.customer_id
), q AS (
  SELECT *, NTILE(4) OVER (ORDER BY sales DESC, customer_id) AS quartile FROM spend
)
SELECT quartile,
       COUNT(*)              AS customers,
       ROUND(MIN(sales), 2)  AS min_spend,
       ROUND(MAX(sales), 2)  AS max_spend,
       ROUND(AVG(sales), 2)  AS avg_spend
FROM q
GROUP BY quartile
ORDER BY quartile;


-- ============================================================
-- Problem 41. Second highest salary [Level 5 - Interview Case Studies]
-- Return the second highest distinct salary in the company. It must return NULL if there is none.
-- Expected: 1 row(s); first row: 126000
-- ============================================================
SELECT (
  SELECT DISTINCT salary
  FROM employees
  ORDER BY salary DESC
  OFFSET 1 LIMIT 1
) AS second_highest_salary;


-- ============================================================
-- Problem 42. Median order value [Level 5 - Interview Case Studies]
-- What are the mean, median and 90th percentile of delivered order value?
-- Expected: 1 row(s); first row: 144.23, 102.00, 313.80
-- ============================================================
WITH ov AS (
  SELECT o.order_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS value
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY o.order_id
)
SELECT ROUND(AVG(value)::numeric, 2) AS mean_value,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_value,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p90_value
FROM ov;


-- ============================================================
-- Problem 43. Monthly cohort retention [Level 5 - Interview Case Studies]
-- Group buying customers by the month of their FIRST delivered order (cohort). For each 2025 cohort show size and how many bought again 1, 2 and 3 months later.
-- Expected: 12 row(s); first row: 2025-01-01, 82, 38, 31, 31
-- ============================================================
WITH firsts AS (
  SELECT customer_id, DATE_TRUNC('month', MIN(order_date))::date AS cohort
  FROM orders
  WHERE status = 'Delivered'
  GROUP BY customer_id
), activity AS (
  SELECT DISTINCT o.customer_id, f.cohort,
         (EXTRACT(YEAR FROM o.order_date) - EXTRACT(YEAR FROM f.cohort)) * 12
       + (EXTRACT(MONTH FROM o.order_date) - EXTRACT(MONTH FROM f.cohort)) AS month_n
  FROM orders o
  JOIN firsts f ON f.customer_id = o.customer_id
  WHERE o.status = 'Delivered'
)
SELECT cohort,
       COUNT(DISTINCT customer_id) FILTER (WHERE month_n = 0) AS cohort_size,
       COUNT(DISTINCT customer_id) FILTER (WHERE month_n = 1) AS m1,
       COUNT(DISTINCT customer_id) FILTER (WHERE month_n = 2) AS m2,
       COUNT(DISTINCT customer_id) FILTER (WHERE month_n = 3) AS m3
FROM activity
WHERE cohort < DATE '2026-01-01'
GROUP BY cohort
ORDER BY cohort;


-- ============================================================
-- Problem 44. Repeat purchase rate [Level 5 - Interview Case Studies]
-- Of customers with at least one delivered order, what % have 2+ delivered orders? And what share of net sales do those repeat customers bring?
-- Expected: 1 row(s); first row: 514, 337, 65.6, 92.9
-- ============================================================
WITH per_cust AS (
  SELECT o.customer_id,
         COUNT(DISTINCT o.order_id) AS orders,
         SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0))          AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY o.customer_id
)
SELECT COUNT(*)                                            AS buyers,
       COUNT(*) FILTER (WHERE orders >= 2)                 AS repeat_buyers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE orders >= 2) / COUNT(*), 1) AS repeat_pct,
       ROUND(100 * SUM(sales) FILTER (WHERE orders >= 2) / SUM(sales), 1) AS repeat_sales_share_pct
FROM per_cust;


-- ============================================================
-- Problem 45. Pareto 80/20 [Level 5 - Interview Case Studies]
-- How many products make up the first 80% of net sales (sorted from best seller down)?
-- Expected: 1 row(s); first row: 16, 29
-- ============================================================
WITH prod AS (
  SELECT oi.product_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM order_items oi
  JOIN orders o ON o.order_id = oi.order_id
  WHERE o.status = 'Delivered'
  GROUP BY oi.product_id
), cum AS (
  SELECT product_id, sales,
         ROW_NUMBER() OVER (ORDER BY sales DESC, product_id) AS rn,
         SUM(sales) OVER (ORDER BY sales DESC, product_id) / SUM(sales) OVER () AS cum_share
  FROM prod
)
SELECT MIN(rn) FILTER (WHERE cum_share >= 0.80) AS products_for_80pct,
       COUNT(*)                                  AS products_sold
FROM cum;


-- ============================================================
-- Problem 46. Consecutive months (gaps & islands) [Level 5 - Interview Case Studies]
-- Find the customer(s) with the longest streak of consecutive calendar months with at least one delivered order, and the streak length.
-- Expected: 1 row(s); first row: 444, 14
-- ============================================================
WITH months AS (
  SELECT DISTINCT customer_id,
         (EXTRACT(YEAR FROM order_date) * 12 + EXTRACT(MONTH FROM order_date))::int AS month_idx
  FROM orders
  WHERE status = 'Delivered'
), grp AS (
  SELECT customer_id, month_idx,
         month_idx - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY month_idx) AS island
  FROM months
), streaks AS (
  SELECT customer_id, island, COUNT(*) AS streak_months
  FROM grp
  GROUP BY customer_id, island
)
SELECT customer_id, streak_months
FROM streaks
WHERE streak_months = (SELECT MAX(streak_months) FROM streaks)
ORDER BY customer_id;


-- ============================================================
-- Problem 47. Year-over-year [Level 5 - Interview Case Studies]
-- Compare net sales for January-June 2025 vs January-June 2026 by category, with growth %.
-- Expected: 6 row(s); first row: Fitness, 7351.70, 17689.20, 140.6
-- ============================================================
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) FILTER (WHERE o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2025-07-01'), 2) AS h1_2025,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) FILTER (WHERE o.order_date >= DATE '2026-01-01' AND o.order_date < DATE '2026-07-01'), 2) AS h1_2026,
       ROUND(100 * (SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) FILTER (WHERE o.order_date >= DATE '2026-01-01' AND o.order_date < DATE '2026-07-01'))
             / NULLIF(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) FILTER (WHERE o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2025-07-01'), 0) - 100, 1) AS growth_pct
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY growth_pct DESC;


-- ============================================================
-- Problem 48. Channel quality [Level 5 - Interview Case Studies]
-- Which acquisition channel brings the most valuable customers? For each channel: sign-ups, % who ever bought (delivered), and average net sales per sign-up.
-- Expected: 6 row(s); first row: Referral, 94, 57.4, 565.69
-- ============================================================
WITH spend AS (
  SELECT o.customer_id, SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered'
  GROUP BY o.customer_id
)
SELECT c.acquisition_channel,
       COUNT(*)                                          AS signups,
       ROUND(100.0 * COUNT(s.customer_id) / COUNT(*), 1) AS buyer_pct,
       ROUND(COALESCE(SUM(s.sales), 0) / COUNT(*), 2)    AS sales_per_signup
FROM customers c
LEFT JOIN spend s ON s.customer_id = c.customer_id
GROUP BY c.acquisition_channel
ORDER BY sales_per_signup DESC;


-- ============================================================
-- Problem 49. Churn risk list [Level 5 - Interview Case Studies]
-- List customers whose last delivered order was more than 180 days before 2026-06-30 but who had 3+ delivered orders before that (loyal customers going quiet).
-- Expected: 33 row(s); first row: 6, Ben, Martin, United Arab Emirates, 3, 2025-02-16, 499
-- ============================================================
SELECT o.customer_id,
       c.first_name, c.last_name, c.country,
       COUNT(*)                          AS delivered_orders,
       MAX(o.order_date)                 AS last_order,
       DATE '2026-06-30' - MAX(o.order_date) AS days_inactive
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY o.customer_id, c.first_name, c.last_name, c.country
HAVING COUNT(*) >= 3
   AND MAX(o.order_date) < DATE '2026-06-30' - 180
ORDER BY days_inactive DESC, o.customer_id;


-- ============================================================
-- Problem 50. Department pay summary [Level 5 - Interview Case Studies]
-- For each department: headcount, average salary, highest salary and the name of the highest-paid person.
-- Expected: 5 row(s); first row: Customer Support, 3, 55333, 74000, Leila Haddad
-- ============================================================
SELECT DISTINCT ON (department)
       department,
       COUNT(*)    OVER (PARTITION BY department)          AS headcount,
       ROUND(AVG(salary) OVER (PARTITION BY department))   AS avg_salary,
       salary                                              AS top_salary,
       full_name                                           AS top_earner
FROM employees
ORDER BY department, salary DESC, full_name;
