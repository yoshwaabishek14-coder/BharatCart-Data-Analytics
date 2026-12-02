-- BharatCart | 09_Review_Analysis.sql | Unit = one review row (reviews table). Average rating = AVG(rating) over review rows.
USE bharatcart;

-- RV1. Headline: reviews, average rating, share positive/neutral/negative (review_sentiment column exists), verified share
SELECT COUNT(*) AS reviews, ROUND(AVG(rating), 3) AS avg_rating, ROUND(100 * SUM(verified_purchase = 1) / COUNT(*), 2) AS verified_pct,
       ROUND(100 * SUM(review_sentiment = 'Positive') / COUNT(*), 2) AS positive_pct, ROUND(100 * SUM(review_sentiment = 'Neutral') / COUNT(*), 2) AS neutral_pct,
       ROUND(100 * SUM(review_sentiment = 'Negative') / COUNT(*), 2) AS negative_pct
FROM reviews;

-- RV2. Rating distribution
SELECT rating, COUNT(*) AS reviews, ROUND(100 * COUNT(*) / (SELECT COUNT(*) FROM reviews), 2) AS pct FROM reviews GROUP BY rating ORDER BY rating;

-- RV3. Ratings by category (highest and lowest rated categories)
SELECT p.category, COUNT(*) AS reviews, ROUND(AVG(r.rating), 3) AS avg_rating, ROUND(100 * SUM(r.rating <= 2) / COUNT(*), 2) AS pct_1_or_2_star
FROM reviews r JOIN products p ON p.product_id = r.product_id GROUP BY p.category ORDER BY avg_rating DESC;

-- RV4. Ratings by delivery speed label (Fast / Standard / Delayed) and by late vs on-time
SELECT s.delivery_status, COUNT(*) AS reviews, ROUND(AVG(r.rating), 3) AS avg_rating FROM reviews r JOIN shipments s ON s.order_id = r.order_id GROUP BY s.delivery_status ORDER BY avg_rating DESC;

SELECT CASE WHEN s.delayed_flag = 1 THEN 'Late vs expected date' ELSE 'On time / early' END AS delivery_outcome, COUNT(*) AS reviews, ROUND(AVG(r.rating), 3) AS avg_rating
FROM reviews r JOIN shipments s ON s.order_id = r.order_id WHERE s.actual_delivery_date <> '' GROUP BY delivery_outcome;

-- RV5. Review coverage: share of delivered orders that received at least one review
SELECT COUNT(*) AS delivered_orders, SUM(EXISTS (SELECT 1 FROM reviews r WHERE r.order_id = o.order_id)) AS reviewed_orders,
       ROUND(100 * SUM(EXISTS (SELECT 1 FROM reviews r WHERE r.order_id = o.order_id)) / COUNT(*), 2) AS review_coverage_pct
FROM orders o WHERE o.order_status = 'Delivered';
