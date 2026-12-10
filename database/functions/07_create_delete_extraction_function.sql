
CREATE OR REPLACE FUNCTION audit.get_deleted_records(
    p_last_audit_id BIGINT DEFAULT 0,
    p_batch_size INTEGER DEFAULT 10000
)
RETURNS TABLE (
    audit_id BIGINT,
    schema_name VARCHAR(100),
    table_name VARCHAR(100),
    record_id TEXT,
    old_data JSONB,
    deleted_at TIMESTAMPTZ,
    deleted_by VARCHAR(150)
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_last_audit_id IS NULL OR p_last_audit_id < 0 THEN
        RAISE EXCEPTION 'Audit ID checkpoint must be non-negative';
    END IF;

    IF p_batch_size < 1 OR p_batch_size > 100000 THEN
        RAISE EXCEPTION 'Batch size must be between 1 and 100000';
    END IF;

    RETURN QUERY
    SELECT
        a.audit_id,
        a.schema_name,
        a.table_name,
        a.record_id,
        a.old_data,
        a.changed_at,
        a.changed_by
    FROM audit.audit_log AS a
    WHERE a.operation = 'DELETE'
      AND a.audit_id > p_last_audit_id
    ORDER BY a.audit_id
    LIMIT p_batch_size;
END;
$$;
