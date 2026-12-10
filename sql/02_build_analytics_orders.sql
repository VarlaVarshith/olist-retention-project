-- 02_build_analytics_orders.sql : builds ONE clean table, one row per delivered order.
-- Run the parts in order. Split into steps so each finishes quickly.
-- Assumes date columns were imported as TEXT (use the plain column instead of STR_TO_DATE if they are DATETIME).

USE olist;

-- Part 1: money per order
DROP TABLE IF EXISTS tmp_order_value;
CREATE TABLE tmp_order_value AS
SELECT order_id, SUM(price) AS items_value, SUM(freight_value) AS freight_value
FROM order_items
GROUP BY order_id;

-- Part 2: one review score per order
DROP TABLE IF EXISTS tmp_order_review;
CREATE TABLE tmp_order_review AS
SELECT order_id, ROUND(AVG(review_score), 1) AS review_score
FROM order_reviews
GROUP BY order_id;

-- Part 3: delivered orders with real dates and the real person
DROP TABLE IF EXISTS tmp_base;
CREATE TABLE tmp_base AS
SELECT o.order_id,
       c.customer_unique_id,
       STR_TO_DATE(NULLIF(o.order_purchase_timestamp,      ''), '%Y-%m-%d %H:%i:%s') AS purchase_ts,
       STR_TO_DATE(NULLIF(o.order_delivered_customer_date, ''), '%Y-%m-%d %H:%i:%s') AS delivered_ts,
       STR_TO_DATE(NULLIF(o.order_estimated_delivery_date, ''), '%Y-%m-%d %H:%i:%s') AS estimated_ts
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered';

-- Part 4: final analytics table
DROP TABLE IF EXISTS analytics_orders;
CREATE TABLE analytics_orders AS
SELECT b.order_id, b.customer_unique_id, b.purchase_ts, b.delivered_ts, b.estimated_ts,
       v.items_value, v.freight_value, r.review_score,
       DATEDIFF(b.delivered_ts, b.estimated_ts)                    AS delay_days,
       CASE WHEN b.delivered_ts > b.estimated_ts THEN 1 ELSE 0 END AS is_late,
       ROW_NUMBER() OVER (PARTITION BY b.customer_unique_id ORDER BY b.purchase_ts) AS order_number,
       COUNT(*)     OVER (PARTITION BY b.customer_unique_id)                        AS customer_total_orders
FROM tmp_base b
LEFT JOIN tmp_order_value  v ON v.order_id = b.order_id
LEFT JOIN tmp_order_review r ON r.order_id = b.order_id
WHERE b.delivered_ts IS NOT NULL;

-- Part 5: clean up helper tables
DROP TABLE tmp_order_value; DROP TABLE tmp_order_review; DROP TABLE tmp_base;

-- Check: expect 96,470 / 96,470 / 93,350
SELECT COUNT(*) AS rows_in_table, COUNT(DISTINCT order_id) AS distinct_orders, COUNT(DISTINCT customer_unique_id) AS customers FROM analytics_orders;
