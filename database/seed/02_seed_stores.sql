
-- ============================================
-- RETAILMART: STORE MASTER DATA
-- Target: 50 records
-- ============================================

WITH city_data AS (
    SELECT *
    FROM (
        VALUES
            ('Mumbai', 'Maharashtra', 'West'),
            ('Pune', 'Maharashtra', 'West'),
            ('Nagpur', 'Maharashtra', 'West'),
            ('Nashik', 'Maharashtra', 'West'),
            ('Chhatrapati Sambhajinagar', 'Maharashtra', 'West'),
            ('Delhi', 'Delhi', 'North'),
            ('Jaipur', 'Rajasthan', 'North'),
            ('Lucknow', 'Uttar Pradesh', 'North'),
            ('Chandigarh', 'Chandigarh', 'North'),
            ('Dehradun', 'Uttarakhand', 'North'),
            ('Bengaluru', 'Karnataka', 'South'),
            ('Chennai', 'Tamil Nadu', 'South'),
            ('Hyderabad', 'Telangana', 'South'),
            ('Kochi', 'Kerala', 'South'),
            ('Coimbatore', 'Tamil Nadu', 'South'),
            ('Kolkata', 'West Bengal', 'East'),
            ('Bhubaneswar', 'Odisha', 'East'),
            ('Patna', 'Bihar', 'East'),
            ('Guwahati', 'Assam', 'East'),
            ('Ranchi', 'Jharkhand', 'East')
    ) AS locations(city, state, region)
),
numbered_cities AS (
    SELECT
        ROW_NUMBER() OVER () AS city_number,
        city,
        state,
        region
    FROM city_data
)
INSERT INTO retail.stores (
    store_name,
    city,
    state,
    region
)
SELECT
    'RetailMart ' || city || ' ' || LPAD(store_number::TEXT, 2, '0'),
    city,
    state,
    region
FROM generate_series(1, 50) AS g(store_number)
JOIN numbered_cities
    ON city_number = ((store_number - 1) % 20) + 1;

-- Verify
SELECT COUNT(*) AS total_stores
FROM retail.stores;

SELECT *
FROM retail.stores
WHERE city = 'Chhatrapati Sambhajinagar'
ORDER BY store_id;
