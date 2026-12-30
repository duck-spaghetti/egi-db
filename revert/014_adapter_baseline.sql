-- Revert egi_catalogue:014_adapter_baseline
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();
DROP FUNCTION api.adapter_baseline();
RESET ROLE;
DO $$
BEGIN
    IF to_regclass('sqitch.changes') IS NOT NULL THEN
        REVOKE SELECT (project, change, change_id, committed_at) ON sqitch.changes FROM egi_core_owner;
        REVOKE USAGE ON SCHEMA sqitch FROM egi_core_owner;
    END IF;
END $$;
COMMIT;
