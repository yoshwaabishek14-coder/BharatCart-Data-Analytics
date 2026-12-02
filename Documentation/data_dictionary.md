# Data Dictionary

Column definitions come from the dataset's own `data_dictionary.csv` (`Data/raw/`). Table `customer_reviews` was loaded into MySQL as `reviews` and `marketing_campaigns` as `marketing`.

> **Cleaning changes that affect these definitions** (verified by comparing raw vs processed files): see [Data_Cleaning_Report.md](Data_Cleaning_Report.md). In particular `shipments.delivery_status` was re-labelled to Fast/Standard/Delayed/Unknown, `order_items.gross_revenue` was added, and missing values were filled in `customers.age`, `customers.preferred_device`, `orders.coupon_code`, `orders.campaign_id`, `products.rating_average`, `reviews.review_sentiment`.


## customers

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| customer_id | string | Unique customer identifier | CUST100001 | CUSTxxxxxx | No | Primary key |
| customer_signup_date | date | Date the customer registered | 2023-04-12 | 2023-01-01 to 2025-12-31 | No | Acquisition date |
| gender | string | Self-reported gender | Female | Male/Female/Other | No | Demographic |
| age | int | Customer age in years | 29 | 18-70 | Yes (~1%) | Demographic |
| age_group | string | Binned age group | 25-34 | 18-24/25-34/35-44/45-54/55+ | No | Demographic segment |
| state | string | Indian state of residence | Gujarat | 15 Indian states | No | Geography |
| city | string | Indian city of residence | Ahmedabad | 31 Indian cities | No | Geography |
| pincode_prefix | int | First 3 digits of postal PIN code (synthetic) | 382 | 100-899 | No | Geography proxy |
| customer_segment | string | Latent value segment used to drive behavior | Premium | Premium/Regular/Budget/New | No | Marketing segmentation |
| preferred_device | string | Most-used shopping device | Mobile App | Mobile App/Mobile Web/Desktop | Yes (~0.5%) | UX analytics |
| preferred_payment_method | string | Customer's usual payment method | UPI | 10 payment methods | No | Payments analytics |
| acquisition_channel | string | Marketing channel that acquired the customer | Organic Search | 10 channels | No | Marketing attribution |
| total_orders | int | Count of non-Failed orders placed (derived) | 12 | >= 0 | No | RFM - Frequency |
| total_spend | float | Sum of final_amount across non-Failed orders (derived) | 45210.50 | >= 0 | No | RFM - Monetary / CLV base |
| average_order_value | float | total_spend / total_orders (derived) | 3767.54 | >= 0 | No | Spending behavior |
| last_order_date | date | Date of most recent non-Failed order (derived) | 2025-11-02 | date or null | Yes (never purchased) | RFM - Recency |
| customer_status | string | Derived from recency of last_order_date vs 2025-12-31: Active <=90d, At Risk <=180d, Churned >180d, Never Purchased if 0 orders | Active | Active/At Risk/Churned/Never Purchased | No | Churn label |
| loyalty_tier | string | Derived from total_spend quartile among purchasers | Gold | Bronze/Silver/Gold/Platinum | No | Loyalty program tier |

## products

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| product_id | string | Unique product identifier | PROD10001 | PRODxxxxx | No | Primary key |
| product_name | string | Generated product title | Nike Premium Sneaker | free text | No | Catalog display |
| category | string | Top-level product category | Footwear | 22 categories | No | Catalog taxonomy |
| subcategory | string | Product subcategory | Sports Shoes | varies by category | No | Catalog taxonomy |
| brand | string | Synthetic brand name | Nike | ~150 brands | No | Catalog attribute |
| price | float | Listed selling price (MRP-like) | 2499.00 | > 0 | No | Pricing |
| cost_price | float | Internal cost price used for margin calc | 1499.40 | > 0, < price | No | Profitability |
| discount_range | string | Typical discount band shown for this product | 10-25% | text range | No | Merchandising |
| rating_average | float | Average product star rating | 4.2 | 1.0-5.0 | Yes (~0.8%) | Product quality signal |
| rating_count | int | Number of ratings received | 312 | >= 0 | No | Popularity proxy |
| stock_quantity | int | Units currently in stock (synthetic snapshot) | 540 | >= 0 | No | Inventory |
| product_launch_date | date | Date product was first listed | 2023-06-01 | 2023-01-01 to 2025-12-31 | No | Catalog lifecycle |
| product_type | string | Merchandising tier | Premium | Standard/Premium/Budget/Exclusive | No | Merchandising |
| return_rate_baseline | float | Underlying (hidden) probability driving return simulation for this product | 0.12 | 0.005-0.5 | No | Simulation parameter / leakage risk if used post-hoc |

