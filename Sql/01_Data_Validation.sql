-- =====================================================================
-- BharatCart | 01_Data_Validation.sql
-- Purpose: prove the loaded MySQL tables are complete and consistent
-- BEFORE any analysis. Compatible with MySQL 5.5+ (no CTEs/window functions).
-- Run after 00_Add_Indexes.sql.
-- =====================================================================
USE bharatcart;

-- V1. Row counts (expected: 25000 / 100000 / 254331 / 550 / 100000 / 77530 / 89681 / 12075 / 151)
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL SELECT 'shipments', COUNT(*) FROM shipments
UNION ALL SELECT 'returns', COUNT(*) FROM returns
UNION ALL SELECT 'marketing', COUNT(*) FROM marketing;

-- V2. Duplicate primary IDs (every result should be 0)
SELECT 'customers' AS tbl, COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids FROM customers
UNION ALL SELECT 'orders', COUNT(*) - COUNT(DISTINCT order_id) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) - COUNT(DISTINCT order_item_id) FROM order_items
UNION ALL SELECT 'products', COUNT(*) - COUNT(DISTINCT product_id) FROM products
UNION ALL SELECT 'payments', COUNT(*) - COUNT(DISTINCT payment_id) FROM payments
UNION ALL SELECT 'reviews', COUNT(*) - COUNT(DISTINCT review_id) FROM reviews
UNION ALL SELECT 'shipments', COUNT(*) - COUNT(DISTINCT shipment_id) FROM shipments
UNION ALL SELECT 'returns', COUNT(*) - COUNT(DISTINCT return_id) FROM returns
UNION ALL SELECT 'marketing', COUNT(*) - COUNT(DISTINCT campaign_id) FROM marketing;

-- V3. Cardinality: orders are unique per payment and per shipment (1:1), but not per review/return
SELECT 'orders with >1 payment' AS check_name, COUNT(*) AS n FROM (SELECT order_id FROM payments GROUP BY order_id HAVING COUNT(*) > 1) x
UNION ALL SELECT 'orders with >1 shipment', COUNT(*) FROM (SELECT order_id FROM shipments GROUP BY order_id HAVING COUNT(*) > 1) x
UNION ALL SELECT 'orders with >1 review row', COUNT(*) FROM (SELECT order_id FROM reviews GROUP BY order_id HAVING COUNT(*) > 1) x
UNION ALL SELECT 'orders with >1 return row', COUNT(*) FROM (SELECT order_id FROM returns GROUP BY order_id HAVING COUNT(*) > 1) x
UNION ALL SELECT 'orders with the same product on 2+ item rows', COUNT(*) FROM (SELECT order_id, product_id FROM order_items GROUP BY order_id, product_id HAVING COUNT(*) > 1) x;

-- V4. Referential integrity (orphan rows; every result should be 0)
SELECT 'orders without customer' AS check_name, COUNT(*) AS orphans FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id WHERE c.customer_id IS NULL
UNION ALL SELECT 'order_items without order', COUNT(*) FROM order_items oi LEFT JOIN orders o ON o.order_id = oi.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'order_items without product', COUNT(*) FROM order_items oi LEFT JOIN products p ON p.product_id = oi.product_id WHERE p.product_id IS NULL
UNION ALL SELECT 'orders without any item', COUNT(*) FROM orders o LEFT JOIN order_items oi ON oi.order_id = o.order_id WHERE oi.order_id IS NULL
UNION ALL SELECT 'payments without order', COUNT(*) FROM payments p LEFT JOIN orders o ON o.order_id = p.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'reviews without order', COUNT(*) FROM reviews r LEFT JOIN orders o ON o.order_id = r.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'shipments without order', COUNT(*) FROM shipments s LEFT JOIN orders o ON o.order_id = s.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'returns without order', COUNT(*) FROM returns r LEFT JOIN orders o ON o.order_id = r.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'returns without product', COUNT(*) FROM returns r LEFT JOIN products p ON p.product_id = r.product_id WHERE p.product_id IS NULL
UNION ALL SELECT 'orders with a campaign_id not in marketing', COUNT(*) FROM orders o LEFT JOIN marketing m ON m.campaign_id = o.campaign_id WHERE o.campaign_id <> 'No Campaign' AND m.campaign_id IS NULL;

-- V5. NULL / blank counts in business-critical columns
SELECT 'orders.order_date' AS col, SUM(order_date IS NULL OR order_date = '') AS missing FROM orders
UNION ALL SELECT 'orders.final_amount', SUM(final_amount IS NULL) FROM orders
UNION ALL SELECT 'order_items.item_revenue', SUM(item_revenue IS NULL) FROM order_items
UNION ALL SELECT 'customers.age', SUM(age IS NULL) FROM customers
UNION ALL SELECT 'customers.last_order_date', SUM(last_order_date IS NULL OR last_order_date = '') FROM customers
UNION ALL SELECT 'shipments.actual_delivery_date', SUM(actual_delivery_date IS NULL OR actual_delivery_date = '') FROM shipments
UNION ALL SELECT 'shipments.delivery_days', SUM(delivery_days IS NULL) FROM shipments
UNION ALL SELECT 'reviews.rating', SUM(rating IS NULL) FROM reviews;

