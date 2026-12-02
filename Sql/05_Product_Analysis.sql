-- BharatCart | 05_Product_Analysis.sql
USE bharatcart;

-- P1. Best-selling products by units (delivered orders)
SELECT p.product_id, p.product_name, p.category, SUM(oi.quantity) AS units_sold, ROUND(SUM(oi.item_revenue), 2) AS revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.product_id, p.product_name, p.category ORDER BY units_sold DESC LIMIT 10;

-- P2. Category scorecard: revenue, units, profit margin, average catalogue rating
SELECT p.category, COUNT(DISTINCT p.product_id) AS products_sold, SUM(oi.quantity) AS units, ROUND(SUM(oi.item_revenue), 2) AS revenue,
       ROUND(100 * SUM(oi.profit) / SUM(oi.item_revenue), 2) AS margin_pct, ROUND(AVG(p.rating_average), 2) AS avg_catalogue_rating
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered' GROUP BY p.category ORDER BY revenue DESC;

-- P3. Customer-review rating per product (from the reviews table; 20+ reviews required for a fair average) - lowest rated first
SELECT p.product_id, p.product_name, p.category, COUNT(*) AS reviews, ROUND(AVG(r.rating), 2) AS avg_rating
FROM reviews r JOIN products p ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name, p.category HAVING COUNT(*) >= 20 ORDER BY avg_rating ASC LIMIT 10;

-- P4. High-revenue / low-rating products: top-revenue products whose review rating is below the overall average
SELECT t.product_id, t.product_name, t.category, t.revenue, rv.reviews, rv.avg_rating
FROM (SELECT p.product_id, p.product_name, p.category, SUM(oi.item_revenue) AS revenue
      FROM orders o JOIN order_items oi ON oi.order_id = o.order_id JOIN products p ON p.product_id = oi.product_id
      WHERE o.order_status = 'Delivered' GROUP BY p.product_id, p.product_name, p.category ORDER BY revenue DESC LIMIT 50) t
JOIN (SELECT product_id, COUNT(*) AS reviews, AVG(rating) AS avg_rating FROM reviews GROUP BY product_id) rv ON rv.product_id = t.product_id
WHERE rv.avg_rating < (SELECT AVG(rating) FROM reviews) ORDER BY t.revenue DESC;

-- P5. Shipping-fee analysis: shipping fee as % of subtotal by shipping method (order level, all shipped orders)
SELECT shipping_method, COUNT(*) AS orders, ROUND(AVG(shipping_fee), 2) AS avg_shipping_fee, ROUND(100 * SUM(shipping_fee) / SUM(subtotal), 3) AS shipping_fee_pct_of_subtotal
FROM orders WHERE order_status IN ('Delivered', 'Returned') GROUP BY shipping_method ORDER BY orders DESC;

-- P6. Stock check: stock on hand versus delivered units in the dataset window (how many products have very little stock?)
SELECT p.category, SUM(p.stock_quantity) AS stock_units, MIN(p.stock_quantity) AS lowest_stock_product, COUNT(*) AS products
FROM products p GROUP BY p.category ORDER BY stock_units DESC;
