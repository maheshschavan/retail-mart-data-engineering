
-- =========================================================
-- RETAILMART: COMPLETE INDEX CREATION SCRIPT
-- Database : retailmart_db
-- Schema   : retail
-- Total    : 25 expected indexes
-- =========================================================

-- =========================================================
-- 1. CUSTOMERS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_customers_updated_at
ON retail.customers (updated_at, customer_id);


-- =========================================================
-- 2. PRODUCTS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_products_category_id
ON retail.products (category_id);

CREATE INDEX IF NOT EXISTS idx_products_supplier_id
ON retail.products (supplier_id);


-- =========================================================
-- 3. ORDERS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_orders_customer_id
ON retail.orders (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_store_id
ON retail.orders (store_id);

CREATE INDEX IF NOT EXISTS idx_orders_order_date
ON retail.orders (order_date);

CREATE INDEX IF NOT EXISTS idx_orders_updated_at
ON retail.orders (updated_at, order_id);


-- =========================================================
-- 4. ORDER DETAILS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_order_details_order_id
ON retail.order_details (order_id);

CREATE INDEX IF NOT EXISTS idx_order_details_product_id
ON retail.order_details (product_id);


-- =========================================================
-- 5. PAYMENTS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_payments_order_id
ON retail.payments (order_id);


-- =========================================================
-- 6. INVENTORY
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_inventory_product_id
ON retail.inventory (product_id);


-- =========================================================
-- 7. RETURNS
-- =========================================================

CREATE INDEX IF NOT EXISTS idx_returns_order_detail_id
ON retail.returns (order_detail_id);


-- =========================================================
-- 8. UPDATE TABLE STATISTICS
-- =========================================================

ANALYZE retail.categories;
ANALYZE retail.customers;
ANALYZE retail.suppliers;
ANALYZE retail.stores;
ANALYZE retail.products;
ANALYZE retail.orders;
ANALYZE retail.order_details;
ANALYZE retail.payments;
ANALYZE retail.inventory;
ANALYZE retail.returns;


-- =========================================================
-- 9. INDEX VALIDATION
-- =========================================================

SELECT
    COUNT(*) AS total_indexes,
    CASE
        WHEN COUNT(*) = 25 THEN 'PASS'
        ELSE 'CHECK'
    END AS validation_status
FROM pg_indexes
WHERE schemaname = 'retail';


-- =========================================================
-- 10. DISPLAY ALL INDEXES
-- =========================================================

SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'retail'
ORDER BY tablename, indexname;


-- =========================================================
-- 11. ADDITIONAL PERFORMANCE INDEX VALIDATION
-- =========================================================

SELECT
    COUNT(*) AS performance_indexes,
    CASE
        WHEN COUNT(*) = 12 THEN 'PASS'
        ELSE 'CHECK'
    END AS validation_status
FROM pg_indexes
WHERE schemaname = 'retail'
  AND indexname LIKE 'idx_%';


-- =========================================================
-- END OF SCRIPT
-- =========================================================
