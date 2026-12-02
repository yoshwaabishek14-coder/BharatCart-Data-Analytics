-- =====================================================================
-- BharatCart | 11_Advanced_Analysis.sql
-- REQUIRES MySQL 8.0+ (CTEs and window functions). Check with: SELECT VERSION();
-- If your local MySQL is older than 8.0 these will not run; files 01-10 and
-- 12 do not need MySQL 8 features. Tested on MariaDB 10.11 (same window/CTE syntax).
-- =====================================================================
USE bharatcart;

-- A1. Month-over-month revenue growth (LAG window function). Business question: which months grew or fell fastest?
WITH monthly AS (
  SELECT LEFT(o.order_date, 7) AS order_month, SUM(oi.item_revenue) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'Delivered' GROUP BY LEFT(o.order_date, 7))
SELECT order_month, ROUND(revenue, 2) AS revenue, ROUND(LAG(revenue) OVER (ORDER BY order_month), 2) AS prev_month_revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month)) / LAG(revenue) OVER (ORDER BY order_month), 2) AS mom_growth_pct
FROM monthly ORDER BY order_month;

-- A2. Running (cumulative) revenue by month. Business question: how quickly did cumulative revenue build up?
WITH monthly AS (
  SELECT LEFT(o.order_date, 7) AS order_month, SUM(oi.item_revenue) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY LEFT(o.order_date, 7))
SELECT order_month, ROUND(revenue, 2) AS revenue, ROUND(SUM(revenue) OVER (ORDER BY order_month), 2) AS cumulative_revenue FROM monthly ORDER BY order_month;

-- A3. Top 3 products inside every category (RANK per partition). Business question: which products lead each category?
WITH prod AS (
  SELECT p.category, p.product_name, SUM(oi.item_revenue) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
  WHERE o.order_status = 'Delivered' GROUP BY p.category, p.product_id, p.product_name),
ranked AS (SELECT category, product_name, revenue, RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM prod)
SELECT category, rnk, product_name, ROUND(revenue, 2) AS revenue FROM ranked WHERE rnk <= 3 ORDER BY category, rnk;

-- A4. Customer value deciles (NTILE). Business question: how concentrated is revenue among the best customers?
WITH cust AS (
  SELECT o.customer_id, SUM(oi.item_revenue) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.customer_id),
deciles AS (SELECT customer_id, revenue, NTILE(10) OVER (ORDER BY revenue DESC) AS decile FROM cust)
SELECT decile, COUNT(*) AS customers, ROUND(SUM(revenue), 2) AS revenue, ROUND(100 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct FROM deciles GROUP BY decile ORDER BY decile;

-- A5. Category revenue share with running Pareto share (SUM OVER). Business question: how many categories produce 80% of revenue?
WITH cat AS (
  SELECT p.category, SUM(oi.item_revenue) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id WHERE o.order_status = 'Delivered' GROUP BY p.category)
SELECT category, ROUND(revenue, 2) AS revenue, ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS share_pct,
       ROUND(100 * SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER (), 2) AS cumulative_share_pct
FROM cat ORDER BY revenue DESC;

-- A6. Customer purchase gap: days between a customer's consecutive delivered orders (LAG). Business question: how often do repeat customers come back?
WITH o2 AS (
  SELECT customer_id, order_date, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_order_date
  FROM orders WHERE order_status = 'Delivered')
SELECT COUNT(*) AS repeat_purchases, ROUND(AVG(DATEDIFF(order_date, prev_order_date)), 1) AS avg_days_between_orders
FROM o2 WHERE prev_order_date IS NOT NULL;

-- A7. State league table: revenue rank vs late-delivery rank (DENSE_RANK). Business question: do top revenue states get poor delivery?
WITH rev AS (
  SELECT o.delivery_state AS state, SUM(oi.item_revenue) AS revenue FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.delivery_state),
late AS (
  SELECT o.delivery_state AS state, 100 * SUM(s.delayed_flag) / COUNT(*) AS late_pct FROM shipments s JOIN orders o ON o.order_id = s.order_id WHERE s.actual_delivery_date <> '' GROUP BY o.delivery_state)
SELECT rev.state, ROUND(rev.revenue, 2) AS revenue, DENSE_RANK() OVER (ORDER BY rev.revenue DESC) AS revenue_rank,
       ROUND(late.late_pct, 2) AS late_pct, DENSE_RANK() OVER (ORDER BY late.late_pct DESC) AS late_rank
FROM rev JOIN late ON late.state = rev.state ORDER BY revenue_rank;

-- A8. First-order vs repeat-order revenue (ROW_NUMBER). Business question: what share of revenue comes from customers' first purchase?
WITH n AS (
  SELECT o.order_id, o.customer_id, ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date, o.order_id) AS order_seq
  FROM orders o WHERE o.order_status = 'Delivered')
SELECT CASE WHEN n.order_seq = 1 THEN 'First order' ELSE 'Repeat order' END AS order_type, COUNT(*) AS orders, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM n JOIN order_items oi ON oi.order_id = n.order_id GROUP BY order_type;

-- A9. Categories with a return rate above the overall item return rate (CTE + HAVING). Business question: which categories are unusually return-heavy?
WITH sold AS (
  SELECT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.order_status IN ('Delivered', 'Returned') GROUP BY oi.order_id, oi.product_id),
flagged AS (
  SELECT p.category, (rt.order_id IS NOT NULL) AS returned
  FROM sold s JOIN products p ON p.product_id = s.product_id LEFT JOIN (SELECT order_id, product_id FROM returns GROUP BY order_id, product_id) rt ON rt.order_id = s.order_id AND rt.product_id = s.product_id)
SELECT category, COUNT(*) AS items, ROUND(100 * AVG(returned), 2) AS return_rate_pct, ROUND((SELECT 100 * AVG(returned) FROM flagged), 2) AS overall_rate_pct
FROM flagged GROUP BY category HAVING AVG(returned) > (SELECT AVG(returned) FROM flagged) ORDER BY return_rate_pct DESC;
