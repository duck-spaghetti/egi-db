-- Verify egi_catalogue:008_ai
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'ai.configurations',
        'ai.settings',
        'ai.jobs',
        'ai.requests',
        'ai.budget_periods',
        'ai.budget_reservations',
        'ai.charges',
        'ai.events']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'api.ai_configure',
        'ai.worker',
        'ai.cost',
        'api.ai_budget',
        'ai.mask',
        'ai.input',
        'ai.eligible',
        'api.ai_request',
        'api.ai_claim',
        'ai.leased',
        'api.ai_dispatch',
        'api.ai_heartbeat',
        'ai.settle',
        'ai.valid_result',
        'api.ai_finish',
        'api.ai_fail',
        'api.ai_reconcile',
        'api.ai_cancel',
        'ai.cancel_trashed',
        'api.ai_read',
        'api.ai_select']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_maintenance','api.ai_configure'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_maintenance grant for api.ai_configure';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.ai_request'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.ai_request';
    END IF;
    IF NOT has_function_privilege('egi_ai_worker','api.ai_dispatch'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_ai_worker grant for api.ai_dispatch';
    END IF;
    IF has_function_privilege('egi_ai_worker','api.ai_select'::regproc,'EXECUTE')
        OR has_function_privilege('egi_app_editor','api.ai_configure'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing separation of configuration, processing and selection';
    END IF;
END $verify$;

ROLLBACK;
