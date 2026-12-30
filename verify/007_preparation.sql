-- Verify egi_catalogue:007_preparation
-- requires: 006_cards
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'preparation.preparations',
        'preparation.requests',
        'preparation.history',
        'preparation.items',
        'preparation.item_versions',
        'preparation.versions',
        'preparation.members',
        'preparation.acquisition_links',
        'preparation.recipes',
        'preparation.recipe_versions',
        'preparation.processing_runs',
        'preparation.records',
        'preparation.record_versions',
        'preparation.acquisition_records',
        'preparation.locators',
        'preparation.assertions',
        'preparation.normalized_subjects',
        'preparation.interpretations',
        'preparation.proposals',
        'cards.value_decisions',
        'cards.value_evidence',
        'preparation.subject_links',
        'preparation.sync_plans',
        'preparation.sync_versions',
        'preparation.sync_entries',
        'preparation.recovery_previews',
        'preparation.recovery_origins',
        'preparation.editions',
        'preparation.edition_members']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'preparation.live',
        'preparation.authorize',
        'preparation.note',
        'preparation.replayed',
        'preparation.remember',
        'preparation.create_private',
        'api.preparation_create',
        'api.preparation_list',
        'api.preparation_trash',
        'api.preparation_link',
        'preparation.require_acquisition',
        'api.preparation_original',
        'api.preparation_run',
        'preparation.resolve_path',
        'preparation.csv_fields',
        'preparation.observe',
        'api.preparation_ingest',
        'api.preparation_passage',
        'cards.fields',
        'preparation.assertion_source',
        'cards.decide',
        'preparation.body',
        'preparation.write_item',
        'api.preparation_save',
        'preparation.freeze',
        'api.preparation_freeze',
        'preparation.check_pin',
        'api.preparation_read',
        'api.preparation_history',
        'api.preparation_compare',
        'api.preparation_inputs',
        'api.preparation_recovery_preview',
        'api.preparation_recover',
        'api.preparation_relate',
        'api.preparation_relations',
        'preparation.sync_result',
        'api.sync_stage',
        'api.sync_confirm',
        'api.sync_history',
        'preparation.edition_receipt',
        'api.edition_seal',
        'api.edition_receipts',
        'api.edition_value']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_importer','api.preparation_create'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_importer grant for api.preparation_create';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.preparation_run'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.preparation_run';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_trigger WHERE tgrelid='preparation.versions'::regclass
        AND tgname='immutable' AND tgenabled='O')
        OR has_table_privilege('egi_importer','preparation.items','SELECT,INSERT,UPDATE,DELETE') THEN
        RAISE EXCEPTION 'Mutable versions or direct importer access';
    END IF;
END $verify$;

ROLLBACK;
