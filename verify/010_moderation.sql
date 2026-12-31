-- Verify egi_catalogue:010_moderation
-- requires: 008_ai
-- requires: 009_catalogue
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.intake_settings',
        'catalogue.reports',
        'catalogue.submissions',
        'catalogue.entries',
        'catalogue.assignments',
        'catalogue.decisions',
        'catalogue.corrections',
        'catalogue.active_targets',
        'catalogue.verifications',
        'catalogue.moderation_withdrawals',
        'catalogue.public_state',
        'geo.position_jobs',
        'geo.observations',
        'geo.geocoding_cache',
        'geo.reviews',
        'geo.service_coverage']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.invalidate',
        'geo.point',
        'catalogue.route',
        'catalogue.route_new',
        'api.intake_setting',
        'catalogue.identity_group',
        'catalogue.visible',
        'api.report_submit',
        'catalogue.report_access',
        'api.report_inbox',
        'api.report_detail',
        'catalogue.report_log',
        'api.report_relocate',
        'api.report_action',
        'catalogue.intake_ready',
        'catalogue.intake_guard',
        'catalogue.signal_change',
        'catalogue.signal_gap',
        'catalogue.signal_candidate',
        'catalogue.settle_comparison',
        'api.verify_listing',
        'catalogue.record_withdrawal',
        'api.withdraw_listing',
        'api.reinstate_listing',
        'api.withdrawal_status',
        'geo.current_target',
        'api.position_request',
        'geo.require_job',
        'api.position_observe',
        'api.position_review',
        'api.position_impacts',
        'api.service_area']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_intake','api.report_submit'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_intake grant for api.report_submit';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.report_action'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.report_action';
    END IF;
    IF NOT has_function_privilege('egi_importer','api.position_observe'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_importer grant for api.position_observe';
    END IF;
    IF to_regclass('catalogue.one_route') IS NULL OR to_regclass('catalogue.active_withdrawal') IS NULL
        OR has_function_privilege('egi_intake','api.report_detail'::regproc,'EXECUTE')
        OR has_function_privilege('egi_importer','api.position_review'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing separation of intake, review or withdrawal';
    END IF;
END $verify$;

ROLLBACK;
