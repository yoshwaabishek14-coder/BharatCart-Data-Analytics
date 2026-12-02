-- BharatCart | 10_Marketing_Analysis.sql
-- LINKAGE (verified): orders.campaign_id -> marketing.campaign_id ('No Campaign' = organic/no campaign). orders.marketing_channel = acquisition channel of the ORDER;
-- customers.acquisition_channel = channel the CUSTOMER was acquired through. marketing.conversions equals the count of orders carrying that campaign_id (all statuses);
-- marketing.revenue_generated equals SUM(orders.final_amount) of those orders (all statuses, incl. tax). So campaign revenue is GROSS order value, not delivered revenue.
-- LIMITATION: impressions, clicks, campaign_cost and roi come from the dataset generator's funnel model and cannot be re-derived from other tables.
USE bharatcart;

-- M1. Campaign reconciliation: does marketing.conversions match orders? (expect 0 mismatches)
SELECT COUNT(*) AS campaigns, SUM(m.conversions <> IFNULL(x.orders, 0)) AS conversion_mismatches, SUM(ABS(m.revenue_generated - IFNULL(x.gross, 0)) > 1) AS revenue_mismatches
FROM marketing m LEFT JOIN (SELECT campaign_id, COUNT(*) AS orders, SUM(final_amount) AS gross FROM orders GROUP BY campaign_id) x ON x.campaign_id = m.campaign_id;

-- M2. Share of orders that came through a campaign vs no campaign (delivered revenue)
SELECT CASE WHEN o.campaign_id = 'No Campaign' THEN 'No campaign' ELSE 'Campaign order' END AS order_type, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS delivered_revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY order_type;

-- M3. Channel performance (campaign table): campaigns, spend, attributed gross revenue, ROI = (revenue - cost) / cost
SELECT channel, COUNT(*) AS campaigns, ROUND(SUM(campaign_cost), 2) AS cost, ROUND(SUM(revenue_generated), 2) AS gross_revenue, SUM(conversions) AS conversions,
       ROUND((SUM(revenue_generated) - SUM(campaign_cost)) / SUM(campaign_cost), 2) AS roi_ratio, ROUND(SUM(campaign_cost) / SUM(conversions), 2) AS cost_per_conversion
FROM marketing GROUP BY channel ORDER BY roi_ratio DESC;

-- M4. Funnel by channel: click-through rate and click-to-order conversion (conversions / clicks)
SELECT channel, SUM(impressions) AS impressions, SUM(clicks) AS clicks, SUM(conversions) AS conversions,
       ROUND(100 * SUM(clicks) / SUM(impressions), 2) AS ctr_pct, ROUND(100 * SUM(conversions) / SUM(clicks), 2) AS click_to_order_pct
FROM marketing GROUP BY channel ORDER BY click_to_order_pct DESC;

-- M5. Top 10 campaigns by ROI
SELECT campaign_id, campaign_name, channel, campaign_type, ROUND(campaign_cost, 2) AS cost, ROUND(revenue_generated, 2) AS gross_revenue, roi
FROM marketing ORDER BY roi DESC LIMIT 10;

-- M6. Orders and delivered revenue by order marketing_channel (all orders, campaign or not)
SELECT o.marketing_channel, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(oi.item_revenue), 2) AS delivered_revenue
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.order_status = 'Delivered' GROUP BY o.marketing_channel ORDER BY delivered_revenue DESC;

-- M7. Customer acquisition: customers by acquisition channel and their delivered revenue per customer
SELECT c.acquisition_channel, COUNT(DISTINCT c.customer_id) AS customers, ROUND(SUM(oi.item_revenue), 2) AS delivered_revenue, ROUND(SUM(oi.item_revenue) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.order_status = 'Delivered' LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.acquisition_channel ORDER BY delivered_revenue DESC;

-- M8. Campaign type effectiveness
SELECT campaign_type, COUNT(*) AS campaigns, ROUND(AVG(roi), 2) AS avg_roi, SUM(conversions) AS conversions FROM marketing GROUP BY campaign_type ORDER BY avg_roi DESC;
