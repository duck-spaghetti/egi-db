BEGIN;
\ir helpers.sql
\ir catalogue-fixture.sql
SELECT pg_temp.assert_true(geo.status()->>'outcome'='unavailable','empty catalogue explicit');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-12-01') AS snap \gset
RESET SESSION AUTHORIZATION;
SELECT geo.activate(:'snap');
SELECT pg_temp.assert_true(geo.status()->>'snapshot_id'=:'snap','first release active');
SELECT pg_temp.assert_true(geo.status()->>'crs'='EPSG:6706','source CRS explicit');
SELECT pg_temp.assert_true((SELECT count(*)=8 AND bool_and(public.ST_SRID(point_m)=7792)
 FROM geo.civic_numbers WHERE point_m IS NOT NULL),'metric points precomputed');
SELECT pg_temp.assert_true((SELECT representative_access_id IS NOT NULL FROM geo.streets
 WHERE snapshot_id=:'snap' AND street_id='1'),'representative is an existing source access');
SELECT pg_temp.assert_true((SELECT representative_access_id IS NULL FROM geo.streets
 WHERE snapshot_id=:'snap' AND street_id='2'),'no access no representative');
SELECT pg_temp.assert_true(geo.begin_build('2026-12-01',
 jsonb_build_object('url','https://example.invalid/street','sha256',repeat('a',64),'bytes',100,'release_date','2026-12-01','retrieved_at','2026-12-03T00:00:00Z'),
 jsonb_build_object('url','https://example.invalid/access','sha256',repeat('a',64),'bytes',100,'release_date','2026-12-01','retrieved_at','2026-12-03T00:00:00Z'),4,9)->>'sealed'='true',
 'same content repeated without change');
SELECT pg_temp.expect_error(format('SELECT geo.load_streets(%L,''[]'')',:'snap'),'55000');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-12-02') AS next_snap \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.expect_error(format('SELECT geo.activate(%L)',:'next_snap'),'40001');
SELECT pg_temp.assert_true(geo.status()->>'snapshot_id'=:'snap','failed activation preserves catalogue');
SELECT geo.activate(:'next_snap',:'snap');
SELECT pg_temp.assert_true(geo.status()->>'snapshot_id'=:'next_snap','CAS activation succeeds');
SELECT pg_temp.expect_error(format('SELECT geo.activate(%L,%L)',:'snap',:'next_snap'),'55000');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-11-30') AS old_snap \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.expect_error(format('SELECT geo.activate(%L,%L)',:'old_snap',:'next_snap'),'22023');
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-12-03') AS bad_snap \gset
RESET SESSION AUTHORIZATION;
DELETE FROM geo.civic_numbers WHERE snapshot_id=:'bad_snap' AND access_id='9';
SELECT pg_temp.expect_error(format('SELECT geo.activate(%L,%L)',:'bad_snap',:'next_snap'),'22023');
SELECT pg_temp.assert_true(geo.status()->>'snapshot_id'=:'next_snap','bad counts preserve old result');
SELECT pg_temp.expect_error(format($q$SELECT geo.load_accesses(%L,'[{"access_id":"99","street_id":"99","civic":"1"}]')$q$,:'bad_snap'),'23503');
SELECT pg_temp.expect_error(format($q$SELECT geo.load_accesses(%L,'[{"access_id":"98","street_id":"1","civic":"99","longitude":12.5}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT geo.load_accesses(%L,'[{"access_id":"98","street_id":"1","civic":"99","longitude":"NaN","latitude":41.9,"method":"3"}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT geo.load_streets(%L,'[{"street_id":"99","municipality_code":"058090","name":"VIA ESTRANEA","declared_accesses":0}]')$q$,:'bad_snap'),'23514');
SELECT pg_temp.expect_error(format($q$SELECT geo.load_accesses(%L,'[{"access_id":"1","street_id":"1","civic":"2"}]')$q$,:'bad_snap'),'23505');
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.address_status();
SELECT pg_temp.expect_error('SELECT * FROM geo.civic_numbers','42501');
SELECT pg_temp.expect_error('SELECT * FROM sources.contents','42501');
SELECT pg_temp.expect_error(format('SELECT api.address_activate(%L)',:'snap'),'42501');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.expect_error('DELETE FROM geo.address_builds','42501');
SELECT pg_temp.expect_error('SELECT geo.require_staging(gen_random_uuid())','42501');
RESET SESSION AUTHORIZATION;
ROLLBACK;
