
CREATE TABLE IF NOT EXISTS audit.etl_checkpoints (
    checkpoint_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    source_schema VARCHAR(100) NOT NULL,
    source_table VARCHAR(100) NOT NULL,

    last_updated_at TIMESTAMPTZ NOT NULL
        DEFAULT '1970-01-01 00:00:00+00',

    last_primary_key BIGINT NOT NULL DEFAULT -1,

    last_successful_run TIMESTAMPTZ,

    updated_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_etl_checkpoint_table
        UNIQUE (source_schema, source_table)
);



INSERT INTO audit.etl_checkpoints (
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