-- Continue the visitor fixture. Start both reservations before a policy change.
SELECT gen_random_uuid() AS late \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.visitor_upload_begin(:'cid',:'late',5,:'file') AS slot5 \gset
SELECT api.visitor_upload_begin(:'cid',:'late',1,:'file') AS slot1 \gset
SELECT api.visitor_upload_finish(id,:'d1'::jsonb||jsonb_build_object('key','visitor/'||id),'clean')
    FROM unnest(ARRAY[:'slot1',:'slot5']::uuid[]) id;
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write',:'cid');
SELECT api.visitor_configure(:'cid',1,'{"max_files":1}','Limit new submissions');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_submit(:'cid',:'batch',repeat('a',64),
    '{"kind":"new_service"}',:'handles')=:'just_files','committed receipt survives limit change');
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,repeat(''c'',64),%L,%L)',
    :'cid',:'late',:'form',ARRAY[:'slot5']::uuid[]),'22023','invalid_file_set');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM catalogue.reports WHERE request_key=:'late')
    AND (SELECT count(*)=2 FROM sources.visitor_uploads WHERE request_key=:'late'
        AND state='clean' AND report_id IS NULL),'no report or partial attachment');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'cid',:'late',repeat('c',64),:'form',ARRAY[:'slot1']::uuid[]) AS last_receipt \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT '{"public":false,"ai_allowed":false}' AS policy \gset
SELECT api.visitor_admit(:'cid',:'last_receipt',:'slot1',0,:'policy','Review') AS admitted \gset
SELECT pg_temp.assert_true(api.visitor_admit(:'cid',:'last_receipt',:'slot1',0,:'policy','Review')=:'admitted',
    'bound admission replay');
SELECT pg_temp.assert_true((SELECT e#>>'{descriptor,acquisition_id}'=:'admitted'
    FROM api.visitor_evidence(:'cid',:'last_receipt') e),'same actor sees own evidence');
SELECT pg_temp.expect_error(format('SELECT api.visitor_admit(%L,%L,%L,0,%L,''Review'')',
    :'cid',:'last_receipt',:'u1',:'policy'),'42501');
ROLLBACK;

SELECT (:'handles'::uuid[])[1] AS clean \gset
SELECT format('SELECT api.visitor_admit(%L,%L,%L,0,%L,''verified'')',
    :'cid',:'report',:'u1',:'policy') AS replay,
    format('SELECT api.visitor_admit(%L,%L,%L,0,%L,''Review'')',
    :'cid',:'just_files',:'clean',:'policy') AS admit \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read',:'cid');
SELECT pg_temp.assert_true((SELECT e#>>'{descriptor,acquisition_id}'=:'acq'
    FROM api.visitor_evidence(:'cid',:'report') e),'read binding');
SELECT pg_temp.expect_error(:'admit','42501');
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write',:'other');
SELECT pg_temp.expect_error(format('SELECT api.visitor_evidence(%L,%L)',:'cid',:'report'),'42501');
SELECT pg_temp.expect_error(:'replay','42501');
SELECT pg_temp.expect_error(:'admit','42501');
ROLLBACK;

-- Model rights lost since admission. Keep the independent registry fence
-- and all test mutations inside a transaction that never commits.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_ops;
SELECT api.registry_begin(gen_random_uuid());
RESET SESSION AUTHORIZATION;
SELECT created_by AS creator FROM catalogue.catalogues WHERE catalogue_id=:'cid' \gset
SAVEPOINT before_loss;
DELETE FROM access.grants WHERE actor_id=:'creator' AND kind='source'
    AND resource_id=:'origin' AND capability='evidence';
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write',:'cid');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.visitor_evidence(:'cid',:'report'))
    AND (SELECT count(*)=5 FROM api.visitor_evidence(:'cid',:'just_files')),'only quarantine still visible');
SELECT pg_temp.expect_error(:'replay','42501');
SELECT pg_temp.expect_error(:'admit','42501');
ROLLBACK TO before_loss;
DELETE FROM access.grants WHERE actor_id=:'creator' AND kind='catalogue'
    AND resource_id=:'cid' AND capability='evidence';
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write',:'cid');
SELECT pg_temp.expect_error(format('SELECT api.visitor_evidence(%L,%L)',:'cid',:'report'),'42501');
SELECT pg_temp.expect_error(:'replay','42501');
SELECT pg_temp.expect_error(:'admit','42501');
ROLLBACK TO before_loss;
INSERT INTO sources.suppressions(acquisition_id,actor_id,reason) VALUES(:'acq',:'creator','Withheld');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write',:'cid');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.visitor_evidence(:'cid',:'report')),'suppressed');
SELECT pg_temp.expect_error(:'replay','42501');
ROLLBACK;
