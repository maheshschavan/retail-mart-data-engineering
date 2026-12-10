
-- =========================================================
-- PROJECT   : RETAILMART
-- MODULE    : ANALYTICAL SQL VIEWS
-- DATABASE  : retailmart_db
-- SCHEMA    : retail
-- VERSION   : 1.0
-- TOTAL     : 5 VIEWS
-- =========================================================

-- =========================================================
-- SECTION 0: SCHEMA SETUP
-- =========================================================

CREATE SCHEMA IF NOT EXISTS retail;


-- =========================================================
-- VIEW 1: SALES SUMMARY
-- PURPOSE:
-- Daily sales analysis by store and order status.
-- Excludes soft-deleted orders.
-- =========================================================

CREATE OR REPLACE VIEW retail.vw_sales_summary AS
SELECT
    o.order_date::DATE AS sales_date,
    s.store_id,
    s.store_name,
    s.city,
    s.state,
    s.region,
    o.order_status,

    COUNT(o.order_id) AS total_orders,

    SUM(o.total_amount) AS total_revenue,

    SUM(
        CASE
            WHEN o.order_status = 'Delivered'
            THEN o.total_amount
            ELSE 0
        END
    ) AS delivered_revenue,

    ROUND(AVG(o.total_amount), 2) AS average_order_value

FROM retail.orders AS o

INNER JOIN retail.stores AS s
    ON o.store_id = s.store_id

WHERE o.is_deleted = FALSE

GROUP BY
    o.order_date::DATE,
    s.store_id,
    s.store_name,
    s.city,
    s.state,
    s.region,
    o.order_status;


-- =========================================================
-- VIEW 2: PRODUCT PERFORMANCE
-- PURPOSE:
-- Product-level sales, quantity, revenue and profit analysis.
-- Excludes soft-deleted products and orders.
-- Products without sales are retained with zero metrics.
-- =========================================================

CREATE OR REPLACE VIEW retail.vw_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    p.brand,

    c.category_id,
    c.category_name,

    s.supplier_id,
    s.supplier_name,

    p.price AS current_product_price,
    p.cost AS product_cost,

    COALESCE(pm.total_orders, 0) AS total_orders,
    COALESCE(pm.total_order_lines, 0) AS total_order_lines,
    COALESCE(pm.total_quantity_sold, 0) AS total_quantity_sold,
    COALESCE(pm.total_revenue, 0) AS total_revenue,
    COALESCE(pm.average_selling_price, 0) AS average_selling_price,
    COALESCE(pm.estimated_gross_profit, 0) AS estimated_gross_profit

FROM retail.products AS p

INNER JOIN retail.categories AS c
    ON p.category_id = c.category_id

INNER JOIN retail.suppliers AS s
    ON p.supplier_id = s.supplier_id

LEFT JOIN (
    SELECT
        od.product_id,

        COUNT(DISTINCT od.order_id) AS total_orders,

        COUNT(od.order_detail_id) AS total_order_lines,

        SUM(od.quantity) AS total_quantity_sold,

        SUM(od.line_total) AS total_revenue,

        ROUND(AVG(od.unit_price), 2) AS average_selling_price,

        SUM(
            od.line_total - (od.quantity * p2.cost)
        ) AS estimated_gross_profit

    FROM retail.order_details AS od

    INNER JOIN retail.orders AS o
        ON od.order_id = o.order_id

    INNER JOIN retail.products AS p2
        ON od.product_id = p2.product_id

    WHERE o.is_deleted = FALSE
      AND p2.is_deleted = FALSE

    GROUP BY
        od.product_id

) AS pm
    ON p.product_id = pm.product_id

WHERE p.is_deleted = FALSE;


-- =========================================================
-- VIEW 3: CUSTOMER ANALYTICS
-- PURPOSE:
-- Customer purchase behavior and order history.
-- Excludes soft-deleted customers and orders.
-- Customers without orders are retained.
-- =========================================================

CREATE OR REPLACE VIEW retail.vw_customer_analytics AS
SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.phone,
    c.city,
    c.state,
    c.gender,

    COALESCE(o.total_orders, 0) AS total_orders,

    COALESCE(o.delivered_orders, 0) AS delivered_orders,

    COALESCE(o.cancelled_orders, 0) AS cancelled_orders,

    COALESCE(o.total_spent, 0) AS total_spent,

    COALESCE(o.average_order_value, 0) AS average_order_value,

    o.first_order_date,
    o.last_order_date,

    c.created_at AS customer_created_at,
    c.updated_at AS customer_updated_at

FROM retail.customers AS c

