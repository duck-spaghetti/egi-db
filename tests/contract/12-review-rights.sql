-- A catalogue moderator must also be authorized for the private item
-- pins displayed or used in a decision. A report remains actionable
-- without disclosing the protected input.
\ir offer-fixture.sql
SELECT actor_id AS other FROM access.accounts WHERE login_name='testeditor' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'review-12','Access tests') AS cat,
    api.preparation_create(gen_random_uuid(),'Protected') AS pa,
    api.preparation_create(gen_random_uuid(),'Readable') AS pb \gset
SELECT api.set_grants('catalogue',:'cat',:'other','{read,adopt,moderate}');
SELECT api.set_grants('preparation',:'pa',:'other','{read}');
SELECT api.set_grants('preparation',:'pb',:'other','{read,adopt}');
RESET SESSION AUTHORIZATION;
SELECT '{"name":"Centre","original_language":"it"}' AS doc \gset
SELECT pg_temp.offer(:'pa',:'admin','A',:'doc') AS a,pg_temp.offer(:'pb',:'admin','B',:'doc') AS b \gset
SELECT preparation.freeze(:'pa',:'admin','Protected') AS va,preparation.freeze(:'pb',:'admin','Readable') AS vb \gset
SELECT :'a'::jsonb->>'item_id' AS ai,:'a'::jsonb->>'item_version' AS a1,:'b'::jsonb->>'item_id' AS bi \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),0) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Install A');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'write',:'cat') AS verified \gset
SELECT gen_random_uuid() AS key,jsonb_build_array(jsonb_build_array(:'ai',:'bi')) AS pairs \gset
SELECT api.adoption_stage(:'cat',:'pb',:'vb',:'key',1,NULL,false,:'pairs') AS staged \gset
SELECT :'staged'::jsonb->>'adoption_id' AS aid,:'staged'::jsonb->>'token' AS token \gset
SELECT pg_temp.assert_true(api.adoption_stage(:'cat',:'pb',:'vb',:'key',1,NULL,false,:'pairs')=:'staged'::jsonb,
    'identical request for a permitted pair');
SELECT pg_temp.assert_true(strpos(api.adoption_preview(:'cat',:'aid')::text,:'a1')>0,'both inputs available');
SELECT api.adoption_resolve(:'cat',:'aid',:'token','same',ARRAY[:'ai',:'bi']::uuid[],:'doc','{}','One desk') AS merged \gset
SELECT :'merged'::jsonb->>'token' AS reviewed,:'merged'::jsonb->>'listing_id' AS r \gset
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT gen_random_uuid() AS fence \gset
SELECT api.registry_begin(:'fence');
SELECT api.set_grants('preparation',:'pa',:'other','{}');
COMMIT;
SET SESSION AUTHORIZATION fixture_backup;
SELECT api.registry_ack(:'fence',api.registry_export()->>'digest');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'write',:'cat') AS verified \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,%L,1,NULL,false,%L)',
    :'cat',:'pb',:'vb',:'key',:'pairs'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.adoption_preview(%L,%L)',:'cat',:'aid'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.adoption_apply(%L,%L,%L,''After revocation'')',
    :'cat',:'aid',:'reviewed'),'42501');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM api.catalogue_history(:'cat') e WHERE strpos(e::text,:'va')>0),
    'history cannot disclose A through earlier staging');
ROLLBACK;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.adoption_apply(:'cat',:'aid',:'reviewed','Authorized installation');
SELECT api.preparation_save(:'pa',gen_random_uuid(),jsonb_build_array(jsonb_build_object(
    'key','A','kind','service','expected',:'a1','state','ready','body',
    '{"name":"Changed","original_language":"it"}'::jsonb)),'Field update')#>>'{items,0,item_version}' AS a2 \gset
SELECT q->>'report_id' AS report FROM api.report_inbox(:'cat') q WHERE q->>'kind'='source_change' \gset
SELECT pg_temp.assert_true(api.report_detail(:'cat',:'report')#>>'{entries,0,body,pin}'=:'a2','visible exact change');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read',:'cat') AS verified \gset
SELECT api.report_detail(:'cat',:'report') AS redacted \gset
SELECT pg_temp.assert_true(:'redacted'::jsonb#>>'{entries,0,body,event}'='input_changed'
    AND strpos(:'redacted',:'a2')=0 AND strpos(:'redacted',:'a1')=0 AND strpos(:'redacted',:'ai')=0,
    'report still identifies the review task without A');
COMMIT;

-- An inactive input cannot be selected again. An authorized moderator
-- can still detach its previous adoption, retaining R with a reason.
BEGIN;
SELECT revision AS seq FROM preparation.preparations WHERE preparation_id=:'pa' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.registry_begin(gen_random_uuid());
SELECT api.preparation_trash(:'pa',:seq,true,'Close workspace');
SELECT pg_temp.expect_error(format('SELECT api.preparation_read(%L)',:'pa'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2)',
    :'cat',:'pa',:'va'),'42501');
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),2,NULL,true) AS lost \gset
SELECT :'lost'::jsonb->>'adoption_id' AS detaching \gset
SELECT pg_temp.assert_true(api.adoption_preview(:'cat',:'detaching')#>>'{cases,0,kind}'='missing',
    'review of last applied input only');
SELECT api.adoption_resolve(:'cat',:'detaching',(:'lost'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'ai',:'bi']::uuid[],NULL,'{}','Keep R with B',:'r') AS kept \gset
SELECT api.adoption_apply(:'cat',:'detaching',(:'kept'::jsonb->>'token')::uuid,'Detached A');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=1 AND bool_and(item_id=:'bi' AND listing_id=:'r')
    FROM catalogue.offer_assignments WHERE catalogue_id=:'cat'),'only B still supports R');
UPDATE preparation.preparations SET expires_at=now()-interval '1 second' WHERE preparation_id=:'pb';
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error(format('SELECT api.preparation_read(%L)',:'pb'),'42501');
SELECT api.adoption_stage(:'cat',:'pb',:'vb',gen_random_uuid(),3,NULL,true) AS lost \gset
SELECT :'lost'::jsonb->>'adoption_id' AS detaching \gset
SELECT api.adoption_resolve(:'cat',:'detaching',(:'lost'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'bi']::uuid[],NULL,'{}','Independent desk',:'r') AS kept \gset
SELECT api.adoption_apply(:'cat',:'detaching',(:'kept'::jsonb->>'token')::uuid,'Detached B');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(EXISTS(SELECT FROM catalogue.listings WHERE listing_id=:'r' AND state='current')
    AND NOT EXISTS(SELECT FROM catalogue.offer_assignments WHERE listing_id=:'r'),'R survives without source');
ROLLBACK;
