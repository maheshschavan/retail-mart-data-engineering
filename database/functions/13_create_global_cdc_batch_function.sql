
-- ============================================================
-- Project: RetailMart
-- Phase: 6.6 - Global CDC Extraction
-- File: 13_create_global_cdc_batch_function.sql
-- Purpose: Extract all CDC events using one global cursor
-- ============================================================

CREATE OR REPLACE FUNCTION audit.get_global_cdc_batch(
    p_last_audit_id BIGINT DEFAULT 0,
    p_batch_size INTEGER DEFAULT 10000
)
RETURNS TABLE (
    audit_id BIGINT,
    operation TEXT,
    source_schema TEXT,
    source_table TEXT,
    record_id TEXT,
    old_data JSONB,
    new_data JSONB,
    changed_at TIMESTAMPTZ,
    changed_by TEXT
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_last_audit_id IS NULL OR p_last_audit_id < 0 THEN
        RAISE EXCEPTION
            'Audit checkpoint must be non-negative';
    END IF;

    IF p_batch_size < 1 OR p_batch_size > 100000 THEN
        RAISE EXCEPTION
            'Batch size must be between 1 and 100000';
    END IF;

    RETURN QUERY
    SELECT
        a.audit_id,
        a.operation::TEXT,
        a.schema_name::TEXT,
        a.table_name::TEXT,
        a.record_id,
        a.old_data,
        a.new_data,
        a.changed_at,
        a.changed_by::TEXT
    FROM audit.audit_log AS a
    WHERE a.schema_name = 'retail'
      AND a.table_name IN (
          'customers',
          'categories',
          'suppliers',
          'stores',
          'products',
          'orders',
          'order_details',
          'payments',
          'inventory',
          'returns'
      )
      AND a.audit_id > p_last_audit_id
    ORDER BY a.audit_id
    LIMIT p_batch_size;
END;
$$;

-- Verify function creation
SELECT
    routine_schema,
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'audit'
  AND routine_name = 'get_global_cdc_batch';
