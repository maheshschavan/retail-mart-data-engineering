
-- =====================================================
-- RETAILMART: RETURNS DATA GENERATION
-- Target: 10,000 records
-- Database: retailmart_db
-- Schema: retail
-- =====================================================

-- STEP 1: Check whether returns already exist
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM retail.returns) THEN
        RAISE EXCEPTION
            'Returns table is not empty. Aborting to prevent duplicate records.';
    END IF;
END $$;


-- STEP 2: Generate 10,000 returns
WITH eligible_details AS (
    SELECT
        od.order_detail_id,
        od.quantity,
        o.order_date,
        ROW_NUMBER() OVER (
            ORDER BY od.order_detail_id
        ) AS row_num
    FROM retail.order_details od
    INNER JOIN retail.orders o
        ON od.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
      AND o.order_date < TIMESTAMPTZ '2026-10-01 00:00:00+00'
),

selected_returns AS (
    SELECT *
    FROM eligible_details
    WHERE row_num <= 10000
)

INSERT INTO retail.returns (
    order_detail_id,
    return_date,
    return_quantity,
    return_reason,
    return_status,
    updated_at
)
SELECT
    order_detail_id,

    order_date
        + ((row_num % 30) + 1) * INTERVAL '1 day',

    1 + ((row_num - 1) % quantity),

    CASE row_num % 5
        WHEN 0 THEN 'Damaged'
        WHEN 1 THEN 'Wrong Product'
        WHEN 2 THEN 'Quality Issue'
        WHEN 3 THEN 'Size Issue'
        ELSE 'Customer Changed Mind'
    END,

    CASE row_num % 4
        WHEN 0 THEN 'Requested'
        WHEN 1 THEN 'Approved'
        WHEN 2 THEN 'Completed'
        ELSE 'Rejected'
    END,

    order_date
        + ((row_num % 30) + 1) * INTERVAL '1 day'

FROM selected_returns;


-- STEP 3: Verify total returns
SELECT
    COUNT(*) AS total_returns,
    COUNT(DISTINCT order_detail_id) AS unique_order_details
FROM retail.returns;


-- STEP 4: Return reason distribution
SELECT
    return_reason,
    COUNT(*) AS return_count
FROM retail.returns
GROUP BY return_reason
ORDER BY return_reason;


-- STEP 5: Return status distribution
SELECT
    return_status,
    COUNT(*) AS status_count
FROM retail.returns
GROUP BY return_status
ORDER BY return_status;


-- STEP 6: Validate return quantities
SELECT
    COUNT(*) AS invalid_returns
FROM retail.returns r
INNER JOIN retail.order_details od
    ON r.order_detail_id = od.order_detail_id
WHERE r.return_quantity <= 0
   OR r.return_quantity > od.quantity;


-- STEP 7: Validate return dates
SELECT
    COUNT(*) AS invalid_return_dates
FROM retail.returns r
INNER JOIN retail.order_details od
    ON r.order_detail_id = od.order_detail_id
INNER JOIN retail.orders o
    ON od.order_id = o.order_id
WHERE r.return_date < o.order_date;


-- STEP 8: Final summary
SELECT
    'Returns' AS table_name,
    COUNT(*) AS actual_rows,
    10000 AS expected_rows,
    CASE
        WHEN COUNT(*) = 10000 THEN 'PASS'
        ELSE 'CHECK'
    END AS validation_status
FROM retail.returns;

-- ============================================
-- RETAILMART: PERFORMANCE INDEXES
-- ============================================

-- Customers
CREATE INDEX IF NOT EXISTS idx_customers_updated_at
ON retail.customers (updated_at, customer_id);

-- Products
CREATE INDEX IF NOT EXISTS idx_products_category_id
ON retail.products (category_id);

CREATE INDEX IF NOT EXISTS idx_products_supplier_id
ON retail.products (supplier_id);

-- Orders
CREATE INDEX IF NOT EXISTS idx_orders_customer_id
ON retail.orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_store_id
ON retail.orders (store_id);

CREATE INDEX IF NOT EXISTS idx_orders_order_date
ON retail.orders (order_date);

CREATE INDEX IF NOT EXISTS idx_orders_updated_at
ON retail.orders (updated_at, order_id);

-- Order details
CREATE INDEX IF NOT EXISTS idx_order_details_order_id
ON retail.order_details (order_id);

CREATE INDEX IF NOT EXISTS idx_order_details_product_id
ON retail.order_details (product_id);

-- Payments
CREATE INDEX IF NOT EXISTS idx_payments_order_id
ON retail.payments (order_id);

-- Inventory
CREATE INDEX IF NOT EXISTS idx_inventory_product_id
ON retail.inventory (product_id);

-- Returns
CREATE INDEX IF NOT EXISTS idx_returns_order_detail_id
ON retail.returns (order_detail_id);

-- Update query planner statistics
ANALYZE retail.customers;
ANALYZE retail.products;
ANALYZE retail.orders;
ANALYZE retail.order_details;
ANALYZE retail.payments;
ANALYZE retail.inventory;
ANALYZE retail.returns;
ANALYZE retail.stores;
ANALYZE retail.suppliers;
ANALYZE retail.categories;
