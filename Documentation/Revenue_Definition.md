# Revenue Definition and Reconciliation

## Selected definition
**Revenue = `SUM(order_items.item_revenue)` for orders with `order_status = 'Delivered'`** = **INR 1,984,905,302.15** across **80,679** delivered orders (AOV INR 24,602.50).

## Why this definition (evidence from the database)
| Measure | Amount (INR) | Why it was not chosen |
|---|---:|---|
| A. `SUM(item_revenue)`, all orders | 2,449,898,974 | Includes cancelled, failed, processing and returned orders (never completed or fully refunded) |
| B. `SUM(orders.subtotal)`, all orders | 2,449,898,974 | Identical to A (0 of 100,000 orders differ), so line items and order totals reconcile exactly |
| C. `SUM(orders.final_amount)` | 2,572,592,369 | Adds tax (122.5M) and shipping (0.2M), which are not product sales, and includes unfulfilled orders |
| D. `SUM(payments.amount_paid)` | 2,391,049,620 | Cash view; includes 268.7M that was later refunded (cancelled and returned orders) |
| E. `SUM(payments.refund_amount)` | 268,740,812 | Refunds only |
| **F. Delivered `item_revenue`** | **1,984,905,302** | **Selected**: product sales, after discount, before tax/shipping, for completed orders |

Order-status breakdown of `item_revenue`: Delivered 1,984.9M; Cancelled 193.0M; Returned 161.8M; Failed 68.4M; Processing 41.9M.

* Orders with status **Returned** are excluded because their payments are fully refunded (6,681 orders, payment status Refunded, refund = amount paid).
* `final_amount = subtotal + shipping_fee + tax_amount` ties out for all 100,000 orders; `SUM(item_revenue)` per order equals `subtotal` for all 100,000 orders.

## Known limitation
2,458 return records sit on **Delivered** orders (refund value INR 22.8M in `returns`), but `payments.refund_amount` is 0 for those orders. The two sources are inconsistent, so headline revenue is **not reduced for item-level returns on delivered orders**. Return value is reported separately (see `Sql/08_Return_Analysis.sql`).

## How it was protected from duplication
* `vw_order_analysis` pre-aggregates items, reviews and returns per order *before* joining (reviews and returns are 1-to-many).
* Revenue after joining is identical (INR 1,984,905,302.15) in all four exported datasets and the base tables; checks are at the end of `Sql/12_Create_Views.sql` and in `Python/03_EDA.ipynb`.
