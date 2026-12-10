
-- ============================================================
-- Project: RetailMart
-- Phase: 6.6 - CDC Baseline Tracking
-- File: 14_create_cdc_baseline_tracking.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS audit.cdc_baseline_tracking (
    baseline_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    source_schema VARCHAR(100) NOT NULL,
    source_table VARCHAR(100) NOT NULL,

    baseline_status VARCHAR(30) NOT NULL
        DEFAULT 'PENDING'
        CHECK (
            baseline_status IN (
                'PENDING',
                'IN_PROGRESS',
                'COMPLETED',
                'FAILED'
            )
        ),

    baseline_started_at TIMESTAMPTZ,
    baseline_completed_at TIMESTAMPTZ,

    audit_boundary_id BIGINT,

    total_records BIGINT,

    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_cdc_baseline_table
        UNIQUE (source_schema, source_table)
);

INSERT INTO audit.cdc_baseline_tracking (
    source_schema,
    source_table
)
VALUES
    ('retail', 'customers'),
    ('retail', 'categories'),
    ('retail', 'suppliers'),
    ('retail', 'stores'),
    ('retail', 'products'),
    ('retail', 'orders'),
    ('retail', 'order_details'),
    ('retail', 'payments'),
    ('retail', 'inventory'),
    ('retail', 'returns')
ON CONFLICT (source_schema, source_table)
DO NOTHING;

SELECT
    source_schema,
    source_table,
    baseline_status,
    audit_boundary_id,
    total_records
FROM audit.cdc_baseline_tracking
ORDER BY source_table;