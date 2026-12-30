\ir helpers.sql
SELECT actor_id AS writer FROM access.actors WHERE database_role='fixture_evidence' \gset
SELECT gen_random_uuid() AS req,gen_random_uuid() AS route,repeat('5',64) AS code,
    '{"kind":"general","text":"Mobile office","urls":["https://example.org"],"private":{"email":"vis@example.org","consent":true}}' AS form,
    jsonb_build_object('size',2,'media_type','image/png','sha256',encode(sha256(convert_to('ok','UTF8')),'hex')) AS file \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.catalogue_create(gen_random_uuid(),'visitor16','Visitor intake') AS cid \gset
SELECT api.catalogue_create(gen_random_uuid(),'visitor16b','Other intake') AS other \gset
SELECT api.visitor_policy(:'cid')->>'source_id' AS origin \gset
SELECT pg_temp.assert_true(api.visitor_policy(:'other')->>'source_id'<>:'origin','unique origin');
SELECT api.set_grants('source',:'origin',:'writer','{read,edit,evidence}');
SELECT pg_temp.expect_error(format('SELECT api.visitor_configure(%L,0,''{"max_files":6}'',''limit'')',:'cid'),'22023');
SELECT api.visitor_configure(:'cid',0,'{"general":true,"attachments":true}','enable');
SELECT pg_temp.expect_error(format('SELECT api.visitor_configure(%L,0,''{}'',''stale'')',:'cid'),'40001');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(NOT api.visitor_policy(:'cid')?'source_id','no private origin');
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,%L,%L,''{}'')',:'cid',:'req',:'code',:'form'),'42501');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.intake_setting(:'cid',true,'open');
COMMIT;
SET SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,gen_random_uuid(),%L)',:'origin',
    jsonb_build_object('operation','original','resource','x','sha256',repeat('2',64),'byte_length',2,
    'media_type','image/png','acquired_at',NULL,'provenance','{}'::jsonb)),'42501');
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,%L,6,%L)',:'cid',:'req',:'file'),'22023');
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,%L,1,%L)',:'cid',:'req',
    :'file'::jsonb||'{"size":5242881}'),'22023');
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,%L,1,%L)',:'cid',:'req',
    :'file'::jsonb||'{"media_type":"image/svg+xml"}'),'22023');
BEGIN;
SELECT api.visitor_upload_begin(:'cid',:'req',1,:'file') AS u1 \gset
SELECT api.visitor_upload_begin(:'cid',:'req',2,:'file') AS u2 \gset
SELECT :'file'::jsonb||jsonb_build_object('region','fixture','bucket','private','key','visitor/'||:'u1') AS d1 \gset
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_finish(%L,%L,''clean'')',:'u1',:'d1'),'22023');
COMMIT;
SELECT pg_temp.assert_true(api.visitor_upload_begin(:'cid',:'req',1,:'file')=:'u1','stable intent');
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_finish(%L,%L,''clean'')',:'u1',
    :'d1'::jsonb||'{"size":3}'),'22000');
SELECT api.visitor_upload_finish(:'u1',:'d1','clean');
SELECT pg_temp.assert_true(api.visitor_upload_finish(:'u1',:'d1','clean')->>'state'='clean','receipt replay');
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_finish(%L,%L,''rejected'')',:'u1',:'d1'),'40001');
SELECT api.visitor_upload_finish(:'u2',:'d1'::jsonb||jsonb_build_object('key','visitor/'||:'u2'),'clean');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_submitter;
SELECT ARRAY[:'u1',:'u2']::uuid[] AS uploads \gset
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,%L,%L,%L)',:'cid',:'req',:'code',
    :'form'::jsonb||'{"entries":[{"public":true}]}',:'uploads'),'22023');
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,%L,%L,%L)',:'cid',:'req',:'code',
    :'form'::jsonb||'{"private":{"email":"no"}}',:'uploads'),'22023');
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,%L,%L,%L)',:'cid',:'req',:'code',
    :'form',ARRAY[:'u1',:'u1']::uuid[]),'22023');
SELECT api.visitor_submit(:'cid',:'req',:'code',:'form',:'uploads') AS report \gset
SELECT pg_temp.assert_true(api.visitor_submit(:'cid',:'req',:'code',:'form',:'uploads')=:'report'
    AND api.visitor_status(:'code')='received','replay');
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,%L,%L,%L)',:'cid',:'req',:'code',
    :'form'::jsonb||'{"text":"changed"}',:'uploads'),'40001');
