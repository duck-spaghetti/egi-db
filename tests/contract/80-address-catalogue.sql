BEGIN;
\ir helpers.sql
\ir catalogue-fixture.sql
SELECT pg_temp.assert_true(address_catalog.status()->>'outcome'='unavailable','empty catalogue explicit');
SELECT pg_temp.catalogue_fixture('2026-12-01') AS snap \gset
SELECT address_catalog.activate(:'snap');
SELECT pg_temp.assert_true(address_catalog.status()->>'snapshot_id'=:'snap','first release active');
SELECT pg_temp.assert_true(address_catalog.status()->>'crs'='EPSG:6706','source CRS explicit');
SELECT pg_temp.assert_true((SELECT count(*)=8 AND bool_and(public.ST_SRID(point_m)=7792)
 FROM address_catalog.accesses WHERE point_m IS NOT NULL),'metric points precomputed');
SELECT pg_temp.assert_true((SELECT representative_access_id IS NOT NULL FROM address_catalog.streets
 WHERE snapshot_id=:'snap' AND street_id='1'),'representative is an existing source access');
SELECT pg_temp.assert_true((SELECT representative_access_id IS NULL FROM address_catalog.streets
 WHERE snapshot_id=:'snap' AND street_id='2'),'no access no representative');
SELECT pg_temp.assert_true(address_catalog.begin_snapshot('2026-12-01',
 jsonb_build_object('url','https://example.invalid/street','sha256',repeat('a',64),'bytes',100,'release_date','2026-12-01','retrieved_at','2026-12-03T00:00:00Z'),
 jsonb_build_object('url','https://example.invalid/access','sha256',repeat('a',64),'bytes',100,'release_date','2026-12-01','retrieved_at','2026-12-03T00:00:00Z'),4,9)->>'sealed'='true',
 'same content repeated without change');
SELECT pg_temp.expect_error(format('SELECT address_catalog.load_streets(%L,''[]'')',:'snap'),'55000','sealed');
SELECT pg_temp.catalogue_fixture('2026-12-02') AS next_snap \gset
SELECT pg_temp.expect_error(format('SELECT address_catalog.activate(%L)',:'next_snap'),'40001','activation_changed');
SELECT pg_temp.assert_true(address_catalog.status()->>'snapshot_id'=:'snap','failed activation preserves catalogue');
SELECT address_catalog.activate(:'next_snap',:'snap');
SELECT pg_temp.assert_true(address_catalog.status()->>'snapshot_id'=:'next_snap','CAS activation succeeds');
SELECT pg_temp.expect_error(format('SELECT address_catalog.activate(%L,%L)',:'snap',:'next_snap'),'55000','sealed');
SELECT pg_temp.catalogue_fixture('2026-11-30') AS old_snap \gset
SELECT pg_temp.expect_error(format('SELECT address_catalog.activate(%L,%L)',:'old_snap',:'next_snap'),'22023','downgrade');
SELECT pg_temp.catalogue_fixture('2026-12-03') AS bad_snap \gset
DELETE FROM address_catalog.accesses WHERE snapshot_id=:'bad_snap' AND access_id='9';
SELECT pg_temp.expect_error(format('SELECT address_catalog.activate(%L,%L)',:'bad_snap',:'next_snap'),'22023','counts_mismatch');
SELECT pg_temp.assert_true(address_catalog.status()->>'snapshot_id'=:'next_snap','bad counts preserve old result');
SELECT pg_temp.expect_error(format($q$SELECT address_catalog.load_accesses(%L,'[{"access_id":"99","street_id":"99","civic":"1"}]')$q$,:'bad_snap'),'23503');
SELECT pg_temp.expect_error(format($q$SELECT address_catalog.load_accesses(%L,'[{"access_id":"98","street_id":"1","civic":"99","longitude":12.5}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT address_catalog.load_accesses(%L,'[{"access_id":"98","street_id":"1","civic":"99","longitude":"NaN","latitude":41.9,"method":"3"}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT address_catalog.load_streets(%L,'[{"street_id":"99","municipality_code":"058090","name":"VIA ESTRANEA","declared_accesses":0}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT address_catalog.load_accesses(%L,'[{"access_id":"1","street_id":"1","civic":"2"}]')$q$,:'bad_snap'),'23505');
SET LOCAL ROLE egi_catalog_reader;
SELECT address_catalog.status();
SELECT pg_temp.expect_error('SELECT * FROM address_catalog.accesses','42501');
SELECT pg_temp.expect_error('SELECT * FROM data.locations','42501');
SELECT pg_temp.expect_error(format('SELECT address_catalog.activate(%L)',:'snap'),'42501');
RESET ROLE;
SET LOCAL ROLE egi_catalog_writer;
SELECT pg_temp.expect_error('DELETE FROM address_catalog.snapshots','42501');
SELECT pg_temp.expect_error('SELECT address_catalog.require_staging(gen_random_uuid())','42501');
RESET ROLE;
ROLLBACK;
