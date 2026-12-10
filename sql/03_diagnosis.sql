USE olist;

-- Q7: Do late orders get lower review scores?  (expect on-time 4.29, late 2.57)
SELECT is_late, COUNT(*) AS orders, ROUND(AVG(review_score),2) AS avg_review
FROM analytics_orders
GROUP BY is_late;

-- Q8: Repeat rate by review score of the FIRST order (ever had 2+ orders; see 04 for the corrected definition)
SELECT review_score, COUNT(*) AS first_orders, SUM(customer_total_orders > 1) AS came_back,
       ROUND(100 * AVG(customer_total_orders > 1), 2) AS repeat_pct
FROM analytics_orders
WHERE order_number = 1 AND review_score = FLOOR(review_score)
GROUP BY review_score ORDER BY review_score;

-- Q9: Repeat rate by delivery timing of the FIRST order
SELECT CASE WHEN delay_days <= -10 THEN '1. 10+ days early'
            WHEN delay_days <= -1  THEN '2. 1-9 days early'
            WHEN delay_days <= 0   THEN '3. on time (0)'
            WHEN delay_days <= 7   THEN '4. 1-7 days late'
            ELSE                        '5. 8+ days late' END AS delivery_group,
       COUNT(*) AS first_orders,
       ROUND(100 * AVG(customer_total_orders > 1), 2) AS repeat_pct,
       ROUND(AVG(review_score), 2) AS avg_review
FROM analytics_orders
WHERE order_number = 1
GROUP BY delivery_group ORDER BY delivery_group;

-- Q10: Repeat rate by year of first order (looks worse in 2018 only because of less time to come back)
SELECT YEAR(purchase_ts) AS yr, COUNT(*) AS first_orders,
       ROUND(100 * AVG(customer_total_orders > 1), 2) AS repeat_pct
FROM analytics_orders
WHERE order_number = 1
GROUP BY yr ORDER BY yr;
