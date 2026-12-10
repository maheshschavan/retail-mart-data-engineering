
-- ============================================================
-- Project: RetailMart - End-to-End Data Engineering Platform
-- Phase: 6.6 - Unified Change Data Capture (CDC)
-- File: 11_create_global_cdc_checkpoint.sql
-- Purpose: Create and initialize a global CDC checkpoint
-- ============================================================

-- Step 1: Create global CDC checkpoint table

CREATE TABLE IF NOT EXISTS audit.cdc_global_checkpoint (
    checkpoint_id SMALLINT PRIMARY KEY DEFAULT 1
        CHECK (checkpoint_id = 1),

    last_audit_id BIGINT NOT NULL DEFAULT 0,

    last_successful_run TIMESTAMPTZ,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);

-- Step 2: Initialize the global checkpoint

INSERT INTO audit.cdc_global_checkpoint (
    checkpoint_id,
    last_audit_id
)
VALUES (
    1,
    0
)
ON CONFLICT (checkpoint_id)
DO NOTHING;

-- Step 3: Verify checkpoint table structure

SELECT
    column_name,
    data_type,
    column_default,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'audit'
  AND table_name = 'cdc_global_checkpoint'
ORDER BY ordinal_position;

-- Step 4: Verify initialized checkpoint

SELECT
    checkpoint_id,
    last_audit_id,
    last_successful_run,
    updated_at
FROM audit.cdc_global_checkpoint;
