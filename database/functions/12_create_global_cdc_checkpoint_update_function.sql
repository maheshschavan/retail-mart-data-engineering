
-- ============================================================
-- Project: RetailMart
-- Phase: 6.6 - Unified CDC
-- File: 12_create_global_cdc_checkpoint_update_function.sql
-- Purpose: Safely advance the global audit checkpoint
-- ============================================================

CREATE OR REPLACE FUNCTION audit.update_global_cdc_checkpoint(
    p_last_audit_id BIGINT
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN

    IF p_last_audit_id IS NULL OR p_last_audit_id < 0 THEN
        RAISE EXCEPTION
            'Audit checkpoint must be non-negative';
    END IF;

    UPDATE audit.cdc_global_checkpoint
    SET
        last_audit_id = p_last_audit_id,
        last_successful_run = clock_timestamp(),
        updated_at = clock_timestamp()
    WHERE checkpoint_id = 1
      AND p_last_audit_id >= last_audit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Global checkpoint missing or supplied audit ID is older than current checkpoint';
    END IF;

END;
$$;

-- Verify function creation
SELECT
    routine_schema,
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'audit'
  AND routine_name = 'update_global_cdc_checkpoint';
