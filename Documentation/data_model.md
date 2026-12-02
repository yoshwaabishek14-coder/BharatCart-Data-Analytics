# Data Model

All relationships below were **verified in the database** (zero orphan rows; see [Data_Validation_Report.md](Data_Validation_Report.md)).

```mermaid
erDiagram
    customers ||--o{ orders : places
    orders ||--|{ order_items : contains
    products ||--o{ order_items : "sold as"
    orders ||--|| payments : "paid by (1:1)"
    orders |o--o| shipments : "shipped via (1:0..1)"
    orders ||--o{ reviews : "reviewed in"
    orders ||--o{ returns : "returned in"
    products ||--o{ returns : "returned product"
    marketing |o--o{ orders : "campaign_id"
```

| Table | Rows | Grain | Primary key | Foreign keys | Purpose |
|---|---:|---|---|---|---|
| customers | 25,000 | customer | customer_id | - | Demographics, geography, segment, loyalty tier, acquisition channel |
| products | 550 | product | product_id | - | Catalogue: category, subcategory, brand, price, cost |
| orders | 100,000 | order | order_id | customer_id, campaign_id | Order header: status, dates, amounts, shipping method, channel |
| order_items | 254,331 | order line | order_item_id | order_id, product_id | Quantity, price, revenue, cost, profit (**revenue source**) |
| payments | 100,000 | order (1:1) | payment_id | order_id | Method, status, amount paid, fees, refunds |
| shipments | 89,681 | shipped order (1:1) | shipment_id | order_id | Dispatch, expected and actual dates, delay flag |
| reviews | 77,530 | review | review_id | order_id, customer_id, product_id | Star rating and sentiment (18,564 orders have more than one review row) |
| returns | 12,075 | returned item | return_id | order_id, customer_id, product_id | Reason, refund, status (1,956 orders have more than one return row) |
| marketing | 151 | campaign | campaign_id | - | Channel, funnel metrics, cost, attributed revenue |

## Join cautions
1. `reviews`, `returns` and `order_items` are one-to-many from orders: never join them together at order level without pre-aggregating.
2. 1,997 orders contain the same product on 2+ item rows, so `(order_id, product_id)` is **not unique** in `order_items`; the return-rate queries aggregate to distinct pairs first.
3. `orders.campaign_id = 'No Campaign'` (82,821 orders) has no row in `marketing`.
4. No seller column exists, so there is no seller analysis.
5. `marketing.conversions` equals the number of orders carrying that `campaign_id` and `revenue_generated` equals the sum of their `final_amount` (all statuses) - verified with 0 mismatches over 151 campaigns.

## Loader note
The pandas loader created ID columns as `TEXT` with no keys. `Sql/00_Add_Indexes.sql` converts them to `VARCHAR(20)` and adds primary keys and indexes (data unchanged). Dates remain `YYYY-MM-DD` text; queries use `LEFT(date, 7)` and `DATEDIFF`, which work on this format.
