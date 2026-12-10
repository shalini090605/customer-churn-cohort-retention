-- Database: customer_churn_analysis

-- DROP DATABASE IF EXISTS customer_churn_analysis;

CREATE DATABASE customer_churn_analysis
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'English_India.1252'
    LC_CTYPE = 'English_India.1252'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;

-- =====================================================
-- OLIST DATASET - RAW TABLES
-- =====================================================

-- 1. CUSTOMERS
DROP TABLE IF EXISTS customers CASCADE;

CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

-- 2. ORDERS
DROP TABLE IF EXISTS orders CASCADE;

CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);


-- 3. ORDER ITEMS
DROP TABLE IF EXISTS order_items CASCADE;

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2)
);


-- 4. ORDER PAYMENTS
DROP TABLE IF EXISTS payments CASCADE;

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(12,2)
);


-- 5. ORDER REVIEWS
DROP TABLE IF EXISTS reviews CASCADE;

CREATE TABLE reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);


-- 6. PRODUCTS
DROP TABLE IF EXISTS products CASCADE;

CREATE TABLE products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g NUMERIC(12,2),
    product_length_cm NUMERIC(12,2),
    product_height_cm NUMERIC(12,2),
    product_width_cm NUMERIC(12,2)
);


-- 7. SELLERS
DROP TABLE IF EXISTS sellers CASCADE;

CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);


-- 8. GEOLOCATION
DROP TABLE IF EXISTS geolocation CASCADE;

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(10,6),
    geolocation_lng NUMERIC(10,6),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);


-- 9. CATEGORY TRANSLATION
DROP TABLE IF EXISTS category_translation CASCADE;

CREATE TABLE category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

-- Table row counts
SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;

-- Order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS percentage
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Purchase date range
SELECT
    MIN(order_purchase_timestamp) AS first_purchase,
    MAX(order_purchase_timestamp) AS last_purchase,
    COUNT(*) AS total_orders
FROM orders;

-- Missing purchase dates
SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS missing_purchase_dates
FROM orders;

-- Customer counts
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- Customers with multiple records
SELECT
    customer_unique_id,
    COUNT(*) AS total_records
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY total_records DESC;

-- Classify customers based on their number of delivered orders
SELECT
    c.customer_unique_id,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC;

-- Count one-time and repeat customers
SELECT
    customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        CASE
            WHEN COUNT(o.order_id) = 1 THEN 'One-time'
            ELSE 'Repeat'
        END AS customer_type
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_counts
GROUP BY customer_type;


-- Calculate repeat customer percentage
SELECT
    ROUND(2801.0 / 93358 * 100, 2) AS repeat_customer_percentage;

	-- Calculate average orders per customer
SELECT
    ROUND(AVG(total_orders), 2) AS avg_orders_per_customer
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_orders;

-- Find each customer's first purchase month
SELECT
    c.customer_unique_id,
    MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY cohort_month;

-- Count customers in each monthly cohort
SELECT
    DATE_TRUNC('month', first_purchase) AS cohort_month,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_first_purchase
GROUP BY cohort_month
ORDER BY cohort_month;

-- Calculate monthly cohort retention
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp) AS purchase_month,
    COUNT(DISTINCT c.customer_unique_id) AS active_customers
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY purchase_month
ORDER BY purchase_month;


-- Calculate monthly cohort retention

WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS first_purchase_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

cohort_size AS (
    SELECT
        first_purchase_month,
        COUNT(*) AS cohort_size
    FROM first_purchase
    GROUP BY first_purchase_month
)

SELECT
    fp.first_purchase_month,
    DATE_TRUNC('month', o.order_purchase_timestamp) AS activity_month,

    (
        EXTRACT(YEAR FROM AGE(
            DATE_TRUNC('month', o.order_purchase_timestamp),
            fp.first_purchase_month
        )) * 12
        + EXTRACT(MONTH FROM AGE(
            DATE_TRUNC('month', o.order_purchase_timestamp),
            fp.first_purchase_month
        ))
    ) AS months_since_first_purchase,

    cs.cohort_size,
    COUNT(DISTINCT fp.customer_unique_id) AS active_customers,

    ROUND(
        COUNT(DISTINCT fp.customer_unique_id) * 100.0 / cs.cohort_size,
        2
    ) AS retention_percentage

FROM first_purchase fp
JOIN customers c
    ON fp.customer_unique_id = c.customer_unique_id
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN cohort_size cs
    ON fp.first_purchase_month = cs.first_purchase_month

WHERE o.order_status = 'delivered'

GROUP BY 1, 2, 3, 4
ORDER BY 1, 2;




-- Find each customer's last delivered purchase
SELECT
    c.customer_unique_id,
    MAX(o.order_purchase_timestamp) AS last_purchase_date
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id;

-- Find the dataset's latest delivered purchase date
SELECT
    MAX(order_purchase_timestamp) AS dataset_end_date
FROM orders
WHERE order_status = 'delivered';

-- Calculate customer inactivity in days
SELECT
    c.customer_unique_id,
    MAX(o.order_purchase_timestamp) AS last_purchase_date,
    DATE '2018-08-29' - MAX(o.order_purchase_timestamp)::date AS inactive_days
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id;

-- Classify customers by inactivity
SELECT
    CASE
        WHEN inactive_days < 90 THEN 'Active'
        WHEN inactive_days <= 180 THEN 'At Risk'
        ELSE 'Churned'
    END AS customer_segment,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        DATE '2018-08-29' - MAX(o.order_purchase_timestamp)::date AS inactive_days
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_activity
GROUP BY customer_segment
ORDER BY customer_segment;

-- Calculate revenue by customer segment
SELECT
    CASE
        WHEN customer_activity.inactive_days < 90 THEN 'Active'
        WHEN customer_activity.inactive_days <= 180 THEN 'At Risk'
        ELSE 'Churned'
    END AS customer_segment,
    COUNT(DISTINCT customer_activity.customer_unique_id) AS total_customers,
    ROUND(SUM(order_revenue.customer_revenue), 2) AS total_revenue,
    ROUND(AVG(order_revenue.customer_revenue), 2) AS avg_revenue_per_customer
FROM (
    SELECT
        c.customer_unique_id,
        DATE '2018-08-29' - MAX(o.order_purchase_timestamp)::date AS inactive_days
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS customer_activity
JOIN (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS customer_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) AS order_revenue
    ON customer_activity.customer_unique_id = order_revenue.customer_unique_id
GROUP BY customer_segment
ORDER BY customer_segment;

-- Calculate days between repeat purchases
SELECT
    customer_unique_id,
    order_purchase_timestamp,
    previous_purchase,
    order_purchase_timestamp::date - previous_purchase::date AS gap_days
FROM (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS previous_purchase
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
) AS purchase_gaps
WHERE previous_purchase IS NOT NULL
ORDER BY gap_days;

-- Calculate average and median purchase gap
SELECT
    ROUND(AVG(gap_days), 2) AS average_gap_days,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY gap_days
    ) AS median_gap_days
FROM (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp::date
        - LAG(o.order_purchase_timestamp::date) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        ) AS gap_days
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
) AS purchase_gaps
WHERE gap_days IS NOT NULL;
