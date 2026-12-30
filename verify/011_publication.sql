-- Verify egi_catalogue:011_publication
-- requires: 010_moderation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.releases',
        'catalogue.release_inputs',
        'catalogue.release_entries',
        'catalogue.release_dependencies',
        'catalogue.release_aliases',
        'catalogue.release_translations',
        'catalogue.release_positions',
        'catalogue.release_coverage',
        'catalogue.release_approvals',
        'catalogue.activations',
        'catalogue.public_changes']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.track_public_change',
        'catalogue.translation_changed',
        'catalogue.pin_work',
        'catalogue.copy_release',
        'catalogue.assert_releasable',
        'api.release_freeze',
        'api.release_review',
        'api.release_activate',
        'api.release_history',
        'api.release_compare',
        'catalogue.identity_group',
        'catalogue.visible',
        'catalogue.contact_visible',
        'api.visibility_set',
        'api.contact_protect',
        'api.contact_resolve',
        'api.public_sequence']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_app_editor','api.contact_protect'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.contact_protect';
    END IF;
    IF NOT has_function_privilege('egi_importer','api.release_activate'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_importer grant for api.release_activate';
    END IF;
    IF NOT has_function_privilege('egi_map_reader','api.public_sequence'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_map_reader grant for api.public_sequence';
    END IF;
    IF to_regclass('catalogue.release_page') IS NULL OR to_regclass('catalogue.release_names') IS NULL
        OR has_function_privilege('egi_importer','api.contact_resolve'::regproc,'EXECUTE')
        OR has_function_privilege('egi_map_reader','api.release_activate'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing release indexes or separation of activation and privacy';
    END IF;
END $verify$;

ROLLBACK;
