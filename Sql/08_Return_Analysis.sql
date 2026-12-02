-- BharatCart | 08_Return_Analysis.sql
-- DEFINITIONS: Return records = rows in returns. Order return rate = distinct orders with >=1 return record / fulfilled orders (status Delivered or Returned).
-- Item-level analysis aggregates returns per (order_id, product_id) FIRST so that the same product appearing on two item rows of one order cannot double count.
-- DATA NOTE: 409 return rows sit on orders with status Cancelled/Failed/Processing; they are excluded from rates and flagged in validation.
USE bharatcart;

-- R1. Headline: return records, returned orders, order return rate, refund value
SELECT COUNT(*) AS return_records, COUNT(DISTINCT r.order_id) AS orders_with_a_return,
       (SELECT COUNT(*) FROM orders WHERE order_status IN ('Delivered', 'Returned')) AS fulfilled_orders,
       ROUND(100 * COUNT(DISTINCT CASE WHEN o.order_status IN ('Delivered', 'Returned') THEN r.order_id END) / (SELECT COUNT(*) FROM orders WHERE order_status IN ('Delivered', 'Returned')), 2) AS order_return_rate_pct,
       ROUND(SUM(r.refund_amount), 2) AS refund_amount
FROM returns r JOIN orders o ON o.order_id = r.order_id;

-- R2. Return reasons with share and refund value
SELECT return_reason, COUNT(*) AS return_records, ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM returns), 2) AS pct, ROUND(SUM(refund_amount), 2) AS refund_amount
FROM returns GROUP BY return_reason ORDER BY return_records DESC;

-- R3. Return status mix (how many refunds are actually completed?)
SELECT return_status, COUNT(*) AS return_records, ROUND(SUM(refund_amount), 2) AS refund_amount FROM returns GROUP BY return_status ORDER BY return_records DESC;

-- R4. Item-level return rate by category: returned (order, product) pairs / sold (order, product) pairs on fulfilled orders
SELECT p.category, COUNT(*) AS items_sold, SUM(rt.order_id IS NOT NULL) AS items_returned, ROUND(100 * SUM(rt.order_id IS NOT NULL) / COUNT(*), 2) AS return_rate_pct
FROM (SELECT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.order_status IN ('Delivered', 'Returned') GROUP BY oi.order_id, oi.product_id) s
JOIN products p ON p.product_id = s.product_id
LEFT JOIN (SELECT order_id, product_id FROM returns GROUP BY order_id, product_id) rt ON rt.order_id = s.order_id AND rt.product_id = s.product_id
GROUP BY p.category ORDER BY return_rate_pct DESC;

-- R5. Products with the highest return rate (at least 100 sold item-orders)
SELECT p.product_id, p.product_name, p.category, COUNT(*) AS items_sold, SUM(rt.order_id IS NOT NULL) AS items_returned, ROUND(100 * SUM(rt.order_id IS NOT NULL) / COUNT(*), 2) AS return_rate_pct
FROM (SELECT oi.order_id, oi.product_id FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.order_status IN ('Delivered', 'Returned') GROUP BY oi.order_id, oi.product_id) s
JOIN products p ON p.product_id = s.product_id
LEFT JOIN (SELECT order_id, product_id FROM returns GROUP BY order_id, product_id) rt ON rt.order_id = s.order_id AND rt.product_id = s.product_id
GROUP BY p.product_id, p.product_name, p.category HAVING COUNT(*) >= 100 ORDER BY return_rate_pct DESC LIMIT 10;

-- R6. Order return rate by customer segment
SELECT c.customer_segment, COUNT(*) AS fulfilled_orders, SUM(x.has_return) AS orders_with_return, ROUND(100 * SUM(x.has_return) / COUNT(*), 2) AS return_rate_pct
FROM (SELECT o.order_id, o.customer_id, (SELECT COUNT(*) FROM returns r WHERE r.order_id = o.order_id) > 0 AS has_return FROM orders o WHERE o.order_status IN ('Delivered', 'Returned')) x
JOIN customers c ON c.customer_id = x.customer_id GROUP BY c.customer_segment ORDER BY return_rate_pct DESC;

-- R7. Revenue associated with returned orders (item_revenue of orders with status Returned, and of Delivered orders that still have a return record)
SELECT 'Orders with status Returned' AS bucket, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS item_revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Returned'
UNION ALL
SELECT 'Delivered orders with >=1 return record', COUNT(DISTINCT o.order_id), ROUND(SUM(oi.item_revenue), 2)
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' AND o.order_id IN (SELECT order_id FROM returns);
