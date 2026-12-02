-- =====================================================================
-- BharatCart | 12_Create_Views.sql | Analytical views for Power BI (MySQL 5.5+ compatible)
-- JOIN-SAFETY RULES (prevents multiplied revenue):
--  * vw_order_analysis  : grain = 1 row per ORDER. shipments and payments are 1:1 with orders. Item revenue is pre-aggregated per order,
--                         and reviews/returns are pre-aggregated per order BEFORE joining, so they cannot multiply rows.
--  * vw_sales_items     : grain = 1 row per ORDER ITEM. Only 1:many table joined is order_items; no reviews/returns/payments here.
--  Revenue check queries are at the bottom of this file.
-- =====================================================================
USE bharatcart;

DROP VIEW IF EXISTS vw_sales_items;
CREATE VIEW vw_sales_items AS
SELECT oi.order_item_id, oi.order_id, o.order_date, LEFT(o.order_date, 7) AS order_month, o.order_status,
       o.customer_id, o.delivery_state, o.delivery_city, o.shipping_method, o.marketing_channel, o.campaign_id,
       oi.product_id, p.product_name, p.category, p.subcategory, TRIM(TRAILING ',' FROM p.brand) AS brand,
       oi.quantity, oi.unit_price, oi.discount_percentage AS item_discount_pct, oi.item_revenue, oi.item_cost, oi.profit,
       CASE WHEN o.order_status = 'Delivered' THEN oi.item_revenue ELSE 0 END AS delivered_revenue
FROM order_items oi JOIN orders o ON o.order_id = oi.order_id JOIN products p ON p.product_id = oi.product_id;

DROP VIEW IF EXISTS vw_order_analysis;
CREATE VIEW vw_order_analysis AS
SELECT o.order_id, o.order_date, LEFT(o.order_date, 7) AS order_month, o.order_status, o.shipping_method, o.delivery_city, o.delivery_state,
       o.marketing_channel, o.campaign_id, o.coupon_code, o.subtotal, o.shipping_fee, o.tax_amount, o.final_amount,
       c.customer_id, c.gender, c.age_group, c.customer_segment, c.loyalty_tier, c.acquisition_channel, c.state AS customer_state, c.city AS customer_city,
       it.item_revenue, it.units, it.profit,
       CASE WHEN o.order_status = 'Delivered' THEN it.item_revenue ELSE 0 END AS delivered_revenue,
       pay.payment_method, pay.payment_status, pay.amount_paid, pay.refund_amount AS payment_refund_amount,
       s.warehouse_city, s.dispatch_date, s.expected_delivery_date, s.actual_delivery_date, s.delivery_days, s.delivery_status AS delivery_speed_label,
       CASE WHEN s.order_id IS NULL OR s.actual_delivery_date = '' THEN NULL ELSE s.delayed_flag END AS late_flag,
       CASE WHEN s.order_id IS NULL OR s.actual_delivery_date = '' THEN NULL ELSE DATEDIFF(s.actual_delivery_date, s.expected_delivery_date) END AS delay_days,
       rv.review_count, rv.avg_rating, IFNULL(rt.return_records, 0) AS return_records, IFNULL(rt.refund_amount, 0) AS return_refund_amount,
       CASE WHEN rt.order_id IS NULL THEN 0 ELSE 1 END AS has_return
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN (SELECT order_id, SUM(item_revenue) AS item_revenue, SUM(quantity) AS units, SUM(profit) AS profit FROM order_items GROUP BY order_id) it ON it.order_id = o.order_id
LEFT JOIN payments pay ON pay.order_id = o.order_id
LEFT JOIN shipments s ON s.order_id = o.order_id
LEFT JOIN (SELECT order_id, COUNT(*) AS review_count, AVG(rating) AS avg_rating FROM reviews GROUP BY order_id) rv ON rv.order_id = o.order_id
LEFT JOIN (SELECT order_id, COUNT(*) AS return_records, SUM(refund_amount) AS refund_amount FROM returns GROUP BY order_id) rt ON rt.order_id = o.order_id;

DROP VIEW IF EXISTS vw_customer_analysis;
CREATE VIEW vw_customer_analysis AS
SELECT c.customer_id, c.state, c.city, c.gender, c.age_group, c.customer_segment, c.loyalty_tier, c.acquisition_channel, c.customer_status, c.customer_signup_date,
       IFNULL(d.delivered_orders, 0) AS delivered_orders, IFNULL(d.delivered_revenue, 0) AS delivered_revenue,
       CASE WHEN IFNULL(d.delivered_orders, 0) = 0 THEN 0 ELSE ROUND(d.delivered_revenue / d.delivered_orders, 2) END AS avg_order_value,
       d.last_delivered_order_date, CASE WHEN IFNULL(d.delivered_orders, 0) >= 2 THEN 1 ELSE 0 END AS repeat_customer_flag
FROM customers c
LEFT JOIN (SELECT o.customer_id, COUNT(*) AS delivered_orders, SUM(i.item_revenue) AS delivered_revenue, MAX(o.order_date) AS last_delivered_order_date
           FROM orders o JOIN (SELECT order_id, SUM(item_revenue) AS item_revenue FROM order_items GROUP BY order_id) i ON i.order_id = o.order_id
           WHERE o.order_status = 'Delivered' GROUP BY o.customer_id) d ON d.customer_id = c.customer_id;

-- ---------- REVENUE VALIDATION (all three must equal 1984905302.xx; differences must be 0) ----------
SELECT ROUND(SUM(delivered_revenue), 2) AS revenue_vw_sales_items FROM vw_sales_items;
SELECT ROUND(SUM(delivered_revenue), 2) AS revenue_vw_order_analysis, COUNT(*) AS order_rows FROM vw_order_analysis;
SELECT ROUND(SUM(delivered_revenue), 2) AS revenue_vw_customer_analysis FROM vw_customer_analysis;
SELECT ROUND((SELECT SUM(item_revenue) FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.order_status = 'Delivered'), 2) AS revenue_from_base_tables;
SELECT (SELECT COUNT(*) FROM vw_sales_items) - (SELECT COUNT(*) FROM order_items) AS item_row_difference, (SELECT COUNT(*) FROM vw_order_analysis) - (SELECT COUNT(*) FROM orders) AS order_row_difference;
