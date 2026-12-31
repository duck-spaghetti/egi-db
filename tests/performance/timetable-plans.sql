-- Run after the client benchmarks. Check actual nested selections through
-- the authorized functions on both roots, independently of client timings.
\echo inspect_timetable_plans
SELECT repeat('e',64)||'-6' AS edition \gset
SELECT array_agg('S'||(i*233)) AS stops FROM generate_series(0,39) i \gset
SELECT array_agg('T'||(i*197)) AS trips FROM generate_series(0,499) i \gset
\ir trace-queries.sql
BEGIN READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_read;
WITH feeds AS (SELECT unnest(ARRAY['roma_mobilita','trenitalia']) AS feed)
SELECT feed,
    (SELECT count(*) FROM api.transport_departures(feed,:'edition','{S0}')),
    (SELECT count(*) FROM api.transport_departures(feed,:'edition',:'stops')),
    (SELECT count(*) FROM api.transport_departures(feed,:'edition',:'stops','{R1}')),
    (SELECT count(*) FROM api.transport_trip_patterns(feed,:'edition',:'trips'))
FROM feeds;
ROLLBACK;
