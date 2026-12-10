
-- ============================================
-- RETAILMART: SUPPLIER MASTER DATA
-- Target: 500 records
-- ============================================

WITH supplier_names AS (
    SELECT
        g AS supplier_number,

        (ARRAY[
            'Apex', 'Global', 'Prime', 'Reliable',
            'Modern', 'National', 'United', 'Metro',
            'Elite', 'Dynamic', 'Royal', 'Smart',
            'Evergreen', 'Pioneer', 'Supreme',
            'Classic', 'Universal', 'Bright',
            'Progressive', 'Future'
        ])[((g - 1) % 20) + 1]
        || ' '
        ||
        (ARRAY[
            'Retail', 'Trading', 'Industries',
            'Distributors', 'Enterprises',
            'Supplies', 'Merchants', 'Products',
            'Corporation', 'Solutions'
        ])[(((g - 1) / 20) % 10) + 1]
        || ' '
        || LPAD(g::TEXT, 3, '0') AS supplier_name

    FROM generate_series(1, 500) AS g
),
supplier_locations AS (
    SELECT
        supplier_number,
        supplier_name,

        (ARRAY[
            'Mumbai', 'Pune', 'Nagpur', 'Nashik',
            'Chhatrapati Sambhajinagar', 'Delhi',
            'Jaipur', 'Lucknow', 'Bengaluru',
            'Chennai', 'Hyderabad', 'Kochi',
            'Kolkata', 'Bhubaneswar', 'Patna',
            'Guwahati', 'Surat', 'Ahmedabad',
            'Indore', 'Bhopal'
        ])[((supplier_number - 1) % 20) + 1] AS city,

        (ARRAY[
            'Maharashtra', 'Maharashtra', 'Maharashtra',
            'Maharashtra', 'Maharashtra', 'Delhi',
            'Rajasthan', 'Uttar Pradesh', 'Karnataka',
            'Tamil Nadu', 'Telangana', 'Kerala',
            'West Bengal', 'Odisha', 'Bihar',
            'Assam', 'Gujarat', 'Gujarat',
            'Madhya Pradesh', 'Madhya Pradesh'
        ])[((supplier_number - 1) % 20) + 1] AS state

    FROM supplier_names
)
INSERT INTO retail.suppliers (
    supplier_name,
    city,
    state,
    email,
    phone
)
SELECT
    supplier_name,
    city,
    state,
    'supplier' || supplier_number || '@retailmart.example',
    '8' || LPAD(supplier_number::TEXT, 9, '0')
FROM supplier_locations;

-- Verify
SELECT COUNT(*) AS total_suppliers
FROM retail.suppliers;

SELECT *
FROM retail.suppliers
ORDER BY supplier_id
LIMIT 10;
