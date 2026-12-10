
-- ============================================
-- RETAILMART: ORDERS
-- Target: 250,000 records
-- ============================================


INSERT INTO retail.orders (
    customer_id,
    store_id,
    order_date,
    order_status,
    total_amount,
    created_at,
    updated_at,
    is_deleted
)
SELECT
    ((g * 17 - 1) % 50000) + 1 AS customer_id,

    ((g * 7 - 1) % 50) + 1 AS store_id,

    TIMESTAMPTZ '2025-01-01 00:00:00+00'
        + ((g % 668) * INTERVAL '1 day')
        + (((g * 37) % 86400) * INTERVAL '1 second')
        AS order_date,

    CASE
        WHEN g % 20 < 15 THEN 'Delivered'
        WHEN g % 20 < 18 THEN 'Processing'
        WHEN g % 20 = 18 THEN 'Pending'
        ELSE 'Cancelled'
    END AS order_status,

    0 AS total_amount,

    TIMESTAMPTZ '2025-01-01 00:00:00+00'
        + ((g % 668) * INTERVAL '1 day')
        + (((g * 37) % 86400) * INTERVAL '1 second')
        AS created_at,

    TIMESTAMPTZ '2025-01-01 00:00:00+00'
        + ((g % 668) * INTERVAL '1 day')
        + (((g * 37) % 86400) * INTERVAL '1 second')
        + ((g % 6) * INTERVAL '1 day')
        AS updated_at,

    FALSE AS is_deleted

FROM generate_series(1::BIGINT, 250000::BIGINT) AS series(g);

-- Verify
SELECT COUNT(*) AS total_orders
FROM retail.orders;

SELECT
    order_status,
    COUNT(*) AS order_count
FROM retail.orders
GROUP BY order_status
ORDER BY order_status;
