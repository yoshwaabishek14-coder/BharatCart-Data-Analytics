# Interview Questions and Answers

Answers use the project's verified numbers. Say it in your own words and be honest that the dataset is synthetic.

### 1. Tell me about your project.
I analyzed a synthetic e-commerce dataset for a fictional Indian company, BharatCart: 100,000 orders, 254,331 order items and 9 tables. I cleaned it in Python, loaded it into MySQL, wrote SQL for sales, customers, delivery, returns, reviews and marketing, did EDA in Python, and designed a Power BI dashboard. I found, for example, that Electronics gives 50% of revenue and 43% of deliveries are late.

### 2. Why did you choose this project?
E-commerce has all the questions a business analyst gets: sales trends, customer value, delivery problems, returns and marketing return. It let me use SQL, Python and Power BI on one connected dataset.

### 3. What was the business problem?
Where does the business make its money, and where does it lose it through late deliveries, returns, and weak marketing channels?

### 4. What was your role?
I did everything as an independent project: data inspection, cleaning, MySQL loading, SQL analysis, Python EDA, KPI definitions, insights and dashboard design. It is a personal project, not a job or internship.

### 5. What dataset did you use?
A synthetic dataset created with a Python generator script. The company is fictional, so the results describe this dataset and not a real business.

### 6. How many records and tables?
9 tables: customers 25,000; orders 100,000; order items 254,331; products 550; payments 100,000; reviews 77,530; shipments 89,681; returns 12,075; marketing campaigns 151.

### 7. How did you clean the data?
I checked missing values and duplicates, then filled the gaps in a documented way: customer age with the median (32), unknown device and sentiment as 'Unknown', no coupon/no campaign as labels, and kept real blanks like last order date for customers who never bought. No rows were deleted.

### 8. How did you handle missing values?
It depended on meaning. A missing coupon means no coupon, so I used a label. A missing delivery date means the order was cancelled in transit, so I kept it empty and excluded it from delivery rates. Age was filled with the median.

### 9. How did you handle duplicates?
I checked fully duplicated rows and duplicate IDs in every table; there were none. The bigger duplicate risk was in joins, which I handled separately.

### 10. How did you validate the data?
With SQL checks: row counts against expected, duplicate keys, orphan records between related tables, negative values, date ranges, and that order totals equal the sum of their items. All passed.

### 11. Why SQL?
The data lives in a database, and SQL is the standard tool for joins and aggregations on large tables. It also keeps results repeatable.

### 12. Why Python and Pandas?
For cleaning, exploring and charting. Pandas makes it easy to check the same numbers a second way and to build features and charts with Matplotlib and Seaborn.

### 13. Why Power BI?
It turns the analysis into an interactive dashboard with slicers so a manager can explore the KPIs without writing SQL.

### 14. What KPIs did you track?
Revenue, orders, AOV, units sold, profit margin, customers, repeat customer %, average rating, late and on-time delivery %, average delivery days, return rate, and marketing ROI.

### 15. How did you calculate revenue?
Sum of item revenue (after discount, before tax and shipping) for delivered orders: INR 1,984,905,302. I compared five options (item revenue, subtotal, final amount, payments, refunds) and documented why I chose this one.

### 16. How did you calculate AOV?
Revenue divided by delivered orders: about INR 24,602.

### 17. How did you calculate delivery delay?
Actual delivery date minus expected delivery date in days. Positive means late. 42.87% of delivered shipments were late. I used the delayed flag for lateness because the delivery status column is only a speed label.

### 18. How did you calculate return rate?
Orders delivered or returned that have at least one return record, divided by all delivered or returned orders: 10.43%. At item level it is 5.27%.

### 19. How did you analyze customers?
By segment, loyalty tier, age group and state; repeat customers (2 or more delivered orders: 78.25%); and concentration, where the top 10% of customers gave 39.9% of revenue.

### 20. What SQL joins did you use?
INNER JOIN for orders to items and products; LEFT JOIN when the other side may be missing, such as customers who never bought, or orders without shipments or returns.

### 21. What is GROUP BY, and WHERE vs HAVING?
GROUP BY summarizes rows into groups, like revenue per category. WHERE filters rows before grouping; HAVING filters groups after aggregation, for example categories with at least 100 items sold.

### 22. What is a window function?
A calculation across related rows without collapsing them. I used LAG to compare each month with the previous month and a running SUM for cumulative revenue.

### 23. What is a CTE?
A named temporary result at the top of a query using WITH. I used one to compute monthly revenue once and then calculate growth from it, which keeps the query readable.

### 24. What was your biggest challenge?
Avoiding duplicated revenue. Reviews and returns have several rows per order, so joining them directly to order items would inflate revenue. I aggregated them per order first and proved the totals matched.

### 25. How did you prevent duplicate revenue after joins?
Pre-aggregate the many-side tables to one row per order before joining, keep revenue only from order_items, and check that revenue in every view and exported file equals the base-table total (INR 1,984,905,302.15).

### 26. What was your most important insight?
Late delivery depends on the shipping method, not the state: Same-Day was 57.6% late and Next-Day only 10.9%, while states ranged only from 41.9% to 43.9%. Customers with late deliveries rated 3.37 on average vs 3.93 on time.

### 27. What recommendation did you make?
Reset or fix the Same-Day and Standard delivery promise, add size guides for Footwear and Fashion where returns are highest, and move marketing budget from Facebook and Influencer to Referral, Direct and Organic channels.

### 28. Can you say delays cause low ratings?
No. I can only say customers with late deliveries tended to give lower ratings. Other factors could also affect the rating.

### 29. How did you build the Power BI dashboard?
I designed four pages (executive overview, sales and product, delivery and customer experience, customer and marketing), the data model with relationships, and the DAX measures. I then build it in Power BI Desktop using the exported validated datasets.

### 30. What DAX measures did you create?
Total Revenue, AOV, Late Delivery %, Return Rate, Repeat Customer %, Average Rating (weighted by review count), YoY and MoM growth, revenue contribution %, and campaign ROI.

### 31. What would you improve?
Add revenue forecasting, cohort and churn analysis, and a customer segmentation such as RFM. I would also reconcile returns with payments, as they disagree for delivered orders.

### 32. How would you handle larger data?
Add indexes, aggregate in SQL before loading to Pandas, load data in chunks, and use summarized tables or incremental refresh in Power BI.

### 33. What limitations does the project have?
The data is synthetic, there is no seller or inventory history, marketing funnel numbers come from the generator, and returns on delivered orders are not reflected in payments.

### 34. How would you explain the project to a non-technical manager?
Half our sales come from electronics, almost half of deliveries arrive late, mostly with Same-Day and Standard shipping, and late customers rate us lower. Footwear and Fashion get returned most. Some marketing channels bring back about five times what we spend while others barely break even.

### 35. What would you do if the business gave you new data?
Check it with the same validation queries first, then refresh the exports and dashboard, and compare the KPIs with the previous period before sharing.
