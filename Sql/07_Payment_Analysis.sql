-- BharatCart | 07_Payment_Analysis.sql
USE bharatcart;

-- PAY1. Payment methods across ALL orders: usage, success rate, value collected
SELECT payment_method, COUNT(*) AS payments, ROUND(100 * SUM(payment_status = 'Success') / COUNT(*), 2) AS success_rate_pct,
       ROUND(SUM(amount_paid), 2) AS amount_paid, ROUND(AVG(CASE WHEN payment_status = 'Success' THEN amount_paid END), 2) AS avg_successful_payment
FROM payments GROUP BY payment_method ORDER BY amount_paid DESC;

-- PAY2. Payment status distribution
SELECT payment_status, COUNT(*) AS payments, ROUND(SUM(amount_paid), 2) AS amount_paid, ROUND(SUM(refund_amount), 2) AS refunded FROM payments GROUP BY payment_status ORDER BY payments DESC;

-- PAY3. Transaction fees: cost of each payment method as % of amount paid
SELECT payment_method, ROUND(SUM(transaction_fee), 2) AS total_fees, ROUND(100 * SUM(transaction_fee) / SUM(amount_paid), 3) AS fee_pct_of_amount
FROM payments WHERE payment_status = 'Success' GROUP BY payment_method ORDER BY fee_pct_of_amount DESC;

-- PAY4. Failure rate by payment method (Failed status only)
SELECT payment_method, COUNT(*) AS payments, SUM(payment_status = 'Failed') AS failed, ROUND(100 * SUM(payment_status = 'Failed') / COUNT(*), 2) AS failed_pct
FROM payments GROUP BY payment_method ORDER BY failed_pct DESC;
