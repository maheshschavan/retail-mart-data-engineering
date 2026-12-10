
-- ============================================
-- RETAILMART: CUSTOMER MASTER DATA
-- Target: 50,000 records
-- ============================================

WITH customer_source AS (
    SELECT
        g AS customer_number,

        (ARRAY[
            'Aarav', 'Vivaan', 'Aditya', 'Arjun',
            'Sai', 'Rohan', 'Rahul', 'Amit',
            'Priya', 'Ananya', 'Diya', 'Isha',
            'Sneha', 'Neha', 'Pooja', 'Kavya',
            'Meera', 'Asha', 'Sanjay', 'Kiran'
        ])[((g * 7) % 20) + 1] AS first_name,

        (ARRAY[
            'Sharma', 'Patil', 'Deshmukh', 'Joshi',
            'Kulkarni', 'Verma', 'Gupta', 'Singh',
            'Reddy', 'Iyer', 'Nair', 'Khan',
            'Mehta', 'Shah', 'Chavan', 'Pawar',
            'Jadhav', 'More', 'Mishra', 'Rao'
        ])[((g * 11) % 20) + 1] AS last_name,

        (ARRAY[
            'Mumbai', 'Pune', 'Nagpur', 'Nashik',
            'Chhatrapati Sambhajinagar', 'Delhi',
            'Jaipur', 'Lucknow', 'Bengaluru',
            'Chennai', 'Hyderabad', 'Kochi',
            'Kolkata', 'Bhubaneswar', 'Patna',
            'Guwahati', 'Surat', 'Ahmedabad',
            'Indore', 'Bhopal'
        ])[((g - 1) % 20) + 1] AS city,

        (ARRAY[
            'Maharashtra', 'Maharashtra', 'Maharashtra',
            'Maharashtra', 'Maharashtra', 'Delhi',
            'Rajasthan', 'Uttar Pradesh', 'Karnataka',
            'Tamil Nadu', 'Telangana', 'Kerala',
            'West Bengal', 'Odisha', 'Bihar',
            'Assam', 'Gujarat', 'Gujarat',
            'Madhya Pradesh', 'Madhya Pradesh'
        ])[((g - 1) % 20) + 1] AS state,

        CASE
            WHEN g % 100 < 49 THEN 'Male'
            WHEN g % 100 < 98 THEN 'Female'
            ELSE 'Other'
        END AS gender,

        TIMESTAMPTZ '2025-01-01 00:00:00+05:30'
        + ((g * 7919) % 63072000) * INTERVAL '1 second'
        AS created_at

    FROM generate_series(1, 50000) AS g
)
INSERT INTO retail.customers (
    customer_name,
    email,
    phone,
    city,
    state,
    gender,
    created_at,
    updated_at
)
SELECT
    first_name || ' ' || last_name,
    'customer' || customer_number || '@retailmart.example',
    '9' || LPAD(customer_number::TEXT, 9, '0'),
    city,
    state,
    gender,
    created_at,
    created_at + ((customer_number % 30) * INTERVAL '1 day')
FROM customer_source;

-- Verify
SELECT COUNT(*) AS total_customers
FROM retail.customers;

SELECT *
FROM retail.customers
ORDER BY customer_id
LIMIT 10;
