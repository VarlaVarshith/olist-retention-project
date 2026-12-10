-- 01_exploration.sql : first look at the data (run after loading the 8 tables into the 'olist' database)
USE olist;


-- Q1: how many orders in each status?
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Q2: why customer_unique_id matters
SELECT COUNT(DISTINCT customer_id)        AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS real_people
FROM customers;

-- Q3: repeat-purchase rate (delivered orders only), using a CTE
WITH orders_per_person AS (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS n_orders
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*)                                        AS customers,
       SUM(n_orders > 1)                               AS repeat_customers,
       ROUND(100 * SUM(n_orders > 1) / COUNT(*), 2)    AS repeat_pct,
       ROUND(100 * SUM(n_orders = 1) / COUNT(*), 2)    AS one_time_pct
FROM orders_per_person;

-- Q4: how many orders did repeat buyers place? (distribution)
WITH orders_per_person AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS n_orders
    FROM orders o JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT n_orders, COUNT(*) AS customers
FROM orders_per_person
GROUP BY n_orders
ORDER BY n_orders;