SELECT pg_temp.expect_error('SELECT api.visitor_status(repeat(''0'',64))','42501');
SELECT pg_temp.expect_error(format('SELECT api.visitor_evidence(%L,%L)',:'cid',:'report'),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.visitor_evidence(:'cid',:'report')),'quarantine review');
SELECT pg_temp.expect_error(format('SELECT api.visitor_evidence(%L,%L)',:'other',:'report'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.visitor_admit(%L,%L,%L,0,''{"public":false,"ai_allowed":true}'',''AI'')',
    :'cid',:'report',:'u1'),'22023');
SELECT api.visitor_admit(:'cid',:'report',:'u1',0,'{"public":false,"ai_allowed":false}','verified') AS acq \gset
SELECT pg_temp.assert_true(api.visitor_admit(:'cid',:'report',:'u1',0,'{"public":false,"ai_allowed":false}','verified')=:'acq',
    'admission replay');
SELECT '{"kind":"new_service","entries":[{"name":"Mobile centre"}]}' AS target \gset
SELECT pg_temp.expect_error(format('SELECT api.visitor_route(%L,%L,1,%L,%L,''cycle'')',
    :'cid',:'report',:'route',:'target'::jsonb||'{"kind":"general"}'),'22023');
SELECT api.visitor_route(:'cid',:'report',1,:'route',:'target','review service') AS child \gset
SELECT pg_temp.assert_true(api.visitor_route(:'cid',:'report',1,:'route',:'target','review service')=:'child'
    AND api.report_detail(:'cid',:'child')->>'visitor_parent'=:'report','linked once');
SELECT api.report_detail(:'cid',:'child')#>>'{entries,0,entry_id}' AS entry \gset
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(:'code')='reviewing','child under review');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cid',:'child',:'entry',0,'dismiss','not verified');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(:'code')='archived','child closed');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cid',:'child',:'entry',1,'reopen','review again');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(:'code')='reviewing','reopened');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cid',:'child',:'entry',2,'dismiss','not verified');
COMMIT;
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM sources.acquisitions WHERE source_id=:'origin'
    AND provenance @> '{"public":false,"ai_allowed":false}'),'only one identical file admitted');
UPDATE catalogue.visitor_receipts SET closed_at=now()-interval '91 days' WHERE report_id=:'report';
SET SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.visitor_status(%L)',:'code'),'42501');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_ops;
SELECT pg_temp.assert_true((api.visitor_cleanup(100,false)->>'uploads')::int>=1,'disposal preview');
SELECT api.visitor_cleanup(100,true);
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM api.visitor_disposal(100) x WHERE x->>'upload_id'=:'u2'),'queue');
SELECT jsonb_build_object('key','visitor/'||:'u2','verified_absent',true) AS receipt \gset
SELECT pg_temp.expect_error(format('SELECT api.visitor_disposed(%L,%L)',:'u2',
    :'receipt'::jsonb||'{"verified_absent":false}'),'22023');
SELECT api.visitor_disposed(:'u2',:'receipt');
SELECT pg_temp.assert_true(api.visitor_disposed(:'u2',:'receipt'),'ack replay');
SELECT pg_temp.expect_error(format('SELECT api.visitor_disposed(%L,%L)',:'u1',:'receipt'),'22023');
RESET SESSION AUTHORIZATION;

SELECT gen_random_uuid() AS batch,gen_random_uuid() AS lots,gen_random_uuid() AS msg \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT count(api.visitor_upload_begin(:'cid',:'lots',n,:'file'::jsonb||'{"size":5242880}'))
    FROM generate_series(1,3) n;
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,%L,4,%L)',:'cid',:'lots',:'file'),'22023');
SELECT array_agg(api.visitor_upload_begin(:'cid',:'batch',n,:'file') ORDER BY n) AS handles
    FROM generate_series(1,5) n \gset
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,%L,repeat(''a'',64),''{"kind":"new_service"}'',%L)',
    :'cid',:'batch',:'handles'),'55000');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM catalogue.reports WHERE request_key=:'batch'),'atomic attach');
SET SESSION AUTHORIZATION fixture_evidence;
SELECT count(api.visitor_upload_finish(id,:'d1'::jsonb||jsonb_build_object('key','visitor/'||id),'clean'))
    FROM unnest(:'handles'::uuid[]) id;
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,gen_random_uuid(),repeat(''d'',64),%L,''{}'')',
    :'cid',:'form'::jsonb||'{"urls":["https://user:pass@example.org"]}'),'22023');
