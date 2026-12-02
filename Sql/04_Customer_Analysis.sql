-- BharatCart | 04_Customer_Analysis.sql | Customer revenue is computed from orders (Delivered). The customers table's own
-- total_spend column includes all non-failed statuses, so it is used only for tiers/status labels, not for revenue.
USE bharatcart;

-- C1. Customers by state (top 15), gender and age group
SELECT state, COUNT(*) AS customers FROM customers GROUP BY state ORDER BY customers DESC LIMIT 15;
SELECT gender, COUNT(*) AS customers, ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM customers), 2) AS pct FROM customers GROUP BY gender ORDER BY customers DESC;
SELECT age_group, COUNT(*) AS customers FROM customers GROUP BY age_group ORDER BY age_group;

-- C2. Top 10 cities by customer count
SELECT city, state, COUNT(*) AS customers FROM customers GROUP BY city, state ORDER BY customers DESC LIMIT 10;

-- C3. Customer segment and loyalty tier: customers, orders, revenue, revenue per customer
SELECT c.customer_segment, COUNT(DISTINCT c.customer_id) AS customers, COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.item_revenue), 2) AS revenue, ROUND(SUM(oi.item_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.order_status = 'Delivered' LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_segment ORDER BY revenue DESC;

SELECT c.loyalty_tier, COUNT(DISTINCT c.customer_id) AS customers, ROUND(SUM(oi.item_revenue), 2) AS revenue,
       ROUND(SUM(oi.item_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.order_status = 'Delivered' LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.loyalty_tier ORDER BY revenue DESC;

-- C4. Revenue by age group and by customer state
SELECT c.age_group, ROUND(SUM(oi.item_revenue), 2) AS revenue, COUNT(DISTINCT c.customer_id) AS buying_customers
FROM customers c JOIN orders o ON o.customer_id = c.customer_id AND o.order_status = 'Delivered' JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.age_group ORDER BY revenue DESC;

-- C5. Customer status mix (Active / At Risk / Churned / Never Purchased, as defined in the source dataset)
SELECT customer_status, COUNT(*) AS customers, ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM customers), 2) AS pct FROM customers GROUP BY customer_status ORDER BY customers DESC;

-- C6. Repeat customers: of customers with at least 1 delivered order, how many placed 2 or more?
SELECT COUNT(*) AS customers_with_delivered_orders, SUM(n_orders >= 2) AS repeat_customers,
       ROUND(100 * SUM(n_orders >= 2) / COUNT(*), 2) AS repeat_customer_pct
FROM (SELECT customer_id, COUNT(*) AS n_orders FROM orders WHERE order_status = 'Delivered' GROUP BY customer_id) t;

-- C7. Average spend per buying customer and top 10 customers (customer lifetime revenue, delivered orders)
SELECT ROUND(AVG(rev), 2) AS avg_revenue_per_buying_customer, ROUND(MAX(rev), 2) AS max_customer_revenue, COUNT(*) AS buying_customers
FROM (SELECT o.customer_id, SUM(oi.item_revenue) AS rev FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.customer_id) t;

SELECT o.customer_id, c.customer_segment, c.loyalty_tier, c.state, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered' GROUP BY o.customer_id, c.customer_segment, c.loyalty_tier, c.state ORDER BY revenue DESC LIMIT 10;

-- C8. Customer revenue concentration: share of revenue from the top 10 percent of buying customers
SELECT ROUND(100 * SUM(CASE WHEN rnk <= CEIL(0.1 * total_cust) THEN rev ELSE 0 END) / SUM(rev), 2) AS top10pct_customers_revenue_share_pct
FROM (SELECT a.customer_id, a.rev, (SELECT COUNT(*) FROM (SELECT customer_id, SUM(oi.item_revenue) rev FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY customer_id) b WHERE b.rev > a.rev) + 1 AS rnk,
             (SELECT COUNT(DISTINCT customer_id) FROM orders WHERE order_status = 'Delivered') AS total_cust
      FROM (SELECT o.customer_id, SUM(oi.item_revenue) AS rev FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.customer_id) a) z;
