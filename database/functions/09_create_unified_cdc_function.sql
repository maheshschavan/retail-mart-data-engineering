
-- ============================================================
-- Project: RetailMart - End-to-End Data Engineering Platform
-- Phase: 6.6 - Unified CDC Extraction
-- File: 09_create_unified_cdc_function.sql
-- Purpose: Extract INSERT, UPDATE and DELETE changes
-- ============================================================

CREATE OR REPLACE FUNCTION audit.get_unified_cdc_batch(
    p_source_table TEXT,
    p_last_updated_at TIMESTAMPTZ
        DEFAULT '1970-01-01 00:00:00+00',
    p_last_primary_key BIGINT DEFAULT -1,
    p_last_audit_id BIGINT DEFAULT 0,
    p_batch_size INTEGER DEFAULT 10000
)
RETURNS TABLE (
    change_type TEXT,
    source_table TEXT,
    record_id TEXT,
    change_data JSONB,
    change_timestamp TIMESTAMPTZ,
    data_cursor_updated_at TIMESTAMPTZ,
    data_cursor_primary_key BIGINT,
    audit_cursor_id BIGINT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_primary_key_column TEXT;
    v_data_limit INTEGER;
    v_delete_limit INTEGER;
BEGIN
    v_primary_key_column :=
        CASE LOWER(p_source_table)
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
        RAISE EXCEPTION 'Unsupported source table: %', p_source_table;
    END IF;

    IF p_last_updated_at IS NULL
       OR p_last_primary_key IS NULL
       OR p_last_audit_id IS NULL THEN
        RAISE EXCEPTION 'CDC checkpoints cannot be NULL';
    END IF;

    IF p_last_audit_id < 0 THEN
        RAISE EXCEPTION 'Audit checkpoint cannot be negative';
    END IF;

    IF p_batch_size < 1 OR p_batch_size > 100000 THEN
        RAISE EXCEPTION 'Batch size must be between 1 and 100000';
    END IF;

    v_data_limit := p_batch_size / 2;
    v_delete_limit := p_batch_size - v_data_limit;

    RETURN QUERY EXECUTE FORMAT(
        'SELECT
            CASE
                WHEN t.created_at = t.updated_at
                    THEN ''INSERT''
                ELSE ''UPDATE''
            END::TEXT,
            %L::TEXT,
            t.%I::TEXT,
            TO_JSONB(t),
            t.updated_at,
            t.updated_at,
            t.%I::BIGINT,
            NULL::BIGINT
         FROM retail.%I AS t
         WHERE (t.updated_at, t.%I::BIGINT) > ($1, $2)
         ORDER BY t.updated_at, t.%I
         LIMIT $3',
        LOWER(p_source_table),
        v_primary_key_column,
        v_primary_key_column,
        LOWER(p_source_table),
        v_primary_key_column,
        v_primary_key_column
    )
    USING p_last_updated_at, p_last_primary_key, v_data_limit;

    RETURN QUERY
    SELECT
        'DELETE'::TEXT,
        a.table_name::TEXT,
        a.record_id,
        a.old_data,
        a.changed_at,
        NULL::TIMESTAMPTZ,
        NULL::BIGINT,
        a.audit_id
    FROM audit.audit_log AS a
    WHERE a.schema_name = 'retail'
      AND a.table_name = LOWER(p_source_table)
      AND a.operation = 'DELETE'
      AND a.audit_id > p_last_audit_id
    ORDER BY a.audit_id
    LIMIT v_delete_limit;
END;
$$;
