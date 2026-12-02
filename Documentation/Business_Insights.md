# Business Insights

Every number below was calculated from the dataset (SQL files in `Sql/`, notebook `Python/03_EDA.ipynb`). Revenue = delivered `item_revenue` (see [Revenue_Definition.md](Revenue_Definition.md)). BharatCart is fictional and the data is synthetic, so these are findings about this dataset.

### 1. Half of revenue comes from one category
**Finding:** Electronics generated half of all revenue; three categories generate almost three-quarters.
**Evidence:** Electronics INR 994.3M = 50.09% of INR 1,984.9M; Appliances 16.45%; Home & Kitchen 6.44%; top 3 = 72.98%. Smartwatches alone are INR 468.3M (23.6%).
**Business Impact:** Revenue is highly exposed to demand, pricing and stock in a few categories.
**Recommendation:** Prioritise inventory availability and supplier planning for Electronics and Appliances; grow mid-size categories (Fashion 5.69%, Footwear 3.35%) so growth is less dependent on one category.

### 2. A single product carries a fifth of revenue
**Finding:** One smartwatch is a major single point of dependence.
**Evidence:** PROD10246 generated INR 423.4M = 21.33% of revenue; the top 10 products = 45.84%.
**Business Impact:** A stock-out, price change or quality issue on one SKU would move total revenue materially.
**Recommendation:** Monitor stock and ratings of the top products weekly and define backup/alternative SKUs.

### 3. Revenue is seasonal with a strong late-2025 finish
**Finding:** Monthly revenue peaks in the last quarter and 2025 grew sharply.
**Evidence:** Yearly revenue INR 546.8M (2023), 536.3M (2024, -1.92%), 901.8M (2025, +68.16%). The five highest months are Aug-Dec 2025, peaking in Dec 2025 (INR 159.9M). October 2024 grew 35.69% over September 2024.
**Business Impact:** Staffing, stock and delivery capacity need to follow the Oct-Dec ramp. Early-2023 months are low because the customer base was still building (signups start 2023-01-01).
**Recommendation:** Plan inventory and carrier capacity from September; compare promotions against the Oct-Dec baseline.

### 4. Almost half of deliveries are late, and shipping method (not geography) explains it
**Finding:** 42.87% of delivered shipments arrived after the promised date; lateness is almost identical across states but very different by shipping method.
**Evidence:** Late rate by state ranges only 41.90% to 43.95%. By method: Same-Day 57.56%, Standard 54.87%, Express 39.76%, Economy/Surface 38.26%, Next-Day 10.87%. Average delivery time is 4.10 days.
**Business Impact:** The delivery promise for Same-Day and Standard (together 43,569 of 87,360 shipments) is not being met.
**Recommendation:** Re-set expected-delivery dates for Same-Day and Standard, or fix carrier performance; study what Next-Day does differently.

### 5. Customers with late deliveries tended to give lower ratings
**Finding:** Ratings are lower where deliveries were late (an association; this analysis cannot prove delay caused the lower rating).
**Evidence:** Average rating 3.93 for on-time/early deliveries vs 3.37 for late ones; 1-2 star ratings are 4.47% on time vs about 15% for each late band (15.09% to 15.38%). Overall average rating is 3.69.
**Business Impact:** Late delivery coincides with a three-fold rise in poor ratings.
**Recommendation:** Treat on-time rate as a customer-experience KPI and proactively contact customers whose orders will be late.

### 6. Footwear and Fashion are return-heavy
**Finding:** Two categories return far more than average, mostly for fit.
**Evidence:** Item return rate: Footwear 9.42% and Fashion 8.20% vs 5.27% overall; order return rate 10.43% (9,108 of 87,360 fulfilled orders). Top reasons: Size issue 18.23%, Changed mind 16.43%, Product damaged 16.01%. 872 returns are still Pending.
**Business Impact:** Returns cost refunds (INR 105.9M recorded in `returns`) and handling for the largest consumer-goods categories.
**Recommendation:** Add size guides and fit information for Footwear/Fashion and review packaging for damage; clear the pending queue.

### 7. A small group of customers is very valuable
**Finding:** Revenue is concentrated in high-tier customers, and most buyers return.
**Evidence:** Top 10% of buying customers = 39.9% of revenue. Platinum: 1,135 customers = INR 468.8M (23.6%), INR 413,038 per customer, vs Bronze 13,650 customers = INR 198.7M (10.0%), INR 14,559 per customer. 78.25% of buying customers ordered 2+ times. By the source's status label, 53.46% of all customers are Churned.
**Business Impact:** Retaining Platinum/Gold customers protects a large share of revenue; the churned base is large.
**Recommendation:** Run retention and win-back programmes for Active/At-Risk high-tier customers and review churned Gold/Platinum accounts.

### 8. Marketing return differs sharply by channel
**Finding:** Owned and referral channels return far more per rupee than paid social and influencer.
**Evidence:** ROI ((attributed revenue - cost) / cost): Direct/App 5.20, Organic Search 4.31, Referral 4.09; Social Media - Facebook 0.08, Influencer 0.32. Click-to-order conversion: Referral 17.75% vs Facebook 2.52%.
**Business Impact:** Facebook (INR 37.9M cost) and Influencer (INR 23.7M) absorb large budgets for little return.
**Recommendation:** Shift budget toward Referral/Direct/Organic-supported campaigns and re-test Facebook/Influencer creative before more spend.
**Caveat:** campaign revenue is gross order value across all order statuses (incl. tax), and impressions/clicks/cost are the dataset generator's funnel values; ROI is a relative comparison, not accounting profit.
