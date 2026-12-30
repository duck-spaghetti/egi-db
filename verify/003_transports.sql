-- Verify egi_catalogue:003_transports
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;

DO $verify$
DECLARE obj text;
BEGIN
    FOREACH obj IN ARRAY ARRAY[
        'transports.versions',
        'transports.patterns',
        'transports.trips',
        'transports.departures']
    LOOP
        IF to_regclass(obj) IS NULL OR has_table_privilege('public',obj,'SELECT,INSERT,UPDATE,DELETE') THEN
            RAISE EXCEPTION 'Missing or public relation %',obj;
        END IF;
    END LOOP;
    FOREACH obj IN ARRAY ARRAY[
        'transports.sorted_minutes',
        'transports.require_finish',
        'transports.validate_identity',
        'transports.loading',
        'api.transport_begin_load',
        'api.transport_append',
        'transports.same_export',
        'api.transport_finish',
        'api.transport_version',
        'transports.exact',
        'transports.check_ids',
        'api.transport_departures',
        'api.transport_trip_patterns']
    LOOP
        IF NOT EXISTS (SELECT FROM pg_proc p WHERE p.oid=to_regproc(obj)
            AND p.proowner='egi_core_owner'::regrole AND 'search_path=pg_catalog, pg_temp'=ANY(p.proconfig)
            AND NOT has_function_privilege('public',p.oid,'EXECUTE')) THEN
            RAISE EXCEPTION 'Missing or unsafe function %',obj;
        END IF;
    END LOOP;
    IF NOT has_function_privilege('egi_transport_loader','api.transport_begin_load'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_transport_loader grant for api.transport_begin_load';
    END IF;
    IF NOT has_function_privilege('egi_transport_reader','api.transport_trip_patterns'::regproc,'EXECUTE') THEN
        RAISE EXCEPTION 'Missing egi_transport_reader grant for api.transport_trip_patterns';
    END IF;
    IF to_regclass('transports.version_identity') IS NULL OR NOT EXISTS (
        SELECT FROM pg_trigger WHERE tgrelid='transports.versions'::regclass
        AND tgname='finish_required' AND tgdeferrable AND tginitdeferred AND tgenabled='O')
       OR has_function_privilege('egi_transport_loader','api.transport_departures'::regproc,'EXECUTE')
       OR has_function_privilege('egi_transport_reader','api.transport_finish'::regproc,'EXECUTE')
       OR NOT transports.sorted_minutes(ARRAY[0,1441,1510,2879])
       OR transports.sorted_minutes(ARRAY[1,1]) THEN
        RAISE EXCEPTION 'transport contract mismatch';
    END IF;
END $verify$;

ROLLBACK;
