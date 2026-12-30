-- Verify egi_catalogue:018_editorial_safeguards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
\ir ../sql/catalogue/verify_visitor_triggers.sql
DO $$
DECLARE fn regprocedure;
BEGIN
    IF position('018_editorial_safeguards:d047d404b86bc34dc0c9aaa15a6657201a48bea5'
        IN pg_get_functiondef('api.adapter_baseline()'::regprocedure))=0
        OR NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='catalogue.adoption_members'::regclass
            AND tgname='reviewed_intake' AND tgfoid='catalogue.intake_guard()'::regprocedure
            AND tgenabled='O' AND tgtype=7 AND tgqual IS NULL)
        OR position('catalogue.check_selection' IN pg_get_functiondef('api.release_activate'::regproc))=0
        OR position('registry_busy' IN pg_get_functiondef('api.visitor_admit'::regproc))=0
        OR position('catalogue.release_evidence' IN pg_get_functiondef('catalogue.check_visitor_release'::regproc))=0
        OR position('catalogue.intake_settings' IN pg_get_functiondef('catalogue.isolate_visitor_restore'::regproc))=0
        OR NOT EXISTS(SELECT FROM pg_index WHERE indexrelid='catalogue.one_preparation_per_report'::regclass
            AND indisunique AND indisvalid)
    THEN RAISE EXCEPTION 'Missing editorial safeguard'; END IF;
    FOREACH fn IN ARRAY ARRAY['api.evidence_finish'::regproc,'api.registry_begin'::regproc,
            'api.registry_export'::regproc,'api.registry_ack'::regproc,'api.backup_begin'::regproc,
            'api.retention_plan'::regproc,'api.restore_close'::regproc,'api.restore_open'::regproc,
            'sources.policy_loss'::regproc,'sources.record_revocation'::regproc,
            'catalogue.check_visitor_release'::regproc] LOOP
        IF position('sources.try_registry(' IN pg_get_functiondef(fn))=0 THEN
            RAISE EXCEPTION 'Missing nonblocking fence for %',fn;
        END IF;
    END LOOP;
    FOREACH fn IN ARRAY ARRAY['api.preparation_rename(uuid,uuid,bigint,text,text)'::regprocedure,
            'api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)'::regprocedure] LOOP
        IF NOT has_function_privilege('egi_app_editor',fn,'EXECUTE')
           OR EXISTS(SELECT FROM pg_roles WHERE rolname ~ '^egi_' AND NOT rolcanlogin
               AND rolname NOT IN ('egi_core_owner','egi_app_editor') AND has_function_privilege(oid,fn,'EXECUTE'))
           OR NOT (SELECT prosecdef FROM pg_proc WHERE oid=fn)
        THEN RAISE EXCEPTION 'Invalid editorial permissions %',fn; END IF;
    END LOOP;
END $$;
ROLLBACK;
