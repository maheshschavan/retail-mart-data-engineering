
CREATE OR REPLACE FUNCTION retail.get_incremental_records(
    p_table_name TEXT,
    p_last_updated_at TIMESTAMPTZ
        DEFAULT '1970-01-01 00:00:00+00',
    p_last_primary_key BIGINT DEFAULT -1,
    p_batch_size INTEGER DEFAULT 10000
)
RETURNS TABLE (
    record_data JSONB,
    cursor_updated_at TIMESTAMPTZ,
    cursor_primary_key BIGINT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_primary_key_column TEXT;
BEGIN
    v_primary_key_column :=
        CASE LOWER(p_table_name)
            WHEN 'customers' THEN 'customer_id'
            WHEN 'categories' THEN 'category_id'
            WHEN 'suppliers' THEN 'supplier_id'
            WHEN 'stores' THEN 'store_id'
            WHEN 'products' THEN 'product_id'
            WHEN 'orders' THEN 'order_id'
            WHEN 'order_details' THEN 'order_detail_id'
            WHEN 'payments' THEN 'payment_id'
            WHEN 'inventory' THEN 'inventory_id'
            WHEN 'returns' THEN 'return_id'
            ELSE NULL
        END;

    IF v_primary_key_column IS NULL THEN
        RAISE EXCEPTION 'Unsupported table: %', p_table_name;
    END IF;

    IF p_last_updated_at IS NULL OR p_last_primary_key IS NULL THEN
        RAISE EXCEPTION 'Checkpoint values cannot be NULL';
    END IF;

    IF p_batch_size < 1 OR p_batch_size > 100000 THEN
        RAISE EXCEPTION 'Batch size must be between 1 and 100000';
    END IF;

    RETURN QUERY EXECUTE FORMAT(
        'SELECT
            TO_JSONB(t),
            t.updated_at,
            t.%I::BIGINT
         FROM retail.%I AS t
         WHERE (t.updated_at, t.%I::BIGINT) > ($1, $2)
         ORDER BY t.updated_at ASC, t.%I ASC
         LIMIT $3',
        v_primary_key_column,
        LOWER(p_table_name),
        v_primary_key_column,
        v_primary_key_column
    )
    USING
        p_last_updated_at,
        p_last_primary_key,
        p_batch_size;
END;
$$;
