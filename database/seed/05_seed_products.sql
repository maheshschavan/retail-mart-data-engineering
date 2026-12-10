
-- ============================================
-- RETAILMART: PRODUCT MASTER DATA
-- Target: 5,000 records
-- ============================================

WITH product_source AS (
    SELECT
        g AS product_number,

        (ARRAY[
            'Wireless', 'Premium', 'Classic',
            'Smart', 'Digital', 'Portable',
            'Advanced', 'Modern', 'Eco Friendly',
            'Professional', 'Compact', 'Luxury'
        ])[((g - 1) % 12) + 1]
        || ' '
        ||
        (ARRAY[
            'Product', 'Device', 'Accessory',
            'Collection', 'Essential',
            'Series', 'Item', 'Solution'
        ])[(((g - 1) / 12) % 8) + 1]
        || ' '
        || LPAD(g::TEXT, 4, '0') AS product_name,

        ((g - 1) % 20) + 1 AS category_id,

        ((g * 7 - 1) % 500) + 1 AS supplier_id,

        (ARRAY[
            'RetailMart Select', 'Nova', 'PrimeTech',
            'UrbanStyle', 'HomePro', 'DailyChoice',
            'Elite', 'SmartLife', 'FreshWay',
            'Classic India'
        ])[((g - 1) % 10) + 1] AS brand,

        ROUND(
            (100 + ((g * 7919) % 4990000) / 100.0)::NUMERIC,
            2
        ) AS price

    FROM generate_series(1, 5000) AS g
)
INSERT INTO retail.products (
    product_name,
    category_id,
    supplier_id,
    brand,
    price,
    cost
)
SELECT
    product_name,
    category_id,
    supplier_id,
    brand,
    price,
    ROUND(
        price * (
            0.45 + ((product_number % 35) / 100.0)
        ),
        2
    )
FROM product_source;

-- Verify
SELECT COUNT(*) AS total_products
FROM retail.products;

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    p.brand,
    p.price,
    p.cost
FROM retail.products p
JOIN retail.categories c
    ON p.category_id = c.category_id
JOIN retail.suppliers s
    ON p.supplier_id = s.supplier_id
ORDER BY p.product_id
LIMIT 10;
