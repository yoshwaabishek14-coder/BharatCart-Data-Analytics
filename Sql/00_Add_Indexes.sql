-- =====================================================================
-- BharatCart | 00_Add_Indexes.sql
-- WHY: The pandas loader created every ID column as TEXT with no keys or
-- indexes. Joins on un-indexed TEXT columns across 100K-254K rows are very
-- slow. This script converts ID columns to VARCHAR and adds keys/indexes.
-- It changes column TYPES only, never the data. Safe to run once.
-- Works on MySQL 5.5+ / MariaDB. Run in MySQL Workbench against `bharatcart`.
-- =====================================================================
USE bharatcart;

ALTER TABLE customers   MODIFY customer_id   VARCHAR(20) NOT NULL, ADD PRIMARY KEY (customer_id);
ALTER TABLE products    MODIFY product_id    VARCHAR(20) NOT NULL, ADD PRIMARY KEY (product_id);
ALTER TABLE orders      MODIFY order_id      VARCHAR(20) NOT NULL,
                        MODIFY customer_id   VARCHAR(20),
                        MODIFY campaign_id   VARCHAR(20),
                        ADD PRIMARY KEY (order_id), ADD INDEX idx_orders_cust (customer_id), ADD INDEX idx_orders_camp (campaign_id);
ALTER TABLE order_items MODIFY order_item_id VARCHAR(20) NOT NULL,
                        MODIFY order_id      VARCHAR(20),
                        MODIFY product_id    VARCHAR(20),
                        ADD PRIMARY KEY (order_item_id), ADD INDEX idx_oi_order (order_id), ADD INDEX idx_oi_prod (product_id);
ALTER TABLE payments    MODIFY payment_id    VARCHAR(20) NOT NULL,
                        MODIFY order_id      VARCHAR(20),
                        ADD PRIMARY KEY (payment_id), ADD INDEX idx_pay_order (order_id);
ALTER TABLE shipments   MODIFY shipment_id   VARCHAR(20) NOT NULL,
                        MODIFY order_id      VARCHAR(20),
                        ADD PRIMARY KEY (shipment_id), ADD INDEX idx_ship_order (order_id);
ALTER TABLE returns     MODIFY return_id     VARCHAR(20) NOT NULL,
                        MODIFY order_id      VARCHAR(20),
                        MODIFY customer_id   VARCHAR(20),
                        MODIFY product_id    VARCHAR(20),
                        ADD PRIMARY KEY (return_id), ADD INDEX idx_ret_order (order_id), ADD INDEX idx_ret_prod (product_id);
ALTER TABLE reviews     MODIFY review_id     VARCHAR(20) NOT NULL,
                        MODIFY order_id      VARCHAR(20),
                        MODIFY customer_id   VARCHAR(20),
                        MODIFY product_id    VARCHAR(20),
                        ADD PRIMARY KEY (review_id), ADD INDEX idx_rev_order (order_id), ADD INDEX idx_rev_prod (product_id);
ALTER TABLE marketing   MODIFY campaign_id   VARCHAR(20) NOT NULL, ADD PRIMARY KEY (campaign_id);