## orders

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| order_id | string | Unique order identifier | ORD1000001 | ORDxxxxxxx | No | Primary key |
| customer_id | string | Customer who placed the order | CUST100001 | FK -> customers | No | Relationship |
| order_date | date | Date order was placed | 2024-11-01 | 2023-01-01 to 2025-12-31 | No | Transaction timestamp |
| order_time | string | Time of day order was placed (HH:MM:SS) | 20:14:03 | 00:00:00-23:59:59 | No | Behavioral analytics |
| order_status | string | Final status of the order | Delivered | Delivered/Cancelled/Returned/Failed/Processing | No | Order lifecycle / target variable |
| shipping_method | string | Selected shipping method | Express | 5 methods | No | Fulfillment |
| delivery_city | string | Destination city | Pune | 31 cities | No | Geography |
| delivery_state | string | Destination state | Maharashtra | 15 states | No | Geography |
| coupon_code | string | Coupon applied, if any | FEST20 | coupon list or null | Yes (~65%) | Promotions |
| discount_percentage | float | Order-level discount percentage applied | 15.0 | 0-30 | No | Pricing |
| marketing_channel | string | Channel attributed for this order | Paid Search | 10 channels | No | Marketing attribution |
| subtotal | float | Sum of item_revenue across order_items for this order (derived) | 18500.00 | >= 0 | No | Revenue base |
| shipping_fee | float | Shipping charge (waived above INR499 subtotal) | 49.00 | >= 0 | No | Revenue component |
| tax_amount | float | Approximate 5% GST on subtotal | 925.00 | >= 0 | No | Revenue component |
| final_amount | float | subtotal + shipping_fee + tax_amount (derived) | 19474.00 | >= 0 | No | Order value / revenue target |
| campaign_id | string | Marketing campaign active for this channel/date, if any | CAMP1042 | FK -> marketing_campaigns or null | Yes | Marketing attribution |

## order_items

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| order_item_id | string | Unique line-item identifier | OI10000001 | OIxxxxxxxx | No | Primary key |
| order_id | string | Parent order | ORD1000001 | FK -> orders | No | Relationship |
| product_id | string | Product purchased | PROD10001 | FK -> products | No | Relationship |
| quantity | int | Units purchased of this product in this order | 2 | 1-8 | No | Volume |
| unit_price | float | Product list price at time of purchase | 2499.00 | > 0 | No | Pricing |
| discount_percentage | float | Line-item discount percentage | 15.0 | 0-60 | No | Pricing |
| item_revenue | float | quantity * discounted unit price (derived) | 4248.30 | >= 0 | No | Revenue |
| item_cost | float | quantity * cost_price (derived) | 2998.80 | >= 0 | No | Cost |
| profit | float | item_revenue - item_cost (derived) | 1249.50 | can be negative | No | Profitability target |

## payments

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| payment_id | string | Unique payment record identifier | PAY1000001 | PAYxxxxxxx | No | Primary key |
| order_id | string | Order being paid for | ORD1000001 | FK -> orders | No | Relationship |
| payment_date | date | Date payment was processed | 2024-11-01 | 2023-01-01 to 2025-12-31 | No | Transaction timestamp |
| payment_method | string | Method used | UPI | 10 methods | No | Payments analytics |
| payment_status | string | Outcome of the payment | Success | Success/Pending/Failed/Refunded/Not Charged | No | Fraud/ops target |
| amount_paid | float | Amount actually captured | 19474.00 | >= 0 | No | Cashflow |
| transaction_fee | float | Payment-gateway fee charged to merchant | 292.11 | >= 0 | No | Cost |
| refund_amount | float | Amount refunded, if any (<= amount that could be paid) | 0.00 | >= 0 | No | Cashflow |

