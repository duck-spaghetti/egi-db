-- Verify egi_catalogue:012_readers
-- requires: 011_publication
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'api.catalogues',
        'api.catalogue_snapshot',
        'catalogue.assert_snapshot',
        'api.catalogue_check',
        'catalogue.trial_allowed',
        'catalogue.wording',
        'catalogue.label',
        'catalogue.subject',
        'catalogue.position',
        'catalogue.addresses',
        'catalogue.contacts',
        'catalogue.weekly',
        'catalogue.details',
        'catalogue.taxonomy',
        'catalogue.area_allowed',
        'catalogue.filters',
        'catalogue.same_site',
        'catalogue.matching',
        'catalogue.pick',
        'catalogue.attribution',
        'catalogue.organizations',
        'catalogue.places',
        'catalogue.present',
        'api.catalogue_rows',
        'api.catalogue_detail',
        'api.catalogue_header',
        'api.catalogue_facets',
        'api.catalogue_supplements',
        'api.catalogue_export',
        'api.catalogue_opening',
        'hsds.related_id',
        'hsds.graph',
        'hsds.project',
        'api.hsds_rows',
        'api.catalogue_field_evidence',
        'api.catalogue_lineage',
        'api.contributions',
        'api.activity']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_app_editor','api.catalogue_export'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.catalogue_export';
    END IF;
    IF NOT has_function_privilege('egi_map_reader','api.catalogue_snapshot'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_map_reader grant for api.catalogue_snapshot';
    END IF;
    IF has_function_privilege('egi_importer','api.catalogue_detail'::regproc,'EXECUTE')
        OR has_schema_privilege('egi_map_reader','hsds','CREATE') THEN
        RAISE EXCEPTION 'Missing read-only boundary';
    END IF;
END $verify$;

ROLLBACK;
