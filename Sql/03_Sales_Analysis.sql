-- BharatCart | 03_Sales_Analysis.sql | Revenue = item_revenue on Delivered orders. order_items joins are safe (no other 1:many table joined).
USE bharatcart;

-- S1. Monthly revenue and orders - what does the sales trend and seasonality look like?
SELECT LEFT(o.order_date, 7) AS order_month, COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.item_revenue), 2) AS revenue,
       ROUND(SUM(oi.item_revenue) / COUNT(DISTINCT o.order_id), 2) AS aov
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY LEFT(o.order_date, 7) ORDER BY order_month;

-- S2. Yearly revenue and year-over-year growth (self-join, works without window functions)
SELECT y.yr, y.revenue, ROUND(100 * (y.revenue - p.revenue) / p.revenue, 2) AS yoy_growth_pct
FROM (SELECT LEFT(o.order_date, 4) AS yr, SUM(oi.item_revenue) AS revenue FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY LEFT(o.order_date, 4)) y
LEFT JOIN (SELECT LEFT(o.order_date, 4) AS yr, SUM(oi.item_revenue) AS revenue FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY LEFT(o.order_date, 4)) p
       ON p.yr = y.yr - 1
ORDER BY y.yr;

-- S3. Five highest-revenue months
SELECT LEFT(o.order_date, 7) AS order_month, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered'
GROUP BY LEFT(o.order_date, 7) ORDER BY revenue DESC LIMIT 5;

-- S4. Five lowest-revenue months
SELECT LEFT(o.order_date, 7) AS order_month, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered'
GROUP BY LEFT(o.order_date, 7) ORDER BY revenue ASC LIMIT 5;

-- S5. Revenue by category with % contribution
SELECT p.category, ROUND(SUM(oi.item_revenue), 2) AS revenue, SUM(oi.quantity) AS units,
       ROUND(100 * SUM(oi.item_revenue) / (SELECT SUM(oi2.item_revenue) FROM order_items oi2 JOIN orders o2 ON o2.order_id = oi2.order_id WHERE o2.order_status = 'Delivered'), 2) AS revenue_share_pct
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.category ORDER BY revenue DESC;

-- S6. Top 15 subcategories by revenue (with parent category)
SELECT p.category, p.subcategory, ROUND(SUM(oi.item_revenue), 2) AS revenue, SUM(oi.quantity) AS units
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.category, p.subcategory ORDER BY revenue DESC LIMIT 15;

-- S7. Top 10 products by revenue
SELECT p.product_id, p.product_name, p.category, ROUND(SUM(oi.item_revenue), 2) AS revenue, SUM(oi.quantity) AS units
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.product_id, p.product_name, p.category ORDER BY revenue DESC LIMIT 10;

-- S8. Top 10 brands by revenue (193 of 550 brand values carry a stray trailing comma in the source data, e.g. 'Chaudhry,' - removed here with TRIM TRAILING)
SELECT TRIM(TRAILING ',' FROM p.brand) AS brand, ROUND(SUM(oi.item_revenue), 2) AS revenue, SUM(oi.quantity) AS units
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY TRIM(TRAILING ',' FROM p.brand) ORDER BY revenue DESC LIMIT 10;

-- S9. Revenue by delivery state and top 10 cities (where do orders ship to?)
SELECT o.delivery_state, ROUND(SUM(oi.item_revenue), 2) AS revenue, COUNT(DISTINCT o.order_id) AS orders
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered'
GROUP BY o.delivery_state ORDER BY revenue DESC;

SELECT o.delivery_city, o.delivery_state, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered'
GROUP BY o.delivery_city, o.delivery_state ORDER BY revenue DESC LIMIT 10;

-- S10. Profit margin by category - which categories earn the most per rupee of revenue?
SELECT p.category, ROUND(SUM(oi.item_revenue), 2) AS revenue, ROUND(SUM(oi.profit), 2) AS profit,
       ROUND(100 * SUM(oi.profit) / SUM(oi.item_revenue), 2) AS margin_pct
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.category ORDER BY margin_pct DESC;

-- S11. Revenue by shipping method and by discount band
SELECT o.shipping_method, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.shipping_method ORDER BY revenue DESC;
