-- Run after all SQL and multi-connection tests have exited. A denied
-- resolve cannot count because permissions are checked before entering
-- the implementation. The ACL contract separately tests every denial.
DO $$
DECLARE missing text[]; total int;
BEGIN
    SELECT array_agg(p.proname ORDER BY p.proname) FILTER(WHERE coalesce(s.calls,0)=0
        -- A native installation must raise 55000. PostgreSQL counts completed calls only.
        AND (p.proname<>'adapter_baseline' OR to_regclass('sqitch.changes') IS NOT NULL)),count(*)
    INTO missing,total FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
    LEFT JOIN pg_stat_user_functions s ON s.funcid=p.oid WHERE n.nspname='api'
        AND p.proname NOT IN ('restore_close','restore_open');
    IF missing IS NOT NULL OR total<>163 THEN
        RAISE EXCEPTION 'Missing runtime evidence (% entrypoints): %',total,missing;
    END IF;
END $$;
SELECT count(*) AS executed_api_routines FROM pg_stat_user_functions WHERE schemaname='api' AND calls>0;

-- The recovery contract deliberately never closes the original database.
\connect egi_restored
DO $$
BEGIN
    IF (SELECT count(*) FROM pg_stat_user_functions WHERE schemaname='api' AND calls>0
        AND funcname IN ('restore_close','restore_open'))<>2 THEN
        RAISE EXCEPTION 'Missing restore coverage in the recovered database';
    END IF;
END $$;
SELECT 'PASS ordinary and recovery coverage for this installation mode' AS coverage;
