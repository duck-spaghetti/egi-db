-- Verify egi_catalogue:016_visitor_contributions
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
DO $$
DECLARE fn text;
BEGIN
    FOREACH fn IN ARRAY ARRAY['catalogue.provision_visitor','catalogue.new_visitor_origin','api.visitor_policy','api.visitor_configure','catalogue.visitor_limits','catalogue.check_visitor_report','sources.check_visitor_origin','sources.check_visitor_key','sources.visitor_writer','api.visitor_upload_begin','api.visitor_upload_finish','api.visitor_submit','catalogue.visitor_closed','api.visitor_status','api.visitor_route','api.visitor_evidence','api.visitor_admit','api.visitor_cleanup','api.visitor_disposal','api.visitor_disposed','catalogue.check_visitor_release','catalogue.isolate_visitor_restore'] LOOP
        IF NOT EXISTS(SELECT FROM pg_proc WHERE oid=to_regproc(fn) AND proowner='egi_core_owner'::regrole
            AND 'search_path=pg_catalog, pg_temp'=ANY(proconfig)
            AND NOT has_function_privilege('public',oid,'EXECUTE')
            AND (fn NOT LIKE 'api.%' OR prosecdef)) THEN
            RAISE EXCEPTION 'Missing or unsafe visitor function %',fn;
        END IF;
    END LOOP;
    IF EXISTS(SELECT FROM catalogue.catalogues c LEFT JOIN catalogue.visitor_settings v USING(catalogue_id)
        WHERE v.source_id IS NULL) OR NOT EXISTS(SELECT FROM pg_trigger
        WHERE tgrelid='catalogue.activations'::regclass AND tgname='visitor_release' AND tgenabled='O') THEN
        RAISE EXCEPTION 'Missing visitor origin or publication control';
    END IF;
    IF NOT has_function_privilege('egi_intake','api.visitor_submit'::regproc,'EXECUTE')
        OR has_function_privilege('egi_intake','api.visitor_evidence'::regproc,'EXECUTE')
        OR has_table_privilege('egi_evidence_writer','sources.visitor_uploads','SELECT')
        OR has_table_privilege('egi_intake','catalogue.visitor_receipts','SELECT') THEN
        RAISE EXCEPTION 'Invalid visitor boundary';
    END IF;
END $$;
ROLLBACK;
