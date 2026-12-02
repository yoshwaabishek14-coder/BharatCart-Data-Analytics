# SQL Analysis Guide

All files run in MySQL Workbench against database `bharatcart` (tested on MariaDB 10.11 loaded with the cleaned CSVs; 106 statements passed - see `Documentation/SQL_Run_Log.txt`). **Run order:** `00_Add_Indexes.sql` (once) then any other file. Files 01-10 and 12 avoid CTEs and window functions (MySQL 5.5+ safe); only `11_Advanced_Analysis.sql` needs MySQL 8.0+ (check `SELECT VERSION();`).

| File | Business questions answered |
|---|---|
| 00_Add_Indexes.sql | Types ID columns and adds keys so joins are fast |
| 01_Data_Validation.sql | Row counts, duplicates, orphans, NULLs, invalid values, date ranges, status logic, revenue reconciliation |
| 02_Basic_Analysis.sql | Customers/orders/products, revenue, AOV, order status and payment method mix |
| 03_Sales_Analysis.sql | Monthly and yearly trend, best/worst months, category/subcategory/product/brand revenue, state/city revenue, margin |
| 04_Customer_Analysis.sql | Customers by state/city/gender/age, segment and loyalty-tier revenue, repeat %, top customers, concentration |
| 05_Product_Analysis.sql | Best sellers, category scorecard, lowest-rated, high-revenue/low-rating, shipping-fee %, stock |
| 06_Delivery_Analysis.sql | Avg days, late/on-time/early %, delay distribution, by state/city/method/warehouse/category, delay vs rating |
| 07_Payment_Analysis.sql | Payment method usage, success/failure, fees |
| 08_Return_Analysis.sql | Return rate, reasons, by category/product/segment, returned revenue |
| 09_Review_Analysis.sql | Ratings, sentiment, by category and delivery outcome, review coverage |
| 10_Marketing_Analysis.sql | Campaign reconciliation, channel ROI, funnel conversion, customer acquisition |
| 11_Advanced_Analysis.sql | LAG month-over-month, running total, RANK per category, NTILE deciles, Pareto share, purchase gap, DENSE_RANK |
| 12_Create_Views.sql | `vw_sales_items`, `vw_order_analysis`, `vw_customer_analysis` + revenue validation |
| run_sql.py | Runs any file statement by statement; credentials via environment variables |

**Key conventions:** revenue = delivered `item_revenue`; late = `delayed_flag = 1`; return rate = fulfilled orders with a return / fulfilled orders; item return rates aggregate to distinct (order, product) pairs to avoid double counting; strings like `'No Campaign'` are not NULLs.

**Limits:** no seller column (no seller analysis); campaign impressions/clicks/cost cannot be re-derived; conversion = conversions / clicks as stored.