SELECT api.visitor_submit(:'cid',:'batch',repeat('a',64),'{"kind":"new_service"}',:'handles') AS just_files \gset
SELECT api.visitor_submit(:'cid',:'msg',repeat('b',64),:'form','{}') AS useful \gset
SELECT pg_temp.expect_error(format('SELECT api.visitor_submit(%L,gen_random_uuid(),repeat(''b'',64),%L,''{}'')',
    :'cid',:'form'),'40001');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=5 FROM sources.visitor_uploads WHERE report_id=:'just_files')
    AND (SELECT item_id IS NOT NULL FROM catalogue.reports WHERE report_id=:'just_files'),'five files, one item');
UPDATE catalogue.submissions SET expires_at=now()-interval '1 hour' WHERE report_id=:'useful';
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.assert_true(api.report_detail(:'cid',:'useful',true)->'contact'='null','expired contact');
SELECT api.report_detail(:'cid',:'useful')#>>'{entries,0,entry_id}' AS entry \gset
SELECT api.report_action(:'cid',:'useful',:'entry',0,'resolve','Useful');
SAVEPOINT rate;
SELECT api.visitor_configure(:'cid',1,'{"reports_hour":1,"uploads_hour":1}','quota');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('b',64))='accepted','useful response');
SELECT pg_temp.assert_true(api.visitor_submit(:'cid',:'msg',repeat('b',64),:'form','{}')=:'useful','free replay');
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''new_service'',''[{"x":1}]'')',
    :'cid'),'54000');
SET LOCAL SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,gen_random_uuid(),1,%L)',:'cid',:'file'),'54000');
ROLLBACK TO rate;
SELECT api.visitor_configure(:'cid',1,'{"new_service":false}','stop services');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.expect_error(format('SELECT api.report_submit(%L,gen_random_uuid(),''new_service'',''[{"x":1}]'')',
    :'cid'),'42501');
ROLLBACK TO rate;
COMMIT;

-- Admit the origin, then exercise a private file through a real assertion.
-- The synthetic link below simulates a late evidence association before activation.
BEGIN;
\set slug visitor-release
\ir release-fixture.sql
SELECT api.source_admit(:'origin','Reviewed origin');
SAVEPOINT revoke_writer;
SELECT api.registry_begin(gen_random_uuid());
SELECT api.set_grants('source',:'origin',:'writer','{read}');
SET LOCAL SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.expect_error(format('SELECT api.visitor_upload_begin(%L,gen_random_uuid(),1,%L)',
    :'cid',:'file'),'42501');
ROLLBACK TO revoke_writer;
SAVEPOINT suppress_file;
SELECT api.registry_begin(gen_random_uuid());
SELECT api.evidence_suppress(:'origin',:'acq','Protected');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.visitor_evidence(:'cid',:'report')),'suppressed file');
SELECT pg_temp.expect_error(format('SELECT api.visitor_admit(%L,%L,%L,0,''{"public":false,"ai_allowed":false}'',''verified'')',
    :'cid',:'report',:'u1'),'42501');
ROLLBACK TO suppress_file;
SELECT api.preparation_create(gen_random_uuid(),'Visitor evidence') AS workspace \gset
SELECT api.preparation_link(:'workspace',:'acq',0,gen_random_uuid());
SELECT api.preparation_run(:'workspace',gen_random_uuid(),'file','1','{}','{}')->>'run_id' AS job \gset
SELECT api.preparation_ingest(:'workspace',gen_random_uuid(),:'job',:'acq',NULL,convert_to('ok','UTF8'),
    '[{"key":"1","start":0,"end":2,"quote":"ok","facts":{"name":"ok"}}]')
        #>>'{records,0,assertions,name}' AS fact \gset
RESET SESSION AUTHORIZATION;
SELECT EXISTS(SELECT FROM ai.settings WHERE enabled) AS configured \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
\if :configured
SELECT pg_temp.expect_error(format('SELECT api.ai_request(%L,%L,gen_random_uuid())',:'workspace',:'fact'),'42501');
\endif
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,:'r1','Recheck visitor evidence') AS r2 \gset
SELECT api.release_review(:'cat',:'r2',true,'Review') AS approval \gset
RESET SESSION AUTHORIZATION;
SELECT decision_id AS decision FROM cards.value_decisions WHERE revision_id=:'org' AND present LIMIT 1 \gset
INSERT INTO cards.value_evidence(decision_id,assertion_id,relationship) VALUES(:'decision',:'fact','supports');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Publish'')',
    :'cat',:'r2',:'approval',:'r1'),'42501');
ROLLBACK;
