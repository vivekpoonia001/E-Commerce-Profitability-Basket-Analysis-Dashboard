-- ============================================================
-- E-Commerce Profitability & Basket Analysis
-- Dataset: Global Superstore (Kaggle) - 51,290 rows
-- Database: PostgreSQL
-- ============================================================


-- ============================================================
-- TABLE CREATION
-- ============================================================

-- 1. Main orders table (raw data imported from CSV)
CREATE TABLE orders (
    row_id INT,
    order_id TEXT,
    order_date TEXT,
    ship_date TEXT,
    ship_mode TEXT,
    customer_id TEXT,
    customer_name TEXT,
    segment TEXT,
    city TEXT,
    state TEXT,
    country TEXT,
    postal_code TEXT,
    market TEXT,
    region TEXT,
    product_id TEXT,
    category TEXT,
    sub_category TEXT,
    product_name TEXT,
    sales NUMERIC,
    quantity INT,
    discount NUMERIC,
    profit NUMERIC,
    shipping_cost NUMERIC,
    order_priority TEXT
);

-- Data imported via:
-- \copy orders FROM 'Global_Superstore2_CLEAN.csv' WITH (FORMAT csv, HEADER, DELIMITER ',', ENCODING 'UTF8');


-- 2. Customers table (deduplicated from orders)
CREATE TABLE customers AS
SELECT DISTINCT customer_id, customer_name, segment
FROM orders;

-- Result: 10,768 unique customers


-- 3. Products table (deduplicated from orders, fixed for inconsistent product_name variants)
CREATE TABLE products AS
SELECT DISTINCT ON (product_id)
    product_id, category, sub_category, product_name
FROM orders
ORDER BY product_id;

-- Result: 1,590 unique products


-- ============================================================
-- ANALYSIS QUERIES
-- ============================================================

-- Query 1: Top 3 revenue-driving sub-categories by profit
-- (CTE + Window Function + JOIN)
WITH profit_by_subcategory AS (
    SELECT p.sub_category, SUM(o.profit) AS total_profit
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    GROUP BY p.sub_category
),
ranked AS (
    SELECT sub_category, total_profit,
           RANK() OVER (ORDER BY total_profit DESC) AS rnk,
           SUM(total_profit) OVER () AS grand_total_profit
    FROM profit_by_subcategory
)
SELECT sub_category, total_profit,
       ROUND(100.0 * total_profit / grand_total_profit, 1) AS pct_of_total
FROM ranked
WHERE rnk <= 3;

-- Result:
-- Copiers   | 273,505.16 | 17.0%
-- Phones    | 233,707.23 | 14.5%
-- Bookcases | 175,773.90 | 10.9%
-- Combined: 42.4% of total profit


-- Query 2: Profit and order count by customer segment
-- (JOIN + aggregation)
SELECT c.segment,
       COUNT(o.order_id) AS total_orders,
       SUM(o.profit) AS total_profit,
       ROUND(AVG(o.profit), 2) AS avg_profit_per_order
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_profit DESC;

-- Result:
-- Consumer    | 26,518 orders | $749,239.78 | $28.25 avg
-- Corporate   | 15,429 orders | $441,208.33 | $28.60 avg
-- Home Office |  9,343 orders | $277,009.18 | $29.65 avg


-- Query 3: Full category / sub-category performance breakdown
-- (JOIN + aggregation, powers the drill-down table/matrix)
SELECT p.category, p.sub_category,
       SUM(o.sales) AS total_sales,
       SUM(o.profit) AS total_profit,
       COUNT(o.order_id) AS total_orders
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category, p.sub_category
ORDER BY total_profit DESC;

-- Key finding: "Tables" sub-category has NEGATIVE profit (-$72,115.40)
-- despite $836,081.88 in sales - the only loss-making sub-category,
-- likely due to heavy discounting on high-ticket furniture items.


-- Query 4: Top 10 customers by total profit
-- (JOIN + window function)
SELECT c.customer_name, c.segment,
       SUM(o.profit) AS total_profit,
       RANK() OVER (ORDER BY SUM(o.profit) DESC) AS profit_rank
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name, c.segment
ORDER BY total_profit DESC
LIMIT 10;

-- Top result: Tamara Chand (Corporate) - $8,672.90 profit
