-- Verify egi_catalogue:014_adapter_baseline
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_proc WHERE oid='api.adapter_baseline()'::regprocedure
        AND prosecdef AND provolatile='s' AND proowner='egi_core_owner'::regrole
        AND pg_get_function_result(oid)='TABLE(project text, terminal_change text, change_id text)')
        OR has_function_privilege('public','api.adapter_baseline()','EXECUTE') THEN
        RAISE EXCEPTION 'Invalid adapter attestation';
    END IF;
    IF to_regclass('sqitch.changes') IS NOT NULL THEN
        PERFORM project,change,change_id,committed_at FROM sqitch.changes LIMIT 0;
    END IF;
END $$;
ROLLBACK;
