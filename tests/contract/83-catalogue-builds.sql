BEGIN;
\ir helpers.sql
\ir catalogue-fixture.sql
SELECT pg_temp.catalogue_fixture('2026-12-01') AS legacy \gset
SELECT address_catalog.activate(:'legacy');
SELECT to_jsonb(s) AS original_road FROM address_catalog.streets s
 WHERE snapshot_id=:'legacy' AND street_id='1' \gset
SELECT address_catalog.begin_build('2026-12-01',street_receipt,access_receipt,
 expected_streets,expected_accesses,'anncsu/2','italian/1',
 jsonb_build_object('streets',repeat('b',64),'accesses',repeat('c',64)))->>'snapshot_id' AS derived
 FROM address_catalog.snapshots WHERE snapshot_id=:'legacy' \gset
SELECT pg_temp.assert_true(:'derived'<>:'legacy','new build uses a different snapshot');
SELECT address_catalog.load_streets(:'derived',jsonb_agg(jsonb_build_object(
 'street_id',street_id,'municipality_code',municipality_code,'name',name,
 'display_name',CASE WHEN street_id='1' THEN 'Via Ostiense' ELSE name END,
 'declared_accesses',declared_accesses,'source_fields',source_fields)))
 FROM address_catalog.streets WHERE snapshot_id=:'legacy';
SELECT address_catalog.load_accesses(:'derived',jsonb_agg(to_jsonb(a)-'snapshot_id'-'point_m'-'match_key'-'civic_number'))
 FROM address_catalog.accesses a WHERE snapshot_id=:'legacy';
SELECT address_catalog.activate(:'derived',:'legacy');
SELECT pg_temp.assert_true(address_catalog.address('1',NULL,:'derived')->>'display_label'='Via Ostiense, Roma',
 'derived display distinct from original label');
SELECT pg_temp.assert_true(address_catalog.address('1',NULL,:'derived')->>'label'=
 (SELECT name||', Roma' FROM address_catalog.streets WHERE snapshot_id=:'legacy' AND street_id='1'),
 'original source label unchanged');
SELECT pg_temp.assert_true((SELECT to_jsonb(s)=:'original_road'::jsonb FROM address_catalog.streets s
 WHERE snapshot_id=:'legacy' AND street_id='1'),'sealed legacy row unchanged');
SELECT pg_temp.assert_true(address_catalog.begin_snapshot('2026-12-01',street_receipt,access_receipt,
 expected_streets,expected_accesses)->>'snapshot_id'=:'legacy','old writer reuses only legacy build')
 FROM address_catalog.snapshots WHERE snapshot_id=:'legacy';
SELECT pg_temp.assert_true(address_catalog.begin_build('2026-12-01',street_receipt,access_receipt,
 expected_streets,expected_accesses,'anncsu/2','italian/1',output_hashes)->>'sealed'='true','same build reused')
 FROM address_catalog.snapshots WHERE snapshot_id=:'derived';
SELECT pg_temp.expect_error(format('SELECT address_catalog.begin_build(%L,%L,%L,4,9,%L,%L,%L)',
 release_date,street_receipt,access_receipt,'anncsu/2','italian/1',
 jsonb_build_object('streets',repeat('d',64),'accesses',repeat('c',64))),'22023','build_conflict')
 FROM address_catalog.snapshots WHERE snapshot_id=:'derived';
SELECT pg_temp.expect_error(format('SELECT address_catalog.address(%L,NULL,%L)', '1',:'legacy'),'40001','snapshot_changed');
SELECT pg_temp.assert_true(address_catalog.status()->>'normalization_version'='italian/1','active metadata exposed');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM jsonb_array_elements(address_catalog.suggest('via')->'suggestions') r
 WHERE r->>'kind'='street_type' AND r->>'display_label'='Via'),'street types reuse prepared display spelling');
SET LOCAL ROLE egi_catalog_reader;
SELECT pg_temp.assert_true(address_catalog.map_address('1','2',:'derived')->'point'->>'crs'='EPSG:6706',
 'original CRS preserved');
SELECT pg_temp.assert_true(address_catalog.map_address('1','2',:'derived')->'map_point'->>'crs'='EPSG:4326',
 'map CRS explicit');
SELECT pg_temp.assert_true((address_catalog.map_address('1','2',:'derived')->'map_point'->>'longitude')::float BETWEEN 11.9 AND 13,
 'longitude axis not swapped');
SELECT pg_temp.assert_true(address_catalog.map_address('1','99999',:'derived')->'map_point'='null','free civic absent');
SELECT pg_temp.assert_true(address_catalog.map_address('1',NULL,:'derived',true)->>'point_kind'='street_representative',
 'indicative street point explicit');
SELECT pg_temp.expect_error('SELECT * FROM address_catalog.snapshots','42501');
SELECT pg_temp.expect_error('SELECT address_catalog.address_source(''1'')','42501');
RESET ROLE;
ROLLBACK;
