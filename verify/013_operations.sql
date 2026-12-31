-- Verify egi_catalogue:013_operations
-- requires: 003_transports
-- requires: 012_readers
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'sources.restore_attempts']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'sources.registry_policy',
        'sources.policy_loss',
        'sources.recovery_actor',
        'api.restore_close',
        'api.restore_open',
        'api.maintenance_sweep',
        'api.operations_queue',
        'access.audit_roles',
        'api.role_audit']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_maintenance','api.role_audit'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_maintenance grant for api.role_audit';
    END IF;
    IF NOT has_function_privilege('egi_evidence_backup','api.restore_open'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_evidence_backup grant for api.restore_open';
    END IF;
    IF EXISTS(SELECT FROM access.audit_roles()) THEN
        RAISE EXCEPTION 'Unsafe EGI role assignments';
    END IF;
    IF EXISTS(SELECT FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
        WHERE n.nspname IN ('api','access','transports','sources','cards','preparation','ai','geo',
            'taxonomy','i18n','catalogue','hsds')
        AND (p.proowner<>'egi_core_owner'::regrole OR has_function_privilege('public',p.oid,'EXECUTE')
            OR NOT coalesce('search_path=pg_catalog, pg_temp'=ANY(p.proconfig),false)
            OR (n.nspname='api' AND NOT p.prosecdef))) THEN
        RAISE EXCEPTION 'Unhardened function in application schemas';
    END IF;
    IF has_function_privilege('egi_importer','api.restore_open'::regproc,'EXECUTE')
        OR has_function_privilege('egi_evidence_backup','api.maintenance_sweep'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing separation of maintenance and recovery';
    END IF;
END $verify$;

ROLLBACK;
