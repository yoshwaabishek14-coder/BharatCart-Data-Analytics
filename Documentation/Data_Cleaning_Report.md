# Data Cleaning Report

> **Note:** `Python/01_Data_Inspection.ipynb` and `02_Data_Cleaning.ipynb` were **0 bytes** in the uploaded project, so the original cleaning code could not be read. The changes below were reconstructed by comparing every raw file in `Data/raw/` with its file in `Data/processed/`. Where the raw-to-clean difference proves what was done, it is stated; the reasoning is not recorded.

| Table | Raw to clean rows | Change found | Detail |
|---|---|---|---|
| customers | 25,000 to 25,000 | `age` 250 missing filled | all filled with 32 (the raw median) |
| customers | | `preferred_device` 125 missing filled | filled with `Unknown` |
| customers | | `last_order_date` 2,300 missing kept | customers with no orders |
| orders | 100,000 to 100,000 | `coupon_code` 33,711 missing filled | `No Coupon` |
| orders | | `campaign_id` 82,821 missing filled | `No Campaign` |
| order_items | 254,331 to 254,331 | column added | `gross_revenue` |
| products | 550 to 550 | `rating_average` 4 missing filled | all filled with 4.0 (raw median and about the mean) |
| reviews | 77,530 to 77,530 | `review_sentiment` 233 missing filled | `Unknown` |
| shipments | 89,681 to 89,681 | `delivery_status` rebuilt | raw values (Delivered / Delivered then Returned / Cancelled in Transit) replaced by Fast / Standard / Delayed / Unknown based on delivery days |
| shipments | | `actual_delivery_date`, `delivery_days` 2,321 missing kept | cancelled in transit |
| payments, returns, marketing | unchanged | no cell changes | |

* **Duplicates:** 0 fully duplicated rows in any raw file; 0 duplicate primary IDs after loading.
* **No rows were dropped** from any table.
* **Side effect to know about:** the rebuilt `delivery_status` no longer says which shipments were later returned or cancelled in transit; use `orders.order_status` and `actual_delivery_date IS NULL` for that.
* **Added in this project (not in the cleaning step):** trailing commas stripped from `products.brand` in SQL views/queries; ID columns typed and indexed in MySQL (`Sql/00_Add_Indexes.sql`).
