
-- =========================================================
-- RETAILMART
-- PHASE 6.3: AUDIT LOGGING TRIGGERS
-- DATABASE: retailmart_db
-- TOTAL TABLES: 10
-- =========================================================


-- CUSTOMERS
DROP TRIGGER IF EXISTS trg_customers_audit
ON retail.customers;

CREATE TRIGGER trg_customers_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.customers
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('customer_id');


-- CATEGORIES
DROP TRIGGER IF EXISTS trg_categories_audit
ON retail.categories;

CREATE TRIGGER trg_categories_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.categories
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('category_id');


-- SUPPLIERS
DROP TRIGGER IF EXISTS trg_suppliers_audit
ON retail.suppliers;

CREATE TRIGGER trg_suppliers_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.suppliers
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('supplier_id');


-- PRODUCTS
DROP TRIGGER IF EXISTS trg_products_audit
ON retail.products;

CREATE TRIGGER trg_products_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.products
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('product_id');


-- STORES
DROP TRIGGER IF EXISTS trg_stores_audit
ON retail.stores;

CREATE TRIGGER trg_stores_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.stores
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('store_id');


-- ORDERS
DROP TRIGGER IF EXISTS trg_orders_audit
ON retail.orders;

CREATE TRIGGER trg_orders_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.orders
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('order_id');


-- ORDER DETAILS
DROP TRIGGER IF EXISTS trg_order_details_audit
ON retail.order_details;

CREATE TRIGGER trg_order_details_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.order_details
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('order_detail_id');


-- PAYMENTS
DROP TRIGGER IF EXISTS trg_payments_audit
ON retail.payments;

CREATE TRIGGER trg_payments_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.payments
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('payment_id');


-- INVENTORY
DROP TRIGGER IF EXISTS trg_inventory_audit
ON retail.inventory;

CREATE TRIGGER trg_inventory_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.inventory
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('inventory_id');


-- RETURNS
DROP TRIGGER IF EXISTS trg_returns_audit
ON retail.returns;

CREATE TRIGGER trg_returns_audit
AFTER INSERT OR UPDATE OR DELETE
ON retail.returns
FOR EACH ROW
EXECUTE FUNCTION audit.log_row_change('return_id');


-- =========================================================
-- VALIDATION 1: VERIFY ALL AUDIT TRIGGERS
-- =========================================================

SELECT
    event_object_schema AS schema_name,
    event_object_table AS table_name,
    trigger_name,
    action_timing,
    event_manipulation
FROM information_schema.triggers
WHERE event_object_schema = 'retail'
  AND trigger_name LIKE 'trg_%_audit'
ORDER BY event_object_table, event_manipulation;


-- =========================================================
-- VALIDATION 2: COUNT UNIQUE AUDIT TRIGGERS
-- EXPECTED: 10
-- =========================================================

SELECT
    COUNT(DISTINCT trigger_name) AS total_audit_triggers
FROM information_schema.triggers
WHERE event_object_schema = 'retail'
  AND trigger_name LIKE 'trg_%_audit';


-- =========================================================
-- VALIDATION 3: CHECK AUDIT LOG
-- =========================================================

SELECT
    COUNT(*) AS existing_audit_records
FROM audit.audit_log;


-- =========================================================
-- END OF PHASE 6.3
-- =========================================================
