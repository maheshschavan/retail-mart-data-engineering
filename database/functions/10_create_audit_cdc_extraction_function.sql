
CREATE OR REPLACE FUNCTION audit.get_cdc_events(
    p_source_table TEXT,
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
    IF p_source_table IS NULL OR
       LOWER(p_source_table) NOT IN (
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
       ) THEN
        RAISE EXCEPTION 'Unsupported source table: %',
            p_source_table;
    END IF;

    IF p_last_audit_id IS NULL OR p_last_audit_id < 0 THEN
        RAISE EXCEPTION 'Audit checkpoint must be non-negative';
    END IF;

    IF p_batch_size < 1 OR p_batch_size > 100000 THEN
        RAISE EXCEPTION 'Batch size must be between 1 and 100000';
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
      AND a.table_name = LOWER(p_source_table)
      AND a.audit_id > p_last_audit_id
    ORDER BY a.audit_id
    LIMIT p_batch_size;
END;
$$;
