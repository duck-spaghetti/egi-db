-- Revert egi_catalogue:003_transports
-- requires: 002_access
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER finish_required ON transports.versions;
DROP FUNCTION
    api.transport_trip_patterns,
    api.transport_departures,
    transports.check_ids,
    transports.exact,
    api.transport_version,
    api.transport_finish,
    transports.same_export,
    api.transport_append,
    api.transport_begin_load,
    transports.loading,
    transports.validate_identity,
    transports.require_finish;
DROP TABLE
    transports.departures,
    transports.trips,
    transports.patterns,
    transports.versions;
DROP FUNCTION transports.sorted_minutes;
DROP SCHEMA transports;

COMMIT;