LEFT JOIN (
    SELECT
        customer_id,

        COUNT(*) AS total_orders,

        COUNT(*) FILTER (
            WHERE order_status = 'Delivered'
        ) AS delivered_orders,

        COUNT(*) FILTER (
            WHERE order_status = 'Cancelled'
        ) AS cancelled_orders,

        SUM(total_amount) AS total_spent,

        ROUND(AVG(total_amount), 2) AS average_order_value,

        MIN(order_date) AS first_order_date,

        MAX(order_date) AS last_order_date

    FROM retail.orders

    WHERE is_deleted = FALSE

    GROUP BY
        customer_id

) AS o
    ON c.customer_id = o.customer_id

WHERE c.is_deleted = FALSE;


-- =========================================================
-- VIEW 4: STORE PERFORMANCE
-- PURPOSE:
-- Store-level order and revenue performance.
-- Excludes soft-deleted orders.
-- Includes stores with zero orders.
-- =========================================================

CREATE OR REPLACE VIEW retail.vw_store_performance AS
SELECT
    s.store_id,
    s.store_name,
    s.city,
    s.state,
    s.region,
    s.is_active,

    COUNT(o.order_id) AS total_orders,

    COUNT(o.order_id) FILTER (
        WHERE o.order_status = 'Delivered'
    ) AS delivered_orders,

    COUNT(o.order_id) FILTER (
        WHERE o.order_status = 'Cancelled'
    ) AS cancelled_orders,

    COALESCE(
        SUM(o.total_amount),
        0
    ) AS total_revenue,

    COALESCE(
        SUM(o.total_amount) FILTER (
            WHERE o.order_status = 'Delivered'
        ),
        0
    ) AS delivered_revenue,

    ROUND(AVG(o.total_amount), 2) AS average_order_value,

    MIN(o.order_date) AS first_order_date,

    MAX(o.order_date) AS latest_order_date

FROM retail.stores AS s

LEFT JOIN retail.orders AS o
    ON s.store_id = o.store_id
    AND o.is_deleted = FALSE

GROUP BY
    s.store_id,
    s.store_name,
    s.city,
    s.state,
    s.region,
    s.is_active;


-- =========================================================
-- VIEW 5: RETURNS ANALYSIS
-- PURPOSE:
-- Return details with product, category and customer data.
-- =========================================================

CREATE OR REPLACE VIEW retail.vw_returns_analysis AS
SELECT
    r.return_id,
    r.order_detail_id,

    o.order_id,
    o.order_date,
    o.order_status,

    od.product_id,
    p.product_name,

    c.category_name,

    o.customer_id,
    cu.customer_name,

    r.return_date,
    r.return_quantity,

    od.quantity AS original_order_quantity,

    r.return_reason,
    r.return_status,

    od.unit_price,

    ROUND(
        r.return_quantity * od.unit_price,
        2
    ) AS returned_item_value,

    r.updated_at AS return_updated_at

FROM retail.returns AS r

INNER JOIN retail.order_details AS od
    ON r.order_detail_id = od.order_detail_id

INNER JOIN retail.orders AS o
    ON od.order_id = o.order_id

INNER JOIN retail.products AS p
    ON od.product_id = p.product_id

INNER JOIN retail.categories AS c
    ON p.category_id = c.category_id

INNER JOIN retail.customers AS cu
    ON o.customer_id = cu.customer_id;


-- =========================================================
-- SECTION 6: VIEW EXISTENCE VALIDATION
-- Expected: 5 rows
-- =========================================================

SELECT
    schemaname,
    viewname
FROM pg_views
WHERE schemaname = 'retail'
  AND viewname IN (
      'vw_sales_summary',
      'vw_product_performance',
      'vw_customer_analytics',
      'vw_store_performance',
      'vw_returns_analysis'
  )
ORDER BY
    viewname;


-- =========================================================
-- SECTION 7: VIEW ROW COUNT VALIDATION
-- Expected:
-- Product performance : 5,000
-- Customer analytics  : 50,000
-- Store performance   : 50
-- Returns analysis    : 10,000
-- Sales summary       : Depends on date/store/status groups
-- =========================================================

SELECT
    'vw_sales_summary' AS view_name,
    COUNT(*) AS row_count
FROM retail.vw_sales_summary

UNION ALL

SELECT
    'vw_product_performance',
    COUNT(*)
FROM retail.vw_product_performance

UNION ALL

SELECT
    'vw_customer_analytics',
    COUNT(*)
FROM retail.vw_customer_analytics

UNION ALL

SELECT
    'vw_store_performance',
    COUNT(*)
FROM retail.vw_store_performance

UNION ALL

SELECT
    'vw_returns_analysis',
    COUNT(*)
FROM retail.vw_returns_analysis

ORDER BY
    view_name;


-- =========================================================
-- SECTION 8: END OF ANALYTICAL VIEWS SCRIPT
-- =========================================================
