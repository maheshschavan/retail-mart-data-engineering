
-- ============================================
-- RETAILMART: ORDER DETAILS
-- Approximately 500,000 records
-- ============================================



INSERT INTO retail.order_details (
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount
)
SELECT
    o.order_id,
    ((o.order_id * 3 + lines.line_number * 997 - 1) % 5000) + 1,
    1 + ((o.order_id + lines.line_number) % 5),
    p.price,
    ROUND(
        (
            (1 + ((o.order_id + lines.line_number) % 5))
            * p.price
            * CASE
                WHEN o.order_id % 20 = 0 THEN 0.15
                WHEN o.order_id % 10 = 0 THEN 0.10
                WHEN o.order_id % 5 = 0 THEN 0.05
                ELSE 0.00
            END
        )::NUMERIC,
        2
    )
FROM retail.orders o
CROSS JOIN LATERAL generate_series(
    1,
    1 + (o.order_id % 3)::INTEGER
) AS lines(line_number)
JOIN retail.products p
    ON p.product_id =
       ((o.order_id * 3 + lines.line_number * 997 - 1) % 5000) + 1;


-- Update order totals from generated order details
UPDATE retail.orders o
SET total_amount = totals.order_total
FROM (
    SELECT
        order_id,
        SUM(line_total) AS order_total
    FROM retail.order_details
    GROUP BY order_id
) totals
WHERE o.order_id = totals.order_id;

-- Verify
SELECT COUNT(*) AS total_order_details
FROM retail.order_details;

SELECT
    order_id,
    COUNT(*) AS product_lines,
    SUM(line_total) AS calculated_order_total
FROM retail.order_details
GROUP BY order_id
ORDER BY order_id
LIMIT 10;
