-- BharatCart | 06_Delivery_Analysis.sql
-- DEFINITIONS (verified): a shipment is LATE when actual_delivery_date > expected_delivery_date (identical to delayed_flag = 1),
-- EARLY when actual < expected, ON-TIME when actual <= expected. Shipments with no actual_delivery_date (2,321 cancelled-in-transit) are excluded.
-- NOTE: shipments.delivery_status (Fast/Standard/Delayed) is a delivery-SPEED label, NOT the same as late vs expected. Use delayed_flag for lateness.
USE bharatcart;

-- D1. Delivery headline: shipments, delivered, average delivery days, late %, on-time %, early %
SELECT COUNT(*) AS total_shipments, SUM(actual_delivery_date <> '') AS delivered_shipments,
       ROUND(AVG(CASE WHEN actual_delivery_date <> '' THEN delivery_days END), 2) AS avg_delivery_days,
       ROUND(100 * SUM(delayed_flag = 1) / SUM(actual_delivery_date <> ''), 2) AS late_pct,
       ROUND(100 * SUM(actual_delivery_date <> '' AND delayed_flag = 0) / SUM(actual_delivery_date <> ''), 2) AS on_time_pct,
       ROUND(100 * SUM(actual_delivery_date < expected_delivery_date) / SUM(actual_delivery_date <> ''), 2) AS early_pct
FROM shipments;

-- D2. Delay distribution in days (positive = late, negative = early)
SELECT DATEDIFF(actual_delivery_date, expected_delivery_date) AS days_vs_expected, COUNT(*) AS shipments
FROM shipments WHERE actual_delivery_date <> '' GROUP BY DATEDIFF(actual_delivery_date, expected_delivery_date) ORDER BY days_vs_expected;

-- D3. Late-delivery rate by delivery state (min 500 shipments)
SELECT o.delivery_state, COUNT(*) AS shipments, ROUND(AVG(s.delivery_days), 2) AS avg_delivery_days,
       ROUND(100 * SUM(s.delayed_flag) / COUNT(*), 2) AS late_pct
FROM shipments s JOIN orders o ON o.order_id = s.order_id WHERE s.actual_delivery_date <> ''
GROUP BY o.delivery_state HAVING COUNT(*) >= 500 ORDER BY late_pct DESC;

-- D4. Cities with the weakest delivery performance (min 300 shipments)
SELECT o.delivery_city, COUNT(*) AS shipments, ROUND(AVG(s.delivery_days), 2) AS avg_delivery_days, ROUND(100 * SUM(s.delayed_flag) / COUNT(*), 2) AS late_pct
FROM shipments s JOIN orders o ON o.order_id = s.order_id WHERE s.actual_delivery_date <> ''
GROUP BY o.delivery_city HAVING COUNT(*) >= 300 ORDER BY late_pct DESC LIMIT 10;

-- D5. Performance by shipping method
SELECT s.shipping_method, COUNT(*) AS shipments, ROUND(AVG(s.delivery_days), 2) AS avg_delivery_days, ROUND(100 * SUM(s.delayed_flag) / COUNT(*), 2) AS late_pct
FROM shipments s WHERE s.actual_delivery_date <> '' GROUP BY s.shipping_method ORDER BY avg_delivery_days;

-- D6. Performance by warehouse city
SELECT s.warehouse_city, COUNT(*) AS shipments, ROUND(AVG(s.delivery_days), 2) AS avg_delivery_days, ROUND(100 * SUM(s.delayed_flag) / COUNT(*), 2) AS late_pct
FROM shipments s WHERE s.actual_delivery_date <> '' GROUP BY s.warehouse_city ORDER BY late_pct DESC;

-- D7. Delivery performance by product category (an order is counted under each category it contains; use for comparison only)
SELECT p.category, COUNT(DISTINCT s.order_id) AS orders, ROUND(100 * COUNT(DISTINCT CASE WHEN s.delayed_flag = 1 THEN s.order_id END) / COUNT(DISTINCT s.order_id), 2) AS late_pct
FROM shipments s JOIN order_items oi ON oi.order_id = s.order_id JOIN products p ON p.product_id = oi.product_id
WHERE s.actual_delivery_date <> '' GROUP BY p.category ORDER BY late_pct DESC;

-- D8. Delivery performance by order status (delivered vs returned orders)
SELECT o.order_status, COUNT(*) AS shipments, ROUND(AVG(s.delivery_days), 2) AS avg_delivery_days, ROUND(100 * SUM(s.delayed_flag) / COUNT(*), 2) AS late_pct
FROM shipments s JOIN orders o ON o.order_id = s.order_id WHERE s.actual_delivery_date <> '' GROUP BY o.order_status;

-- D9. Do customers who experience late deliveries tend to give lower ratings? (association only, not causation)
SELECT CASE WHEN DATEDIFF(s.actual_delivery_date, s.expected_delivery_date) <= 0 THEN '1. On time / early'
            WHEN DATEDIFF(s.actual_delivery_date, s.expected_delivery_date) <= 2 THEN '2. 1-2 days late'
            WHEN DATEDIFF(s.actual_delivery_date, s.expected_delivery_date) <= 5 THEN '3. 3-5 days late'
            ELSE '4. 6+ days late' END AS delivery_band,
       COUNT(*) AS reviews, ROUND(AVG(r.rating), 3) AS avg_rating, ROUND(100 * SUM(r.rating <= 2) / COUNT(*), 2) AS pct_ratings_1_or_2
FROM reviews r JOIN shipments s ON s.order_id = r.order_id WHERE s.actual_delivery_date <> ''
GROUP BY delivery_band ORDER BY delivery_band;
