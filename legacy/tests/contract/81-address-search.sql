BEGIN;
\ir helpers.sql
\ir catalogue-fixture.sql
SELECT pg_temp.expect_error($q$SELECT address_catalog.suggest('ostiense')$q$,'55000','catalogue_unavailable');
SELECT pg_temp.catalogue_fixture('2026-12-01',20) AS snap \gset
SELECT address_catalog.activate(:'snap');
SELECT pg_temp.assert_true(address_catalog.search_key('V.le Guglielmo Màrconi')='viale guglielmo marconi','case accent abbreviation');
SET LOCAL ROLE egi_catalog_reader;
SELECT pg_temp.assert_true(address_catalog.suggest('os')->>'outcome'='insufficient_input','three-character bound');
SELECT pg_temp.assert_true(address_catalog.suggest(' v. ')->>'outcome'='insufficient_input','abbreviation expansion cannot bypass trimmed length bound');
SELECT pg_temp.assert_true(address_catalog.suggest('zzzzzzz')->>'outcome'='no_match','true no match');
SELECT pg_temp.assert_true(address_catalog.suggest('ostiense')->'suggestions'->0->>'street_id'='1','name without type');
SELECT pg_temp.assert_true(address_catalog.suggest('ostiensse')->'suggestions' @> '[{"street_id":"1"}]','real trigram typo matching');
SELECT pg_temp.assert_true(address_catalog.suggest('marconi')->'suggestions' @> '[{"street_id":"3"}]','inside name word');
SELECT pg_temp.assert_true(address_catalog.suggest('v.le guglielmo marconi')->'suggestions'->0->>'street_id'='3','street type abbreviation');
SELECT pg_temp.assert_true(address_catalog.suggest('  v.le guglielmo marconi  ')->>'original'='  v.le guglielmo marconi  ' AND
 address_catalog.suggest('ostiensse')->'suggestions'->0->'address'->>'original'='ostiensse','original abbreviation typo and whitespace retained');
SELECT pg_temp.assert_true(address_catalog.suggest('v.le')->'suggestions' @> '[{"kind":"street_type","refinement":"viale "}]','standalone abbreviation');
SELECT pg_temp.assert_true(address_catalog.suggest('via')->'suggestions' @> '[{"kind":"street_type","refinement":"via "}]','optional street-type refinement');
SELECT pg_temp.assert_true(address_catalog.suggest('Via Ostiense 12/A')->'suggestions' @> '[{"street_id":"1","membership":"catalogued","access_id":"3"}]','full address with exponent');
SELECT pg_temp.assert_true(address_catalog.suggest('Via Ostiense, 12A')->'suggestions' @> '[{"access_id":"3"}]','comma civic');
SELECT pg_temp.assert_true(address_catalog.suggest('VIA XX SETTEMBRE 20')->'suggestions' @> '[{"street_id":"2","kind":"street"}]','numeric street name not civic');
SELECT pg_temp.assert_true(address_catalog.suggest('VIA ROMA 2000')->'suggestions' @> '[{"street_id":"4","kind":"street"}]','numeric street ending not silently parsed as civic');
SELECT pg_temp.assert_true(address_catalog.suggest('1','1')->'suggestions'->0->>'access_id'='4','first-digit civic refinement and numeric order');
SELECT pg_temp.assert_true(address_catalog.suggest('12A','1')->'suggestions'->0->>'access_id'='3','suffix refinement');
SELECT pg_temp.assert_true(jsonb_array_length(address_catalog.suggest('2','1')->'suggestions')=10,'server-side civic suggestion cap');
SELECT pg_temp.assert_true(address_catalog.address('1','2019')->>'membership'='catalogued','exact lookup beyond first ten prefix suggestions');
SELECT pg_temp.assert_true(address_catalog.address('1','12/A')->>'access_id'='3' AND
 address_catalog.address('1','12A')->>'access_id'='3','reuse conservative civic equivalence');
SELECT pg_temp.assert_true(address_catalog.address('1','12')->>'membership'='free' AND
 address_catalog.address('1','12')->'point'='null','base number cannot inherit suffixed coordinates');
SELECT pg_temp.assert_true(address_catalog.address('1','12-A')->>'membership'='free','hyphen suffix is not folded');
SELECT pg_temp.assert_true(address_catalog.address('1','interno 2')->>'membership'='free' AND
 address_catalog.address('1','2 interno 4')->>'membership'='free','qualifiers cannot vanish into a catalogued civic');
SELECT pg_temp.assert_true(address_catalog.address('1',' 3 ')->'original'->>'civic'=' 3 ','composition retains original civic');
SELECT pg_temp.assert_true(address_catalog.address('1','97')->>'membership'='catalogued' AND
 address_catalog.address('1','97')->>'point_kind'='absent','catalogued point genuinely missing');
SELECT pg_temp.assert_true(address_catalog.address('1','3')->>'membership'='free' AND
 address_catalog.address('1','3')->>'point_kind'='absent','free civic no default estimate');
SELECT pg_temp.assert_true(address_catalog.address('1','2')->'point'->>'longitude'='12.5' AND
 address_catalog.address('1','2')->'point'->>'crs'='EPSG:6706' AND
 address_catalog.address('1','2')->'point'->>'source_method'='3','exact source coordinate and provenance retained');
