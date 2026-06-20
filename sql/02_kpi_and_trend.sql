-- =====================================================================
-- Northwind Outfitters | KPI, trend & performance queries
-- =====================================================================

-- K1. Company KPI snapshot
SELECT
    COUNT(*)                                 AS orders,
    COUNT(DISTINCT customer_id)              AS customers,
    ROUND(SUM(revenue),0)                    AS total_revenue,
    ROUND(SUM(gross_margin),0)               AS total_margin,
    ROUND(100*SUM(gross_margin)/SUM(revenue),1) AS margin_pct,
    ROUND(AVG(revenue),2)                    AS avg_order_value,
    ROUND(SUM(revenue)/COUNT(DISTINCT customer_id),2) AS revenue_per_customer,
    ROUND(COUNT(*)::numeric/COUNT(DISTINCT customer_id),2) AS orders_per_customer
FROM sales_orders;

-- K2. Monthly revenue trend with month-over-month growth
WITH m AS (
    SELECT DATE_TRUNC('month', order_date) AS month, SUM(revenue) AS revenue
    FROM sales_orders GROUP BY 1
)
SELECT month, ROUND(revenue,0) AS revenue,
       ROUND(100*(revenue/LAG(revenue) OVER (ORDER BY month) - 1),1) AS mom_growth_pct
FROM m ORDER BY month;

-- K3. Year-over-year revenue
SELECT EXTRACT(YEAR FROM order_date) AS yr, ROUND(SUM(revenue),0) AS revenue,
       ROUND(100*(SUM(revenue)/LAG(SUM(revenue)) OVER (ORDER BY EXTRACT(YEAR FROM order_date))-1),1) AS yoy_growth_pct
FROM sales_orders GROUP BY 1 ORDER BY 1;

-- K4. Channel performance (revenue, AOV, margin)
SELECT channel,
       COUNT(*)                          AS orders,
       ROUND(SUM(revenue),0)             AS revenue,
       ROUND(100*SUM(revenue)/SUM(SUM(revenue)) OVER (),1) AS revenue_share_pct,
       ROUND(AVG(revenue),0)             AS aov,
       ROUND(100*SUM(gross_margin)/SUM(revenue),1) AS margin_pct
FROM sales_orders GROUP BY channel ORDER BY revenue DESC;

-- K5. Category performance and margin
SELECT category,
       ROUND(SUM(revenue),0)            AS revenue,
       ROUND(SUM(gross_margin),0)       AS margin,
       ROUND(100*SUM(gross_margin)/SUM(revenue),1) AS margin_pct
FROM sales_orders GROUP BY category ORDER BY revenue DESC;

-- K6. Sales rep leaderboard (store + B2B only)
SELECT sales_rep,
       COUNT(*)                         AS orders,
       ROUND(SUM(revenue),0)            AS revenue,
       ROUND(AVG(revenue),0)            AS aov
FROM sales_orders WHERE sales_rep IS NOT NULL
GROUP BY sales_rep ORDER BY revenue DESC;

-- K7. Top products by revenue
SELECT category, product, ROUND(SUM(revenue),0) AS revenue, SUM(units) AS units
FROM sales_orders GROUP BY category, product ORDER BY revenue DESC LIMIT 15;
