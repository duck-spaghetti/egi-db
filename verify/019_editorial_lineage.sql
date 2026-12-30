-- Verify egi_catalogue:019_editorial_lineage
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/verify_visitor_triggers.sql
DO $$
DECLARE fn regprocedure;
BEGIN
    IF position('019_editorial_lineage:f0675aac175556a72c318a6de4999ab9df89b8af'
        IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0
        OR position('catalogue.trace_release(rid,true)' IN pg_get_functiondef('catalogue.release_evidence'::regproc))=0
        OR position('catalogue.trace_release(rid,false)' IN pg_get_functiondef('catalogue.release_origins'::regproc))=0
        OR position('cards.decide(rev,base,' IN pg_get_functiondef('catalogue.corrected'::regproc))=0
        OR position('d.value=target.value' IN pg_get_functiondef('cards.decide'::regproc))=0
        OR access.visible_text(E' \t\r\n') OR NOT access.visible_text('è')
    THEN RAISE EXCEPTION 'Missing editorial lineage safeguard'; END IF;
    FOREACH fn IN ARRAY ARRAY['api.preparation_rename'::regproc,'api.sync_stage'::regproc,
            'api.evidence_begin'::regproc] LOOP
        IF position('access.visible_text(' IN pg_get_functiondef(fn))=0
           OR NOT (SELECT prosecdef FROM pg_proc WHERE oid=fn)
        THEN RAISE EXCEPTION 'Missing input check for %',fn; END IF;
    END LOOP;
    FOREACH fn IN ARRAY ARRAY['catalogue.trace_release(uuid,boolean)'::regprocedure,
            'access.visible_text(text)'::regprocedure] LOOP
        IF EXISTS(SELECT FROM pg_roles WHERE rolname ~ '^egi_' AND rolname<>'egi_core_owner'
            AND NOT rolcanlogin AND has_function_privilege(oid,fn,'EXECUTE'))
            OR (SELECT prosecdef OR proowner<>'egi_core_owner'::regrole FROM pg_proc WHERE oid=fn)
        THEN RAISE EXCEPTION 'Invalid private routine permissions %',fn; END IF;
    END LOOP;
END $$;
ROLLBACK;
