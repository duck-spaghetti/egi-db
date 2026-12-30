-- Run from the old root with the original synthetic fixtures.
\i tests/contract/catalogue-preview-fixture.sql
\i tests/contract/catalogue-fixture.sql
SELECT pg_temp.catalogue_fixture('2026-12-01',10000) AS snap \gset
SELECT address_catalog.activate(:'snap');
ANALYZE;
\i ../tests/performance/measure.sql
ALTER ROLE egi_catalog_reader LOGIN;
GRANT EXECUTE ON FUNCTION pg_temp.measure(text,text,int) TO egi_catalog_reader;
SET SESSION AUTHORIZATION egi_catalog_reader;
SELECT pg_temp.measure('address', $q$SELECT address_catalog.suggest('ostiense')$q$);
SELECT pg_temp.measure('address-civic', $q$SELECT address_catalog.address('1','9100')$q$);
RESET SESSION AUTHORIZATION;
SELECT count(*),pg_total_relation_size('address_catalog.accesses') FROM address_catalog.accesses;
EXPLAIN (ANALYZE,BUFFERS,COSTS OFF)
SELECT * FROM address_catalog.accesses WHERE snapshot_id=:'snap' AND street_id='1' AND match_key='9100';
ALTER ROLE egi_lane_b_preview_reader LOGIN;
GRANT egi_library_operator TO egi_lane_b_preview_reader;
GRANT EXECUTE ON FUNCTION pg_temp.measure(text,text,int) TO egi_lane_b_preview_reader;
SET SESSION AUTHORIZATION egi_lane_b_preview_reader;
SELECT editorial.configure_local_operator('10000000-0000-0000-0000-000000000093');
SELECT editorial.start_local_instance('95000000-0000-0000-0000-000000000001');
SELECT editorial.open_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64));
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT editorial.verify_local_session('95000000-0000-0000-0000-000000000001',repeat('a',64),'catalogue');
SELECT editorial.catalogue_snapshot('trial','99000000-0000-0000-0000-000000000001') AS browser \gset
SELECT pg_temp.measure('map-4',format(
  $q$SELECT jsonb_agg(r) FROM editorial.catalogue_map_rows('trial','99000000-0000-0000-0000-000000000001',%L::jsonb) r$q$,
  :'browser'));
SELECT pg_temp.measure('detail-1',format(
  $q$SELECT editorial.catalogue_detail('trial','99000000-0000-0000-0000-000000000001','99100000-0000-0000-0000-000000000001',%L::jsonb)$q$,
  :'browser'));
SELECT pg_temp.measure('summary-4',format(
  $q$SELECT editorial.catalogue_page('trial','99000000-0000-0000-0000-000000000001',%L::jsonb,
    '{}',0,4)$q$,:'browser'));
SELECT jsonb_array_length(editorial.catalogue_page('trial','99000000-0000-0000-0000-000000000001',
    :'browser','{}',0,4)->'items') AS returned \gset
SELECT 'summary size',:returned;
ROLLBACK;
