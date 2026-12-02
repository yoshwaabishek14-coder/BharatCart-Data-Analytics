-- BharatCart | 02_Basic_Analysis.sql | Headline numbers. REVENUE = SUM(item_revenue) of orders with order_status = 'Delivered'.
USE bharatcart;

-- B1. Business size at a glance
SELECT (SELECT COUNT(*) FROM customers) AS total_customers,
       (SELECT COUNT(*) FROM products)  AS total_products,
       (SELECT COUNT(*) FROM orders)    AS total_orders_all_statuses,
       (SELECT COUNT(*) FROM orders WHERE order_status = 'Delivered') AS delivered_orders;

-- B2. Total revenue, delivered orders and average order value (AOV = revenue / delivered orders)
SELECT ROUND(SUM(oi.item_revenue), 2) AS total_revenue,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.item_revenue) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.profit), 2) AS total_profit,
       ROUND(100 * SUM(oi.profit) / SUM(oi.item_revenue), 2) AS profit_margin_pct
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered';

-- B3. Order status distribution - how many orders are lost to cancellation, failure or return?
SELECT order_status, COUNT(*) AS orders,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM orders), 2) AS pct_of_orders
FROM orders GROUP BY order_status ORDER BY orders DESC;

-- B4. Payment method distribution (successful payments only)
SELECT payment_method, COUNT(*) AS payments, ROUND(SUM(amount_paid), 2) AS amount_paid,
       ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM payments WHERE payment_status = 'Success'), 2) AS pct_of_successful_payments
FROM payments WHERE payment_status = 'Success'
GROUP BY payment_method ORDER BY payments DESC;