-- V6. Invalid values: negative prices/quantities/amounts, ratings outside 1-5, bad date format
SELECT 'order_items: price<0 or qty<=0' AS check_name, COUNT(*) AS bad_rows FROM order_items WHERE unit_price < 0 OR quantity <= 0
UNION ALL SELECT 'orders: negative amounts', COUNT(*) FROM orders WHERE subtotal < 0 OR final_amount < 0
UNION ALL SELECT 'payments: negative amount_paid', COUNT(*) FROM payments WHERE amount_paid < 0
UNION ALL SELECT 'reviews: rating outside 1-5', COUNT(*) FROM reviews WHERE rating < 1 OR rating > 5
UNION ALL SELECT 'orders: order_date not YYYY-MM-DD', COUNT(*) FROM orders WHERE order_date NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL SELECT 'shipments: actual before dispatch', COUNT(*) FROM shipments WHERE actual_delivery_date <> '' AND actual_delivery_date < dispatch_date;

-- V7. Date ranges (all tables should sit inside 2023-01-01 .. 2025-12-31)
SELECT 'orders' AS tbl, MIN(order_date) AS min_date, MAX(order_date) AS max_date FROM orders
UNION ALL SELECT 'payments', MIN(payment_date), MAX(payment_date) FROM payments
UNION ALL SELECT 'reviews', MIN(review_date), MAX(review_date) FROM reviews
UNION ALL SELECT 'returns', MIN(return_date), MAX(return_date) FROM returns
UNION ALL SELECT 'customers (signup)', MIN(customer_signup_date), MAX(customer_signup_date) FROM customers;

-- V8. Allowed status values (what values actually exist?)
SELECT order_status, COUNT(*) AS orders FROM orders GROUP BY order_status ORDER BY orders DESC;
SELECT payment_status, COUNT(*) AS payments FROM payments GROUP BY payment_status ORDER BY payments DESC;
SELECT return_status, COUNT(*) AS returns_rows FROM returns GROUP BY return_status ORDER BY returns_rows DESC;

-- V9. Order-status vs payment-status consistency (do statuses make business sense?)
SELECT o.order_status, p.payment_status, COUNT(*) AS orders
FROM orders o JOIN payments p ON p.order_id = o.order_id
GROUP BY o.order_status, p.payment_status ORDER BY o.order_status, orders DESC;

-- V10. Logical anomalies worth documenting: returns recorded on orders that never reached 'Returned'/'Delivered'
SELECT o.order_status, COUNT(*) AS return_rows
FROM returns r JOIN orders o ON o.order_id = r.order_id
GROUP BY o.order_status ORDER BY return_rows DESC;

-- V11. Which orders have shipments? (cancelled orders can be shipped; failed/processing are not)
SELECT o.order_status, COUNT(*) AS orders, SUM(s.order_id IS NOT NULL) AS with_shipment
FROM orders o LEFT JOIN shipments s ON s.order_id = o.order_id
GROUP BY o.order_status;

-- V12. Customer aggregate columns vs recomputed order history (total_orders counts every status except Failed)
SELECT SUM(c.total_orders) AS customers_total_orders_col,
       (SELECT COUNT(*) FROM orders WHERE order_status <> 'Failed') AS orders_excluding_failed,
       (SELECT COUNT(*) FROM orders) AS all_orders
FROM customers c;

-- V13. REVENUE RECONCILIATION: five candidate revenue measures side by side (see Documentation/Revenue_Definition.md)
SELECT 'A. SUM(order_items.item_revenue) - all orders'            AS measure, ROUND(SUM(item_revenue), 2) AS amount_inr FROM order_items
UNION ALL SELECT 'B. SUM(orders.subtotal) - all orders',          ROUND(SUM(subtotal), 2)        FROM orders
UNION ALL SELECT 'C. SUM(orders.final_amount) - incl. tax+shipping', ROUND(SUM(final_amount), 2)  FROM orders
UNION ALL SELECT 'D. SUM(payments.amount_paid) - cash received',  ROUND(SUM(amount_paid), 2)     FROM payments
UNION ALL SELECT 'E. SUM(payments.refund_amount) - refunded',     ROUND(SUM(refund_amount), 2)   FROM payments
UNION ALL SELECT 'F. item_revenue of DELIVERED orders (SELECTED DEFINITION)', ROUND(SUM(oi.item_revenue), 2)
       FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.order_status = 'Delivered';

-- V14. Revenue tie-out: item totals must equal order subtotal, and subtotal + shipping + tax must equal final_amount (both = 0 mismatches)
SELECT COUNT(*) AS orders_where_items_do_not_equal_subtotal FROM (
  SELECT o.order_id FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
  GROUP BY o.order_id, o.subtotal HAVING ABS(SUM(oi.item_revenue) - o.subtotal) > 0.5) x;
SELECT COUNT(*) AS orders_where_final_amount_does_not_tie FROM orders WHERE ABS(subtotal + shipping_fee + tax_amount - final_amount) > 0.5;

-- V15. Revenue by order status (shows why status filtering matters)
SELECT o.order_status, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS item_revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_status ORDER BY item_revenue DESC;
