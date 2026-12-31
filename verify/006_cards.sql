-- Verify egi_catalogue:006_cards
-- requires: 005_references
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'cards.entities',
        'cards.entity_revisions',
        'cards.organization_revisions',
        'cards.location_revisions',
        'cards.service_revisions',
        'cards.revision_territories',
        'cards.service_languages',
        'taxonomy.assignments',
        'i18n.revision_content_links',
        'cards.organization_links',
        'cards.addresses',
        'cards.service_at_location',
        'cards.components',
        'cards.contact_entries',
        'cards.service_contact_links',
        'cards.offering_facts',
        'cards.access_conditions',
        'cards.costs',
        'cards.directions',
        'cards.exception_calendars',
        'cards.calendar_versions',
        'cards.calendar_event_versions',
        'cards.schedules',
        'cards.schedule_days',
        'cards.schedule_intervals',
        'cards.schedule_calendar_links',
        'cards.schedule_exception_effects',
        'cards.exception_intervals']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'cards.one_subtype',
        'api.calendar_publish',
        'api.calendars',
        'cards.elements',
        'cards.hours',
        'cards.capture_components',
        'cards.require_reference',
        'cards.save_locations',
        'cards.save_addresses',
        'cards.save',
        'cards.closure',
        'cards.eligible',
        'cards.civil_occurrences',
        'cards.clock_changes',
        'cards.schedule_set',
        'cards.open_state',
        'cards.opening']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_reference_writer','api.calendar_publish'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_reference_writer grant for api.calendar_publish';
    END IF;
    IF NOT has_function_privilege('egi_app_editor','api.calendars'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_app_editor grant for api.calendars';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_trigger WHERE tgrelid='cards.entity_revisions'::regclass
        AND tgname='one_subtype' AND tgdeferrable AND tginitdeferred)
        OR has_function_privilege('egi_app_editor','cards.save'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing subtype constraint or writable private constructor';
    END IF;
END $verify$;

ROLLBACK;
