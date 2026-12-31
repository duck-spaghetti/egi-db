-- Verify egi_catalogue:020_retained_decisions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/verify_visitor_triggers.sql
DO $$
DECLARE fn regprocedure;
BEGIN
    IF position('020_retained_decisions:4d472cb80eb825efc35ae5030dea3bd6b4de8e5c'
            IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0
        OR position('catalogue.input_history(' IN pg_get_functiondef('catalogue.check_machine'::regproc))=0
        OR position('catalogue.input_history(' IN pg_get_functiondef('catalogue.trace_release'::regproc))=0
        OR position('catalogue.intake_ready(' IN pg_get_functiondef('catalogue.trace_release'::regproc))=0
        OR position('catalogue.field_history(' IN pg_get_functiondef('catalogue.check_machine'::regproc))=0
        OR position('catalogue.field_history(' IN pg_get_functiondef('catalogue.trace_release'::regproc))=0
        OR position('catalogue.field_history(' IN pg_get_functiondef('api.catalogue_lineage'::regproc))=0
        OR position('catalogue.field_history(' IN pg_get_functiondef('api.catalogue_field_evidence'::regproc))=0
        OR position('access.visible_text(title)' IN pg_get_functiondef('preparation.create_private'::regproc))=0
        OR access.visible_text(U&'\034F\FE0F\+0E0100') OR NOT access.visible_text(U&'\2764\FE0F')
    THEN RAISE EXCEPTION 'Missing retained decision checks'; END IF;
    FOREACH fn IN ARRAY ARRAY['catalogue.field_history(uuid[],boolean)'::regprocedure,
                              'catalogue.input_history(uuid[])'::regprocedure] LOOP
        IF EXISTS(SELECT FROM pg_roles WHERE rolname ~ '^egi_' AND rolname<>'egi_core_owner'
                AND NOT rolcanlogin AND has_function_privilege(oid,fn,'EXECUTE'))
            OR (SELECT prosecdef OR proowner<>'egi_core_owner'::regrole FROM pg_proc WHERE oid=fn)
        THEN RAISE EXCEPTION 'Invalid private history permissions'; END IF;
    END LOOP;
END $$;
ROLLBACK;
