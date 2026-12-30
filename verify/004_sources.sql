-- Verify egi_catalogue:004_sources
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'sources.registry',
        'sources.resources',
        'sources.contents',
        'sources.storage_locations',
        'sources.intents',
        'sources.acquisitions',
        'sources.extractions',
        'sources.cm_aliases',
        'sources.uses',
        'sources.suppressions',
        'sources.backup_sets',
        'sources.backup_contents',
        'sources.registry_fences',
        'sources.registry_events']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'api.source_register',
        'api.source_admit',
        'api.source_list',
        'sources.available',
        'sources.assert_evidence',
        'api.evidence_begin',
        'sources.own_intent',
        'api.evidence_status',
        'api.evidence_step',
        'sources.validate_descriptor',
        'sources.add_location',
        'api.evidence_finish',
        'sources.describe_object',
        'api.evidence_read',
        'api.evidence_alias',
        'api.evidence_use',
        'api.registry_begin',
        'sources.record_revocation',
        'api.evidence_suppress',
        'sources.registry_policy',
        'sources.registry_snapshot',
        'api.registry_export',
        'api.registry_ack',
        'api.backup_begin',
        'sources.content_manifest',
        'api.backup_manifest',
        'api.backup_finish',
        'api.retention_plan']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_evidence_writer','api.evidence_finish'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_evidence_writer grant for api.evidence_finish';
    END IF;
    IF NOT has_function_privilege('egi_evidence_backup','api.backup_begin'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_evidence_backup grant for api.backup_begin';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.source_admit'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.source_admit';
    END IF;
    IF NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='access.grants'::regclass
        AND tgname='record_revoke' AND tgenabled='O') OR
        has_function_privilege('egi_app_editor','api.evidence_finish'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing revocation fence or exposed object writer';
    END IF;
END $verify$;

ROLLBACK;
