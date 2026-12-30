-- Deploy egi_catalogue:014_adapter_baseline
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
-- Native structural rehearsals have no registry and must never attest.
DO $$
BEGIN
    IF to_regclass('sqitch.changes') IS NOT NULL THEN
        GRANT USAGE ON SCHEMA sqitch TO egi_core_owner;
        GRANT SELECT (project, change, change_id, committed_at) ON sqitch.changes TO egi_core_owner;
    END IF;
END $$;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/operations/adapter_baseline.sql
\ir ../sql/operations/adapter_permissions.sql
COMMIT;
