# Data Validation Report

Executed with `Sql/01_Data_Validation.sql` (18 statements, all passed). Results below are actual query output.

| Check | Result |
|---|---|
| Row counts | customers 25,000; orders 100,000; order_items 254,331; products 550; payments 100,000; reviews 77,530; shipments 89,681; returns 12,075; marketing 151 - **all match the expected counts** |
| Duplicate primary IDs | 0 in all 9 tables |
| Orphans (orders-customers, items-orders, items-products, payments/reviews/shipments/returns-orders, orders-campaigns) | 0 in every check |
| Orders without items | 0 |
| Negative prices/quantities/amounts, ratings outside 1-5, malformed order dates | 0 |
| Date range | 2023-01-01 to 2025-12-31 in all date columns checked |
| `subtotal + shipping + tax = final_amount` | ties for 100,000 / 100,000 orders |
| `SUM(item_revenue)` per order = `subtotal` | ties for 100,000 / 100,000 orders |

## Missing values that remain by design
| Column | Missing | Reason |
|---|---:|---|
| customers.last_order_date | 2,300 | "Never Purchased" customers |
| shipments.actual_delivery_date, delivery_days | 2,321 | Shipments cancelled in transit |

## Data observations (not errors, but affect interpretation)
1. **Returns on non-fulfilled orders:** 409 return rows belong to orders with status Cancelled (248), Failed (98) or Processing (63). They are excluded from return rates.
2. **Delivered orders with returns but no payment refund:** 2,458 return rows (refund INR 22.8M) on Delivered orders while `payments.refund_amount` = 0 there.
3. **Shipments on cancelled orders:** 2,321 cancelled orders have a shipment but no delivery date; failed and processing orders have none.
4. **`delivery_status` is a speed label:** Fast / Standard / Delayed / Unknown. Lateness versus the promised date is `delayed_flag` (37,448 late of 87,360 delivered, 42.87%). 9,023 shipments are labelled "Delayed" but 37,448 are late, so the two columns measure different things.
5. **Brand text quality:** 193 of 550 products have a stray trailing comma in `brand` (e.g. `Chaudhry,`). Queries and exports strip it.
6. **Customer aggregate columns:** `customers.total_orders` sums to 97,120 = all orders except Failed; it is not delivered-only, so customer revenue in this project is recomputed from orders.
7. **Dataset origin:** the data is synthetic (see `BharatCart/Readme.md` and `generate_dataset.py`); the source's own 43-check validation report also reports all checks passing.
