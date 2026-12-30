-- Verify egi_catalogue:017_review_fixes
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/verify_visitor_triggers.sql
DO $$
BEGIN
    IF NOT EXISTS(SELECT FROM pg_index i JOIN pg_class c ON c.oid=i.indexrelid
        JOIN pg_am am ON am.oid=c.relam
        WHERE i.indexrelid=to_regclass('transports.departures_by_stop')
          AND i.indrelid='transports.departures'::regclass
          AND i.indisvalid AND i.indisready AND NOT i.indisunique AND i.indpred IS NULL
          AND am.amname='btree' AND i.indnatts=2 AND i.indnkeyatts=2
          AND pg_get_indexdef(i.indexrelid,1,true)='version_key'
          AND pg_get_indexdef(i.indexrelid,2,true)='stop_id') THEN
        RAISE EXCEPTION 'Invalid departure stop index';
    END IF;
    IF position('017_review_fixes:ad9ae9e16250894b8fe54c94eefd75ec04107a27'
        IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0 THEN
        RAISE EXCEPTION 'Missing adapter prefix 017';
    END IF;
    IF NOT has_function_privilege('egi_intake','api.visitor_submit'::regproc,'EXECUTE')
        OR NOT has_function_privilege('egi_app_editor','api.visitor_admit'::regproc,'EXECUTE')
        OR NOT has_function_privilege('egi_app_editor','api.visitor_evidence'::regproc,'EXECUTE')
        OR has_function_privilege('egi_intake','api.visitor_admit'::regproc,'EXECUTE')
        OR has_function_privilege('egi_transport_reader','api.visitor_evidence'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Invalid visitor grants';
    END IF;
END $$;
ROLLBACK;
