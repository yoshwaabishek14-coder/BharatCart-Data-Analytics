# Executive Summary - BharatCart E-Commerce Analytics

**Independent Data Analytics Project.** BharatCart is a fictional Indian e-commerce business; the data is a synthetic dataset (2023-01-01 to 2025-12-31).

**Business problem:** Where does BharatCart earn revenue, and where do delivery, returns and marketing leak value?

**Data:** 9 tables in MySQL: 25,000 customers, 100,000 orders, 254,331 order items, 550 products, 100,000 payments, 77,530 reviews, 89,681 shipments, 12,075 return records, 151 campaigns. All row counts validated; 0 duplicate keys and 0 orphan records.

**Approach:** Python (Pandas) inspection and cleaning, MySQL load, SQL validation and 77 business-analysis queries, 3 revenue-validated views, Python EDA (15 charts) and feature engineering, Power BI design and DAX.

## Key KPIs (all calculated)
| KPI | Value |
|---|---|
| Revenue (delivered orders) | INR 1,984,905,302 |
| Delivered orders / all orders | 80,679 / 100,000 |
| Average order value | INR 24,602.50 |
| Units sold (delivered) | 472,749 |
| Profit margin (delivered) | 7.99% |
| Customers / buying customers | 25,000 / 21,849 |
| Repeat customers | 78.25% |
| Average rating | 3.69 |
| Late / on-time delivery | 42.87% / 57.13% |
| Average delivery days | 4.10 |
| Order return rate | 10.43% |

## Major findings
Electronics = 50.1% of revenue and one smartwatch = 21.3%; revenue is seasonal (Oct-Dec) with +68.2% growth in 2025; 42.9% of deliveries are late, driven by shipping method (Same-Day 57.6%, Standard 54.9%, Next-Day 10.9%) not by state; late deliveries coincide with lower ratings (3.37 vs 3.93); Footwear and Fashion return most (9.4%, 8.2% vs 5.3%); the top 10% of customers give 39.9% of revenue; Direct/App, Organic and Referral channels return far more per rupee than Facebook and Influencer. Details: [Business_Insights.md](Business_Insights.md).

## Recommendations
Reduce dependence on Electronics/top SKUs; plan capacity for Oct-Dec; fix the Same-Day/Standard delivery promise; add size guidance in Footwear/Fashion; retain high-value customers; rebalance marketing spend.

## Limitations
Synthetic data; revenue not reduced for 2,458 item-level returns on delivered orders (inconsistent with payments); no seller, cost-per-customer or inventory-history data; campaign funnel metrics come from the generator; correlation (delay vs rating) is not causation.

## Future improvements
Build the Power BI dashboard from the supplied model; add forecasting for monthly revenue; churn analysis using the provided customer status; cohort retention.
