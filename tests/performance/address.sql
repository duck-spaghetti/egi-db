-- Compare the same two-stage ANNCSU lookup and explicit civic predicate.
\ir ../contract/catalogue-fixture.sql
\ir measure.sql
GRANT EXECUTE ON FUNCTION pg_temp.measure TO fixture_map;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-12-01',10000) AS snap \gset
SELECT api.address_activate(:'snap')->>'provider';
COMMIT;
ANALYZE;
SELECT pg_temp.measure('address-internal',$q$SELECT geo.suggest('ostiense')$q$);
SET SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.measure('address',$q$SELECT api.address_suggest('ostiense')$q$);
SELECT pg_temp.measure('address-civic',$q$SELECT api.address_lookup('1','9100')$q$);
RESET SESSION AUTHORIZATION;
SELECT count(*),pg_total_relation_size('geo.civic_numbers') FROM geo.civic_numbers;
EXPLAIN (ANALYZE,BUFFERS,COSTS OFF)
SELECT * FROM geo.civic_numbers WHERE snapshot_id=:'snap' AND street_id='1' AND match_key='9100';
\echo inspect_address_plans
\ir trace-queries.sql
BEGIN READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.address_lookup('1','9100')->>'membership';
ROLLBACK;
