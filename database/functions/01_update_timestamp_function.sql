
-- =========================================================
-- RETAILMART
-- PHASE 6.2: AUTOMATIC UPDATED_AT FUNCTION
-- =========================================================

CREATE OR REPLACE FUNCTION retail.update_updated_at_column()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := clock_timestamp();

    RETURN NEW;
END;
$$;

-- =========================================================
-- END OF UPDATED_AT FUNCTION
-- =========================================================
