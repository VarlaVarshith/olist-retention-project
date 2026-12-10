USE olist;

-- Q12: Corrected repeat rate. A "return" = an order on a LATER CALENDAR DAY than the first order.
-- (Same-day second orders are split baskets, not returns: 786 of the 2,801 "repeat" customers.)
WITH firsts AS (
    SELECT customer_unique_id, MIN(DATE(purchase_ts)) AS first_d
    FROM analytics_orders
    GROUP BY customer_unique_id
),
returns_ AS (
    SELECT a.customer_unique_id, MIN(DATE(a.purchase_ts)) AS return_d
    FROM analytics_orders a
    JOIN firsts f ON f.customer_unique_id = a.customer_unique_id
                 AND DATE(a.purchase_ts) > f.first_d
    GROUP BY a.customer_unique_id
)
SELECT COUNT(*)                                          AS customers,
       SUM(r.return_d IS NOT NULL)                       AS returned_ever,
       ROUND(100 * AVG(r.return_d IS NOT NULL), 2)       AS returned_ever_pct
FROM firsts f
LEFT JOIN returns_ r ON r.customer_unique_id = f.customer_unique_id;

-- Q13: Corrected 180-day return rate (fair window: first order on or before 2018-03-01)
WITH firsts AS (
    SELECT customer_unique_id, MIN(DATE(purchase_ts)) AS first_d
    FROM analytics_orders
    GROUP BY customer_unique_id
),
returns_ AS (
    SELECT a.customer_unique_id, MIN(DATE(a.purchase_ts)) AS return_d
    FROM analytics_orders a
    JOIN firsts f ON f.customer_unique_id = a.customer_unique_id
                 AND DATE(a.purchase_ts) > f.first_d
    GROUP BY a.customer_unique_id
)
SELECT COUNT(*)                                                                    AS customers,
       SUM(r.return_d IS NOT NULL AND DATEDIFF(r.return_d, f.first_d) <= 180)      AS returned_180d,
       ROUND(100 * AVG(r.return_d IS NOT NULL AND DATEDIFF(r.return_d, f.first_d) <= 180), 2) AS returned_180d_pct
FROM firsts f
LEFT JOIN returns_ r ON r.customer_unique_id = f.customer_unique_id
WHERE f.first_d <= '2018-03-01';
