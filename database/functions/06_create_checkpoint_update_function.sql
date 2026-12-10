
CREATE OR REPLACE FUNCTION audit.update_etl_checkpoint(
    p_source_schema TEXT,
    p_source_table TEXT,
    p_last_updated_at TIMESTAMPTZ,
    p_last_primary_key BIGINT
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_last_updated_at IS NULL OR p_last_primary_key IS NULL THEN
        RAISE EXCEPTION 'Checkpoint values cannot be NULL';
    END IF;

    UPDATE audit.etl_checkpoints
    SET
        last_updated_at = p_last_updated_at,
        last_primary_key = p_last_primary_key,
        last_successful_run = clock_timestamp(),
        updated_at = clock_timestamp()
    WHERE source_schema = p_source_schema
      AND source_table = p_source_table
      AND (p_last_updated_at, p_last_primary_key)
          >= (last_updated_at, last_primary_key);

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Checkpoint not found or supplied cursor is older than current checkpoint: %.%',
            p_source_schema,
            p_source_table;
    END IF;
END;
$$;
