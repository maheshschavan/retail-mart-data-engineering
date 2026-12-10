
-- ============================================
-- RETAILMART: INVENTORY
-- Target: 250,000 records
-- ============================================

INSERT INTO retail.inventory (
    store_id,
    product_id,
    stock_quantity,
    updated_at
)
SELECT
    s.store_id,
    p.product_id,

    ((s.store_id * 97 + p.product_id * 13) % 501)::INTEGER,

    TIMESTAMPTZ '2026-10-01 00:00:00+05:30'
    + (
        ((s.store_id * 1009 + p.product_id * 37) % 2678400)
        * INTERVAL '1 second'
    )

FROM retail.stores s
CROSS JOIN retail.products p;

-- Verify
SELECT COUNT(*) AS total_inventory_records
FROM retail.inventory;

SELECT
    s.store_name,
    COUNT(*) AS product_count,
    SUM(i.stock_quantity) AS total_stock
FROM retail.inventory i
JOIN retail.stores s
    ON i.store_id = s.store_id
GROUP BY s.store_id, s.store_name
ORDER BY s.store_id
LIMIT 10;
