\ir helpers.sql
-- I4, M3. Repeat with the service logins, including real batches and activation.
BEGIN;
\ir catalogue-fixture.sql
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT pg_temp.catalogue_fixture('2026-12-01') AS build \gset
SELECT pg_temp.assert_true(api.address_activate(:'build')->>'snapshot_id'=:'build','reference writer activation');
SELECT pg_temp.assert_true(api.address_status()->>'crs'='EPSG:6706','source reference');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.assert_true(api.address_lookup('1','12a',:'build')->>'access_id'='3','independent map reader');
SELECT pg_temp.expect_error('SELECT api.address_activate(gen_random_uuid())','42501');
ROLLBACK;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT api.territory_save('058091',NULL,'Roma',
    '{"type":"Polygon","coordinates":[[[12,41],[13,41],[13,42],[12,42],[12,41]]]}') AS area \gset
SELECT pg_temp.assert_true((SELECT revision_id=(:'area'::jsonb->>'revision_id')::uuid
    FROM api.territories() WHERE code='058091'),'exact territory');
SELECT pg_temp.expect_error($q$SELECT api.territory_save('058091',NULL,'Roma')$q$,'40001');
RESET SESSION AUTHORIZATION;
SELECT actor_id AS ref_actor FROM access.actors WHERE database_role='fixture_reference' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.source_register(gen_random_uuid(),'{"name":"Source labels","source_kind":"guide"}') AS source \gset
SELECT api.set_grants('source',:'source',:'ref_actor','{read}');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_reference;
SELECT replace('{"name":"Needs","axes":[{"code":"needs","label":"Needs","terms":[
    {"code":"care","label":"Cura"},{"code":"food","label":"Pasti","broader":["care"]},
    {"code":"prior","label":"Former","until":"2022-01-01"}],
    "mappings":[{"source_id":"SOURCE","version":"2","label":"pasto","term":"food"}]}]}','SOURCE',:'source') AS vocabulary \gset
SELECT api.vocabulary_release('needs','1',:'vocabulary') AS vocab \gset
SELECT pg_temp.assert_true(api.vocabulary_release('needs','1',:'vocabulary')=:'vocab','bundle replay');
SELECT pg_temp.expect_error(format('SELECT api.vocabulary_release(''needs'',''1'',%L)',
    replace(:'vocabulary','Pasti','Acqua')),'40001');
SELECT api.vocabulary_release('needs','2',NULL,:'vocab') AS fork \gset
SELECT axis_id AS axis FROM api.vocabulary_axes(:'vocab') WHERE axis_code='needs' \gset
SELECT pg_temp.assert_true(:'fork'<>:'vocab' AND (SELECT count(*)=2 FROM api.vocabulary_terms(:'fork',:'axis'))
    AND (SELECT cardinality(broader)=1 AND t.term_id=m.term_id AND m.mapping_version='2'
        FROM api.vocabulary_terms(:'vocab',:'axis','past') t
        CROSS JOIN api.vocabulary_mapping(:'vocab',:'axis',:'source') m),'fork, hierarchy and exact mapping');
SELECT pg_temp.expect_error(format('SELECT api.vocabulary_release(''needs'',''3'',%L)',
    replace(:'vocabulary','"label":"Cura"','"label":"Cura","broader":["food"]')),'22023','cyclic_vocabulary');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.vocabulary_axes() WHERE version='3'),'no partial load');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.vocabulary_mapping(%L,%L,%L)',:'vocab',:'axis',:'source'),'42501');
SELECT pg_temp.expect_error('SELECT api.vocabulary_release(NULL,NULL,NULL)','42501');
ROLLBACK;
