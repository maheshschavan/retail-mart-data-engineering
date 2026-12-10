
-- =========================================================
-- RETAILMART: AUDIT TRIGGER FUNCTIONAL TEST
-- Tests: INSERT, UPDATE, DELETE
-- IMPORTANT: Entire test is rolled back
-- =========================================================

BEGIN;

DO $$
DECLARE
    v_category_id BIGINT;
BEGIN
    -- 1. INSERT test record
    INSERT INTO retail.categories (category_name)
    VALUES ('AUDIT_TRIGGER_TEST_TEMP')
    RETURNING category_id INTO v_category_id;

    -- 2. UPDATE test record
    UPDATE retail.categories
    SET category_name = 'AUDIT_TRIGGER_TEST_UPDATED'
    WHERE category_id = v_category_id;

    -- 3. DELETE test record
    DELETE FROM retail.categories
    WHERE category_id = v_category_id;

    RAISE NOTICE 'Audit test completed for category_id: %',
        v_category_id;
END $$;


-- =========================================================
-- VERIFY AUDIT LOG ENTRIES
-- Expected: 3 rows
-- =========================================================

SELECT
    audit_id,
    table_name,
    operation,
    record_id,
    old_data ->> 'category_name' AS old_category_name,
    new_data ->> 'category_name' AS new_category_name,
    changed_at,
    changed_by
FROM audit.audit_log
WHERE table_name = 'categories'
  AND (
      old_data ->> 'category_name' IN (
          'AUDIT_TRIGGER_TEST_TEMP',
          'AUDIT_TRIGGER_TEST_UPDATED'
      )
      OR
      new_data ->> 'category_name' IN (
          'AUDIT_TRIGGER_TEST_TEMP',
          'AUDIT_TRIGGER_TEST_UPDATED'
      )
  )
ORDER BY audit_id;


-- =========================================================
-- END TEST AND RESTORE DATABASE
-- =========================================================

ROLLBACK;
