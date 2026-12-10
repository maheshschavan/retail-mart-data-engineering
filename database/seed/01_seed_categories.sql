
-- ============================================
-- RETAILMART: CATEGORY MASTER DATA
-- Target: 20 records
-- ============================================

INSERT INTO retail.categories (category_name)
SELECT category_name
FROM (
    VALUES
        ('Electronics'),
        ('Fashion'),
        ('Groceries'),
        ('Home Appliances'),
        ('Furniture'),
        ('Beauty'),
        ('Personal Care'),
        ('Sports'),
        ('Books'),
        ('Toys'),
        ('Footwear'),
        ('Kitchen'),
        ('Automotive'),
        ('Stationery'),
        ('Jewellery'),
        ('Baby Products'),
        ('Pet Supplies'),
        ('Health'),
        ('Accessories'),
        ('Garden')
) AS category_data(category_name)
ON CONFLICT (category_name) DO NOTHING;

-- Verify
SELECT COUNT(*) AS total_categories
FROM retail.categories;

SELECT *
FROM retail.categories
ORDER BY category_id;
