-- Verify egi_catalogue:005_references
-- requires: 004_sources
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'geo.territories',
        'geo.territory_revisions',
        'geo.address_builds',
        'geo.streets',
        'geo.civic_numbers',
        'geo.active_address_builds',
        'taxonomy.vocabularies',
        'taxonomy.axes',
        'taxonomy.terms',
        'taxonomy.releases',
        'taxonomy.release_axes',
        'taxonomy.term_revisions',
        'taxonomy.broader_links',
        'taxonomy.source_mappings',
        'i18n.languages',
        'i18n.content_units',
        'i18n.translation_update_requests',
        'i18n.translations',
        'i18n.translation_reviews',
        'i18n.translation_publications',
        'i18n.translation_heads']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'api.territory_save',
        'api.territories',
        'geo.search_key',
        'geo.civic_key',
        'geo.civic_label',
        'geo.split_civic',
        'geo.build_key',
        'geo.check_receipt',
        'geo.begin_build',
        'geo.require_staging',
        'geo.load_streets',
        'geo.load_accesses',
        'geo.status',
        'geo.activate',
        'geo.pin',
        'geo.address_source',
        'geo.address',
        'geo.map_address',
        'geo.street_candidates',
        'geo.suggest',
        'geo.complete_build',
        'api.address_begin',
        'api.address_load_streets',
        'api.address_load_civics',
        'api.address_activate',
        'api.address_status',
        'api.address_lookup',
        'api.address_suggest',
        'api.vocabulary_release',
        'api.vocabulary_axes',
        'api.vocabulary_terms',
        'api.vocabulary_mapping',
        'api.register_language',
        'api.languages',
        'i18n.unit',
        'i18n.require_target',
        'api.translation_propose',
        'api.translation_review',
        'api.translation_publish',
        'i18n.resolve',
        'api.translation_worklist']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_reference_writer','api.address_begin'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_reference_writer grant for api.address_begin';
    END IF;
    IF NOT has_function_privilege('egi_map_reader','api.address_lookup'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_map_reader grant for api.address_lookup';
    END IF;
    IF to_regprocedure('api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)') IS NULL
        OR NOT EXISTS(SELECT FROM pg_attribute WHERE attrelid='taxonomy.term_revisions'::regclass
            AND attname='label_content_id' AND atttypid='uuid'::regtype AND NOT attisdropped) THEN
        RAISE EXCEPTION 'Missing AI verification lineage or vocabulary label reference';
    END IF;
    IF geo.search_key('V.le Màrconi')<>'viale marconi' OR geo.civic_key('12/A')<>'12a'
        OR NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='geo.address_builds'::regclass
            AND tgname='complete_build' AND tgdeferrable AND tginitdeferred) THEN
        RAISE EXCEPTION 'Missing build protection or inconsistent normalization';
    END IF;
END $verify$;

ROLLBACK;