SELECT pg_temp.assert_true(address_catalog.address('1','3',NULL,true)->>'point_kind'='interpolated_civic' AND
 address_catalog.address('1','3',NULL,true)->>'membership'='free','estimate never confers membership');
SELECT pg_temp.assert_true(abs((address_catalog.address('1','3',NULL,true)->'point'->>'longitude')::float8-12.5005)<0.000001,'metric midpoint location');
SELECT pg_temp.assert_true(address_catalog.address('1','3/A',NULL,true)->>'point_kind'='absent','no suffix interpolation');
SELECT pg_temp.assert_true(address_catalog.address('1','0',NULL,true)->'diagnoses' @> '["insufficient_anchors"]','no extrapolation');
SELECT pg_temp.assert_true(address_catalog.address('3','15',NULL,true)->'diagnoses' @> '["insufficient_anchors"]','no cross-parity interpolation');
SELECT pg_temp.assert_true(address_catalog.address('3','14',NULL,true)->'diagnoses' @> '["anchors_too_far"]','200m upper bound');
SELECT pg_temp.assert_true(address_catalog.address('1')->>'point_kind'='absent' AND
 address_catalog.address('1',NULL,NULL,true)->>'point_kind'='street_representative','street estimate default off explicit on');
SELECT pg_temp.assert_true(address_catalog.address('2',NULL,NULL,true)->'diagnoses' @> '["no_source_points"]','street without source points');
SELECT pg_temp.assert_true(address_catalog.address('1','2')->'address'->'zip'='null' AND
 address_catalog.address('1','2')->'address'->>'country'='IT','postal unknown stays unknown');
SELECT pg_temp.expect_error($q$SELECT address_catalog.address('missing')$q$,'P0002','street_missing');
SELECT pg_temp.expect_error($q$SELECT address_catalog.address('1',NULL,gen_random_uuid())$q$,'40001','snapshot_changed');
SELECT pg_temp.expect_error($q$SELECT address_catalog.suggest(repeat('a',201))$q$,'22023');
SELECT pg_temp.expect_error('SELECT * FROM address_catalog.streets','42501');
SELECT pg_temp.expect_error('SELECT editorial.lookup_civic_points(''IT'',''Roma'',''Via Ostiense 2'')','42501');
SELECT pg_temp.expect_error('SELECT * FROM data.locations','42501');
RESET ROLE;
SAVEPOINT metric_case;
INSERT INTO address_catalog.accesses(snapshot_id,access_id,street_id,civic,metric,longitude,latitude,method,point_m)
 SELECT snapshot_id,'11',street_id,'','1234',longitude,latitude,method,point_m FROM address_catalog.accesses
 WHERE snapshot_id=:'snap' AND access_id='4';
SELECT pg_temp.assert_true(address_catalog.address('1','metri 1234')->>'membership'='catalogued' AND
 address_catalog.address('1','metri 1234')->'civic_components'->>'metric'='1234','metric identity preserved in metres');
SELECT pg_temp.assert_true(address_catalog.address('1','1234')->>'membership'='free','metric qualifier cannot vanish');
SELECT pg_temp.assert_true(address_catalog.suggest('1234','1')->'suggestions' @> '[{"access_id":"11","membership":"catalogued"}]','metric prefix keeps the explicit metre label');
ROLLBACK TO metric_case;
-- Synthetic metric fixture isolates the inclusive threshold from geodetic round-trip noise.
UPDATE address_catalog.accesses SET point_m=public.ST_Translate((SELECT point_m FROM address_catalog.accesses
 WHERE snapshot_id=:'snap' AND access_id='4'),200,0) WHERE snapshot_id=:'snap' AND access_id='5';
SELECT pg_temp.assert_true(address_catalog.address('1','3',NULL,true)->>'point_kind'='interpolated_civic','exactly 200m inclusive');
UPDATE address_catalog.accesses SET point_m=public.ST_Translate(point_m,0.001,0) WHERE snapshot_id=:'snap' AND access_id='5';
SELECT pg_temp.assert_true(address_catalog.address('1','3',NULL,true)->'diagnoses' @> '["anchors_too_far"]','above 200m refused');
UPDATE address_catalog.accesses SET point_m=public.ST_Translate(point_m,-0.002,0) WHERE snapshot_id=:'snap' AND access_id='5';
SELECT pg_temp.assert_true(address_catalog.address('1','3',NULL,true)->>'point_kind'='interpolated_civic','below 200m accepted');
INSERT INTO address_catalog.accesses(snapshot_id,access_id,street_id,civic,longitude,latitude,method,point_m)
 SELECT snapshot_id,'10',street_id,'01',longitude,latitude,method,point_m FROM address_catalog.accesses
 WHERE snapshot_id=:'snap' AND access_id='4';
SELECT pg_temp.assert_true(address_catalog.address('1','3',NULL,true)->'diagnoses' @> '["ambiguous_anchors"]','competing source anchors refused');
EXPLAIN (ANALYZE,BUFFERS,COSTS OFF) SELECT address_catalog.suggest('ostiensse');
ROLLBACK;
