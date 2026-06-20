-- =====================================================================
-- Northwind Outfitters | RFM segmentation & cohort retention (SQL)
-- =====================================================================

-- S1. RFM base table: recency, frequency, monetary per customer
WITH snap AS (SELECT MAX(order_date) + INTERVAL '1 day' AS snapshot FROM sales_orders),
rfm AS (
    SELECT customer_id,
           (SELECT snapshot FROM snap) - MAX(order_date) AS recency_days,
           COUNT(*)        AS frequency,
           SUM(revenue)    AS monetary
    FROM sales_orders GROUP BY customer_id
),
scored AS (
    SELECT *,
        6 - NTILE(5) OVER (ORDER BY recency_days)  AS r,  -- lower recency = better = higher score
        NTILE(5) OVER (ORDER BY frequency)          AS f,
        NTILE(5) OVER (ORDER BY monetary)           AS m
    FROM rfm
)
SELECT
    CASE
        WHEN r>=4 AND f>=4 THEN 'Champions'
        WHEN r>=3 AND f>=3 THEN 'Loyal'
        WHEN r>=4 AND f<=2 THEN 'New / Promising'
        WHEN r<=2 AND f>=4 THEN 'At Risk (high value)'
        WHEN r<=2 AND f<=2 THEN 'Hibernating'
        ELSE 'Needs Attention'
    END                                  AS segment,
    COUNT(*)                             AS customers,
    ROUND(SUM(monetary),0)               AS revenue,
    ROUND(AVG(monetary),0)               AS avg_customer_value,
    ROUND(100*SUM(monetary)/SUM(SUM(monetary)) OVER (),1) AS revenue_share_pct
FROM scored
GROUP BY 1 ORDER BY revenue DESC;

-- S2. Monthly acquisition cohorts: cohort size and retention by month index
WITH firsts AS (
    SELECT customer_id, DATE_TRUNC('month', MIN(order_date)) AS cohort
    FROM sales_orders GROUP BY customer_id
),
activity AS (
    SELECT s.customer_id, f.cohort,
           (EXTRACT(YEAR  FROM s.order_date)-EXTRACT(YEAR  FROM f.cohort))*12
         + (EXTRACT(MONTH FROM s.order_date)-EXTRACT(MONTH FROM f.cohort)) AS month_index
    FROM sales_orders s JOIN firsts f USING (customer_id)
)
SELECT cohort, month_index, COUNT(DISTINCT customer_id) AS active_customers
FROM activity
GROUP BY cohort, month_index
ORDER BY cohort, month_index;

-- S3. At-risk revenue: high-value customers who have lapsed (recency > 90 days)
WITH last_order AS (
    SELECT customer_id, MAX(order_date) AS last_dt, SUM(revenue) AS lifetime_value
    FROM sales_orders GROUP BY customer_id
)
SELECT COUNT(*) AS lapsed_high_value_customers,
       ROUND(SUM(lifetime_value),0) AS revenue_at_risk
FROM last_order
WHERE (SELECT MAX(order_date) FROM sales_orders) - last_dt > 90
  AND lifetime_value > (SELECT PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY lifetime_value)
                        FROM last_order);
