
-- =========================================================
-- PROJECT   : RETAILMART
-- PHASE     : 6.2 - AUTOMATIC UPDATED_AT TRIGGERS
-- DATABASE  : retailmart_db
-- SCHEMA    : retail
-- VERSION   : 1.0
-- TABLES    : 9
-- =========================================================


-- =========================================================
-- SECTION 1: CREATE SHARED UPDATED_AT FUNCTION
-- =========================================================

CREATE OR REPLACE FUNCTION retail.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := clock_timestamp();

    RETURN NEW;
END;
$$;


-- =========================================================
-- SECTION 2: CUSTOMERS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_customers_updated_at
ON retail.customers;

CREATE TRIGGER trg_customers_updated_at
BEFORE UPDATE ON retail.customers
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 3: CATEGORIES TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_categories_updated_at
ON retail.categories;

CREATE TRIGGER trg_categories_updated_at
BEFORE UPDATE ON retail.categories
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 4: SUPPLIERS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_suppliers_updated_at
ON retail.suppliers;

CREATE TRIGGER trg_suppliers_updated_at
BEFORE UPDATE ON retail.suppliers
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 5: PRODUCTS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_products_updated_at
ON retail.products;

CREATE TRIGGER trg_products_updated_at
BEFORE UPDATE ON retail.products
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 6: STORES TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_stores_updated_at
ON retail.stores;

CREATE TRIGGER trg_stores_updated_at
BEFORE UPDATE ON retail.stores
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 7: ORDERS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_orders_updated_at
ON retail.orders;

CREATE TRIGGER trg_orders_updated_at
BEFORE UPDATE ON retail.orders
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 8: PAYMENTS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_payments_updated_at
ON retail.payments;

CREATE TRIGGER trg_payments_updated_at
BEFORE UPDATE ON retail.payments
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 9: INVENTORY TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_inventory_updated_at
ON retail.inventory;

CREATE TRIGGER trg_inventory_updated_at
BEFORE UPDATE ON retail.inventory
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 10: RETURNS TRIGGER
-- =========================================================

DROP TRIGGER IF EXISTS trg_returns_updated_at
ON retail.returns;

CREATE TRIGGER trg_returns_updated_at
BEFORE UPDATE ON retail.returns
FOR EACH ROW
EXECUTE FUNCTION retail.update_updated_at_column();


-- =========================================================
-- SECTION 11: VALIDATE ALL NINE TRIGGERS
-- =========================================================

SELECT
    event_object_schema AS schema_name,
    event_object_table AS table_name,
    trigger_name,
    action_timing,
    event_manipulation
FROM information_schema.triggers
WHERE event_object_schema = 'retail'
  AND trigger_name IN (
      'trg_customers_updated_at',
      'trg_categories_updated_at',
      'trg_suppliers_updated_at',
      'trg_products_updated_at',
      'trg_stores_updated_at',
      'trg_orders_updated_at',
      'trg_payments_updated_at',
      'trg_inventory_updated_at',
      'trg_returns_updated_at'
  )
ORDER BY event_object_table;


-- =========================================================
-- SECTION 12: TOTAL TRIGGER COUNT
-- Expected result: 9
-- =========================================================

SELECT
    COUNT(*) AS total_updated_at_triggers
FROM information_schema.triggers
WHERE event_object_schema = 'retail'
  AND trigger_name IN (
      'trg_customers_updated_at',
      'trg_categories_updated_at',
      'trg_suppliers_updated_at',
      'trg_products_updated_at',
      'trg_stores_updated_at',
      'trg_orders_updated_at',
      'trg_payments_updated_at',
      'trg_inventory_updated_at',
      'trg_returns_updated_at'
  );


-- =========================================================
-- END OF PHASE 6.2
-- =========================================================
