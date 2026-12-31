-- Verify egi_catalogue:009_catalogue
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.catalogues',
        'catalogue.configurations',
        'catalogue.territories',
        'catalogue.language_priorities',
        'catalogue.taxonomy_adoptions',
        'catalogue.adoptions',
        'catalogue.adoption_members',
        'catalogue.listings',
        'catalogue.listing_versions',
        'catalogue.support',
        'catalogue.offer_assignments',
        'catalogue.identity_aliases',
        'catalogue.resolution_decisions',
        'catalogue.resolution_members',
        'catalogue.match_candidates',
        'catalogue.exclusions',
        'catalogue.events']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'catalogue.authorize',
        'catalogue.log',
        'catalogue.coverage',
        'api.catalogue_create',
        'api.catalogue_settings',
        'api.automation_grant',
        'catalogue.automated',
        'catalogue.input_access',
        'catalogue.review_inputs',
        'catalogue.proposed',
        'catalogue.pairable',
        'catalogue.compare',
        'catalogue.connected',
        'catalogue.stage_result',
        'catalogue.check_machine',
        'api.adoption_stage',
        'catalogue.pending',
        'api.adoption_cancel',
        'api.adoption_preview',
        'catalogue.corrected',
        'api.adoption_resolve',
        'catalogue.refresh_requests',
        'catalogue.install_group',
        'catalogue.advance_simple',
        'api.adoption_apply',
        'api.revise_listing',
        'api.catalogue_overview',
        'api.catalogue_history']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_app_editor','api.adoption_resolve'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.adoption_resolve';
    END IF;
    IF NOT has_function_privilege('egi_importer','api.adoption_stage'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_importer grant for api.adoption_stage';
    END IF;
    IF to_regclass('catalogue.one_candidate') IS NULL OR to_regclass('catalogue.one_adoption') IS NULL
        OR NOT EXISTS(SELECT FROM pg_class WHERE oid='catalogue.shared_entities'::regclass
            AND 'security_barrier=true'=ANY(reloptions))
        OR has_function_privilege('egi_importer','api.adoption_resolve'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing isolation of decisions or adoptions';
    END IF;
END $verify$;

ROLLBACK;
