\ir helpers.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT gen_random_uuid() AS creation,gen_random_uuid() AS rename,gen_random_uuid() AS work \gset
SELECT api.preparation_create(:'creation','Roma') AS pid \gset
SELECT pg_temp.assert_true(api.preparation_rename(:'pid',:'rename',0,'Roma Nord','Zone')=1,'rename');
SELECT pg_temp.assert_true(api.preparation_rename(:'pid',:'rename',0,'Roma Nord','Zone')=1,'lost reply');
SELECT pg_temp.assert_true(api.preparation_create(:'creation','Roma')=:'pid'
    AND api.preparation_read(:'pid')->>'title'='Roma Nord','original creation');
SELECT pg_temp.expect_error(format('SELECT api.preparation_create(%L,''Roma Nord'')',:'creation'),'40001');
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),1,'' '',''test'')',:'pid'),'22023');
SELECT api.catalogue_create(gen_random_uuid(),'test18','First catalogue') AS cid \gset
SELECT api.catalogue_overview(:'cid')->>'intake_id' AS reserved \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),0,''X'',''test'')',:'reserved'),'42501');
SELECT api.intake_setting(:'cid',true,'Synthetic');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'cid',gen_random_uuid(),repeat('9',64),
    '{"kind":"new_service","entries":[{"name":"Sportello Girasole"}]}','{}') AS rid \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_detail(:'cid',:'rid')#>>'{entries,0,entry_id}' AS entry \gset
SELECT api.report_prepare(:'cid',:'rid',:'entry',0,:'work','Verify') AS opened \gset
SELECT pg_temp.assert_true(api.report_prepare(:'cid',:'rid',:'entry',0,:'work','Verify')=:'opened','retry');
SELECT :'opened'::jsonb->>'preparation_id' AS sheet,:'opened'::jsonb->>'item_version' AS pin \gset
SELECT pg_temp.assert_true(:'sheet'<>:'reserved' AND api.preparation_read(:'sheet')#>>'{items,0,state}'='partial',
    'independent private draft');
SELECT pg_temp.expect_error(format('SELECT api.report_action(%L,%L,%L,1,''accept'',''Incomplete'',%L)',
    :'cid',:'rid',:'entry',:'pin'),'40001');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('9',64))='reviewing','prepare does not accept');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.preparation_save(:'sheet',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'rid',
    'expected',:'pin','kind','service','state','ready','body','{"name":"Girasole","original_language":"it"}'::jsonb)),
    'Validated submission')#>>'{items,0,item_version}' AS ready \gset
SELECT api.preparation_freeze(:'sheet',gen_random_uuid(),2,'Review') AS frozen \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),0)',:'cid',:'sheet',:'frozen'),'42501');
SELECT api.report_action(:'cid',:'rid',:'entry',1,'accept','Reviewed',:'ready');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('9',64))='accepted','final decision');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_action(:'cid',:'rid',:'entry',2,'reopen','Review');
SELECT api.report_action(:'cid',:'rid',:'entry',3,'dismiss','Unknown');
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2)',:'cid',:'sheet',:'frozen'),'42501');
ROLLBACK;
