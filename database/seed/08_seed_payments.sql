
-- ============================================
-- RETAILMART: PAYMENTS
-- Target: 250,000 records
-- ============================================


INSERT INTO retail.payments (
    order_id,
    payment_method,
    payment_amount,
    payment_status,
    payment_date,
    updated_at,
    is_deleted
)
SELECT
    o.order_id,

    CASE o.order_id % 5
        WHEN 0 THEN 'UPI'
        WHEN 1 THEN 'Credit Card'
        WHEN 2 THEN 'Debit Card'
        WHEN 3 THEN 'Cash'
        ELSE 'Net Banking'
    END,

    CASE
        WHEN o.order_status = 'Cancelled' THEN 0
        ELSE o.total_amount
    END,

    CASE
        WHEN o.order_status = 'Cancelled' THEN 'Failed'
        ELSE 'Completed'
    END,

    o.order_date,
    o.updated_at,
    FALSE

FROM retail.orders o;

-- Verify
SELECT COUNT(*) AS total_payments
FROM retail.payments;

SELECT
    payment_status,
    COUNT(*) AS payment_count,
    SUM(payment_amount) AS total_payment_amount
FROM retail.payments
GROUP BY payment_status;
