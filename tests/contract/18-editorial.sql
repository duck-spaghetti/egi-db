\ir helpers.sql
\ir activation-check.sql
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
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),1,%L,''Title'')',
    :'pid',blank),'22023','invalid_rename')
    FROM unnest(ARRAY[E'\t\n',U&'\00A0\200B\FEFF',U&'\FE0F',U&'\034F',U&'\+0E0100',
        U&'\180B\2060\3164',repeat('x',201)]) AS blank;
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),1,''Roma'',%L)',
    :'pid',E'\r\n\t'),'22023','invalid_rename');
SELECT pg_temp.assert_true(api.preparation_rename(:'pid',gen_random_uuid(),1,repeat('è',200),'Città')=2,
    '200 characters, independent of byte length');
SELECT pg_temp.expect_error(format('SELECT api.preparation_create(gen_random_uuid(),%L)',blank),'22023','invalid_workspace')
    FROM unnest(ARRAY[U&'\FE0F',U&'\034F',U&'\+0E0100',repeat('x',201)]) AS blank;
SELECT api.preparation_create(gen_random_uuid(),U&'Centro \2764\FE0F') AS visible \gset
SELECT pg_temp.assert_true(api.preparation_read(:'visible')->>'title'=U&'Centro \2764\FE0F',
    'preserve a variation selector following visible text');
SELECT api.catalogue_create(gen_random_uuid(),'test18','First catalogue') AS cid \gset
SELECT api.catalogue_overview(:'cid')->>'intake_id' AS reserved \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_rename(%L,gen_random_uuid(),0,''X'',''test'')',:'reserved'),'42501');
SELECT api.intake_setting(:'cid',true,'Synthetic');
SAVEPOINT invisible_report;
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'cid',gen_random_uuid(),repeat('9',64),
    '{"kind":"new_service","entries":[{"name":"\ufe0f"}]}','{}') AS hidden \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.report_detail(:'cid',:'hidden')#>>'{entries,0,entry_id}' AS hidden_entry \gset
SELECT api.report_prepare(:'cid',:'hidden',:'hidden_entry',0,:'work','Verify')->>'preparation_id' AS fallback \gset
SELECT pg_temp.assert_true(api.preparation_read(:'fallback')->>'title'='Segnalazione '||:'hidden',
    'untrusted invisible input has a readable working title');
ROLLBACK TO invisible_report;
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
-- The selected ready revision carries values from an earlier edit.
-- Only the version entering the catalogue needs final acceptance.
SELECT api.preparation_save(:'sheet',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'rid',
    'expected',:'ready','kind','service','state','ready','body',
    '{"name":"Girasole","original_language":"it","description":"Reviewed"}'::jsonb)),
    'Additional check')#>>'{items,0,item_version}' AS ready \gset
SELECT api.preparation_freeze(:'sheet',gen_random_uuid(),3,'Review') AS frozen \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),0)',:'cid',:'sheet',:'frozen'),'42501');
SELECT api.report_action(:'cid',:'rid',:'entry',1,'accept','Reviewed',:'ready');
SET LOCAL SESSION AUTHORIZATION fixture_submitter;
SELECT pg_temp.assert_true(api.visitor_status(repeat('9',64))='accepted','final decision');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SAVEPOINT approved_report;
SELECT api.catalogue_overview(:'cid')->>'revision' AS seq \gset
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),:seq) AS staged \gset
SELECT api.adoption_apply(:'cid',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Adopt reviewed service') AS adopted \gset
RESET SESSION AUTHORIZATION;
SELECT l.listing_id AS simple,l.head AS simple_head,l.anchor AS item FROM catalogue.listings l
    JOIN catalogue.support s ON s.listing_version=l.head
    WHERE l.catalogue_id=:'cid' AND s.item_version=:'ready' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.revise_listing(:'cid',:'simple',:'simple_head',
    '{"name":"Girasole","original_language":"it"}','{}','Correct independently') AS independent \gset
SELECT api.adoption_stage(:'cid',:'sheet',:'frozen',gen_random_uuid(),
    (:'independent'::jsonb->>'revision')::bigint,NULL,true) AS detached \gset
SELECT :'detached'::jsonb->>'adoption_id' AS aid \gset
SELECT api.adoption_resolve(:'cid',:'aid',(:'detached'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'item']::uuid[],NULL,'{}','Keep the reviewed values',
    (:'independent'::jsonb->>'listing_id')::uuid)->>'token' AS kept \gset
SELECT api.adoption_apply(:'cid',:'aid',:'kept','Remove last support') AS next_revision \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),:next_revision,NULL,'Independent service') AS candidate \gset
SELECT api.release_review(:'cid',:'candidate',true,'Approved') AS review \gset
SAVEPOINT still_accepted;
SELECT api.release_activate(:'cid',:'candidate',:'review',NULL,'Accepted');
SELECT pg_temp.assert_true(api.public_sequence(:'cid')->>'release_id'=:'candidate','accepted exact pin');
ROLLBACK TO still_accepted;
SELECT api.report_action(:'cid',:'rid',:'entry',2,'reopen','Review');
SELECT pg_temp.expect_activation_denied(:'cid','Reopened');
SAVEPOINT approve_other_version;
SELECT api.preparation_save(:'sheet',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key',:'rid',
    'expected',:'ready','kind','service','state','ready','body',
    '{"name":"New Girasole","original_language":"it"}'::jsonb)),
    'Changed input')#>>'{items,0,item_version}' AS newer \gset
SELECT api.report_action(:'cid',:'rid',:'entry',3,'accept','Approve a different pin',:'newer');
SELECT pg_temp.expect_activation_denied(:'cid','Wrong approval');
ROLLBACK TO approve_other_version;
SELECT api.report_action(:'cid',:'rid',:'entry',3,'dismiss','Unknown');
SELECT pg_temp.expect_activation_denied(:'cid','Dismissed');
SELECT pg_temp.assert_true(api.public_sequence(:'cid')->'release_id'='null','no publication');
ROLLBACK TO approved_report;
SELECT api.report_action(:'cid',:'rid',:'entry',2,'reopen','Review');
SELECT api.report_action(:'cid',:'rid',:'entry',3,'dismiss','Unknown');
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2)',:'cid',:'sheet',:'frozen'),'42501');
ROLLBACK;
