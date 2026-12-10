
-- =========================================================
-- RETAILMART
-- PHASE 6.1: AUDIT INFRASTRUCTURE
-- Database: retailmart_db
-- Schema: audit
-- =========================================================

-- Create audit schema
CREATE SCHEMA IF NOT EXISTS audit;

-- Create central audit log table
CREATE TABLE IF NOT EXISTS audit.audit_log (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    schema_name VARCHAR(100) NOT NULL,

    table_name VARCHAR(100) NOT NULL,

    operation VARCHAR(10) NOT NULL
        CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),

    record_id TEXT NOT NULL,

    old_data JSONB,

    new_data JSONB,

    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    changed_by VARCHAR(150) NOT NULL DEFAULT CURRENT_USER
);

-- Index for filtering audit history by table
CREATE INDEX IF NOT EXISTS idx_audit_log_table_name
    ON audit.audit_log (table_name);

-- Index for filtering by record
CREATE INDEX IF NOT EXISTS idx_audit_log_record_id
    ON audit.audit_log (table_name, record_id);

-- Index for time-based audit queries
CREATE INDEX IF NOT EXISTS idx_audit_log_changed_at
    ON audit.audit_log (changed_at);

-- Index for operation-based filtering
CREATE INDEX IF NOT EXISTS idx_audit_log_operation
    ON audit.audit_log (operation);

-- =========================================================
-- END OF PHASE 6.1
-- =========================================================