## shipments

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| shipment_id | string | Unique shipment identifier | SHIP1000001 | SHIPxxxxxxx | No | Primary key |
| order_id | string | Associated order | ORD1000001 | FK -> orders | No | Relationship |
| warehouse_city | string | Dispatching warehouse hub | Mumbai | 8 hub cities | No | Fulfillment |
| delivery_city | string | Destination city | Pune | 31 cities | No | Geography |
| shipping_method | string | Method used for this shipment | Express | 5 methods | No | Fulfillment |
| dispatch_date | date | Date parcel left warehouse | 2024-11-02 | 2023-01-01 to 2025-12-31 | No | Fulfillment - available pre-delivery |
| expected_delivery_date | date | SLA-promised delivery date (available at order time) | 2024-11-04 | 2023-01-01 to 2025-12-31 | No | Feature for delay-prediction (safe, no leakage) |
| actual_delivery_date | date | Date parcel was actually delivered | 2024-11-05 | date or null (cancelled-in-transit) | Yes | TARGET / leakage risk - do not use as an input feature to predict delayed_flag |
| delivery_days | float | actual_delivery_date - dispatch_date, in days | 3 | >= 0 or null | Yes | Derived from actual date - leakage risk, same caution as actual_delivery_date |
| delivery_status | string | Final shipment outcome | Delivered | Delivered/Delivered then Returned/Cancelled in Transit | No | Fulfillment outcome |
| delayed_flag | int (0/1) | 1 if actual_delivery_date > expected_delivery_date | 0 | 0/1 | No | TARGET variable for delay prediction |

## returns

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| return_id | string | Unique return record identifier | RET100001 | RETxxxxxx | No | Primary key |
| order_id | string | Order the return belongs to | ORD1000001 | FK -> orders | No | Relationship |
| customer_id | string | Customer who returned the item | CUST100001 | FK -> customers | No | Relationship |
| product_id | string | Product returned | PROD10001 | FK -> products | No | Relationship |
| return_date | date | Date return was initiated | 2024-11-10 | 2023-01-01 to 2025-12-31 | No | Transaction timestamp |
| return_reason | string | Stated reason for return | Size issue | 8 reasons | No | Return-driver analysis |
| refund_amount | float | Amount refunded for this return (<= item_revenue) | 2499.00 | >= 0 | No | Cashflow |
| return_status | string | Current status of the return | Refund Completed | Approved/Rejected/Pending/Refund Completed | No | Ops target |

## customer_reviews

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| review_id | string | Unique review identifier | REV100001 | REVxxxxxx | No | Primary key |
| order_id | string | Order the review is linked to | ORD1000001 | FK -> orders | No | Relationship |
| customer_id | string | Reviewer | CUST100001 | FK -> customers | No | Relationship |
| product_id | string | Product reviewed | PROD10001 | FK -> products | No | Relationship |
| review_date | date | Date review was posted | 2024-11-20 | 2023-01-01 to 2025-12-31 | No | Transaction timestamp |
| rating | int | Star rating given | 4 | 1-5 | No | Satisfaction target |
| review_sentiment | string | Sentiment label derived from rating | Positive | Positive/Neutral/Negative | Yes (~0.3%) | NLP / sentiment target |
| verified_purchase | bool | Whether review came from a verified purchase | True | True/False | No | Trust signal |

## marketing_campaigns

| Column | Type | Description | Example | Allowed values | Nullable | Business meaning |
|---|---|---|---|---|---|---|
| campaign_id | string | Unique campaign identifier | CAMP1001 | CAMPxxxx | No | Primary key |
| campaign_name | string | Human-readable campaign name | Paid Search Flash Sale Nov 2024 | free text | No | Marketing catalog |
| channel | string | Marketing channel used | Paid Search | 10 channels | No | Attribution |
| campaign_start_date | date | Campaign start date | 2024-11-01 | 2023-01-01 to 2025-12-31 | No | Campaign window |
| campaign_end_date | date | Campaign end date | 2024-11-15 | 2023-01-01 to 2025-12-31 | No | Campaign window |
| campaign_type | string | Type of campaign | Flash Sale | 8 types | No | Marketing catalog |
| target_segment | string | Intended customer segment | Premium | Premium/Regular/Budget/New/All | No | Targeting |
| discount_percentage | float | Headline discount offered | 20.0 | 5-30 | No | Promotions |
| impressions | int | Estimated ad impressions (derived from conversions & channel CTR/CVR assumptions) | 185000 | >= 0 | No | Marketing funnel |
| clicks | int | Estimated clicks (derived) | 9200 | >= 0 | No | Marketing funnel |
| conversions | int | Actual orders attributed to this campaign (from orders table) | 410 | >= 0 | No | Marketing funnel - ground truth |
| campaign_cost | float | Estimated media spend for the campaign | 58400.00 | >= 0 | No | Marketing cost |
| revenue_generated | float | Sum of final_amount for attributed orders (from orders table) | 512300.00 | >= 0 | No | Marketing ROI - ground truth |
| roi | float | (revenue_generated - campaign_cost) / campaign_cost | 7.77 | can be negative | No | Marketing performance |

## Added during cleaning

| Table | Column | Meaning |
|---|---|---|
| order_items | gross_revenue | Value before discount (`quantity * unit_price`); `item_revenue` is after discount |