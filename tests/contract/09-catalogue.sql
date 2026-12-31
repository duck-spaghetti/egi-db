\ir offer-fixture.sql
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.territory_save('catalogue-n',NULL,'Nord') AS area \gset
SELECT gen_random_uuid() AS key \gset
SELECT api.catalogue_create(:'key','north-09','Nord',ARRAY[(:'area'::jsonb->>'territory_id')::uuid]) AS cat \gset
SELECT pg_temp.assert_true(api.catalogue_create(:'key','north-09','Nord',
    ARRAY[(:'area'::jsonb->>'territory_id')::uuid])=:'cat','idempotent catalogue');
SELECT api.catalogue_settings(:'cat',0,'{it}','[]','{}','independent empty catalogue');
SELECT api.catalogue_overview(:'cat') AS info \gset
SELECT pg_temp.assert_true(:'info'::jsonb->>'revision'='1' AND :'info'::jsonb->>'active_release' IS NULL
    AND jsonb_array_length(:'info'::jsonb->'adoptions')=1,'intake with no public version');
SELECT api.preparation_create(gen_random_uuid(),'A') AS pa,api.preparation_create(gen_random_uuid(),'B') AS pb \gset
SELECT api.catalogue_create(gen_random_uuid(),'south-09','Sud') AS south \gset
RESET SESSION AUTHORIZATION;
SELECT intake_id AS intake FROM catalogue.catalogues WHERE catalogue_id=:'cat' \gset
SELECT latest_version AS init FROM preparation.preparations WHERE preparation_id=:'intake' \gset
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SELECT pg_temp.offer(:'pa',:'importer','1','{"name":"Help Desk","original_language":"it"}','ready','sync') AS f1,
    pg_temp.offer(:'pa',:'admin','2','{"name":"Help Desk","original_language":"it"}','ready','sync') AS f2,
    pg_temp.offer(:'pa',:'admin','3','{"name":"Partial"}','partial') AS f3,
    pg_temp.offer(:'pb',:'admin','B','{"name":"Help desk","original_language":"it","description":"First floor"}') AS g1 \gset
SELECT preparation.freeze(:'pa',:'admin','Test') AS va,preparation.freeze(:'pb',:'admin','Test') AS vb \gset
SELECT item_id AS a,item_version AS av FROM preparation.item_versions WHERE item_version=(:'f1'::jsonb->>'item_version')::uuid \gset
SELECT item_id AS b,item_version AS bv FROM preparation.item_versions WHERE item_version=(:'g1'::jsonb->>'item_version')::uuid \gset
SELECT item_id AS d,item_version AS dv FROM preparation.item_versions WHERE item_version=(:'f2'::jsonb->>'item_version')::uuid \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),0)',:'south',:'intake',:'init'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),1,NULL,true)',:'cat',:'intake',:'init'),'42501');
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),1) AS staged \gset
SELECT (:'staged'::jsonb->>'adoption_id') AS x,(:'staged'::jsonb->>'token') AS t \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='1' AND :'staged'::jsonb->>'selected'='2','within-batch');
SELECT pg_temp.expect_error(format('SELECT api.adoption_apply(%L,%L,%L,''premature'')',:'cat',:'x',:'t'),'40001');
SELECT api.adoption_resolve(:'cat',:'x',:'t','distinct',ARRAY[:'a',:'d']::uuid[],NULL,'{}','Distinct offices') AS result \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_apply(%L,%L,%L,''stale'')',:'cat',:'x',:'t'),'40001');
SELECT api.adoption_apply(:'cat',:'x',(:'result'::jsonb->>'token')::uuid,'First selection');
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),2,NULL,false,
    jsonb_build_array(jsonb_build_array(:'a',:'d'))) AS again \gset
SELECT pg_temp.assert_true(:'again'::jsonb->>'pending'='0','negative decision');
SELECT api.adoption_cancel(:'cat',(:'again'::jsonb->>'adoption_id')::uuid,(:'again'::jsonb->>'token')::uuid,'test');
SELECT api.adoption_stage(:'cat',:'pb',:'vb',gen_random_uuid(),2) AS staged \gset
SELECT (:'staged'::jsonb->>'adoption_id') AS x,(:'staged'::jsonb->>'token') AS t \gset
SELECT pg_temp.assert_true(jsonb_array_length(api.adoption_preview(:'cat',:'x')->'cases')=2,'cross matches');
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',
    ARRAY[%L,%L,%L]::uuid[],%L,''{}'',''Bridge via B'')',:'cat',:'x',:'t',:'a',:'b',:'d',
    '{"name":"Help Desk","original_language":"it"}'),'22023','duplicate_group_required');
SELECT api.adoption_resolve(:'cat',:'x',:'t','distinct',ARRAY[:'b',:'d']::uuid[],NULL,'{}','Other office') AS result \gset
SELECT api.adoption_resolve(:'cat',:'x',(:'result'::jsonb->>'token')::uuid,'same',ARRAY[:'b',:'a']::uuid[],
    '{"name":"Help Desk","original_language":"it","description":"First floor"}',
    jsonb_build_object('name',jsonb_build_object('mode','source','from',:'av'),
        'description',jsonb_build_object('mode','source','from',:'bv')),'Confirmed two sources') AS result \gset
SELECT api.adoption_apply(:'cat',:'x',(:'result'::jsonb->>'token')::uuid,'Apply selection');
SELECT (:'result'::jsonb->>'listing_id') AS r \gset
SELECT pg_temp.assert_true((SELECT count(*) FROM api.catalogue_history(:'cat'))>=7,'attributed events');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.offer_assignments WHERE listing_id=:'r')=2,
    'one assignment per offer');
SELECT head AS old FROM catalogue.listings WHERE listing_id=:'r' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.revise_listing(:'cat',:'r',:'old','{"name":"Help Desk","original_language":"it",
    "description":"First floor","fees":"None"}','{}','Correction') AS revised \gset
SELECT pg_temp.assert_true(:'revised'::jsonb->>'listing_id'=:'r','preserved R');
SELECT api.adoption_stage(:'cat',:'pb',:'vb',gen_random_uuid(),4,NULL,true) AS staged \gset
SELECT (:'staged'::jsonb->>'adoption_id') AS x,(:'staged'::jsonb->>'token') AS t \gset
SELECT api.adoption_resolve(:'cat',:'x',:'t','retain',ARRAY[:'a',:'b']::uuid[],NULL,'{}','Reviewed loss') AS result \gset
SELECT api.adoption_apply(:'cat',:'x',(:'result'::jsonb->>'token')::uuid,'Detach B');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT mode FROM cards.value_decisions
    WHERE revision_id=(:'result'::jsonb->>'revision_id')::uuid AND field='description')='authored',
    'kept former B description under own responsibility');
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.offer_assignments WHERE listing_id=:'r')=1,'loss of support');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT pg_temp.expect_error(format('SELECT api.catalogue_overview(%L)',gen_random_uuid()),'42501');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.preparation_create(gen_random_uuid(),'Just a provider') AS pc \gset
SELECT api.preparation_save(:'pc',gen_random_uuid(),'[{"key":"org","expected":null,"kind":"organization",
    "state":"ready","body":{"name":"Provider","original_language":"it"}}]','standalone') AS org \gset
SELECT api.preparation_freeze(:'pc',gen_random_uuid(),1,'org only') AS vc \gset
SELECT api.adoption_stage(:'south',:'pc',:'vc',gen_random_uuid(),0) AS staged \gset
SELECT api.adoption_apply(:'south',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Independent organization');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*) FROM catalogue.shared_entities WHERE catalogue_id=:'south'
    AND listing_id IS NULL)=1,'standalone organization selected');
SET LOCAL SESSION AUTHORIZATION fixture_evidence;
SELECT api.source_register(gen_random_uuid(),'{"name":"External","source_kind":"text"}') AS origin \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.source_admit(:'origin','document reviewed');
SELECT api.set_grants('catalogue',:'south',:'importer','{read,adopt}');
SELECT api.set_grants('preparation',:'pa',:'importer','{read,adopt}');
SELECT api.set_grants('source',:'origin',:'importer','{read}');
RESET SESSION AUTHORIZATION;
UPDATE preparation.items SET source_id=:'origin' WHERE item_id IN (:'a',:'d');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),1,ARRAY[%L]::uuid[],false,''[]'',%L)',
    :'south',:'pa',:'va',:'av',:'origin'),'42501');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.automation_grant(:'south',:'origin',:'importer',NULL,'adopt',true,'Approved direct feed');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,NULL,false,''[]'',%L)',
    :'south',:'pa',:'va',:'origin'),'42501');
-- D has the same source, ready state and sync origin, but was imported
-- by a different actor. An automation grant does not transfer authorship.
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,ARRAY[%L]::uuid[],false,''[]'',%L)',
    :'south',:'pa',:'va',:'dv',:'origin'),'42501');
SELECT api.adoption_stage(:'south',:'pa',:'va',gen_random_uuid(),2,ARRAY[:'av']::uuid[],false,'[]',:'origin') AS staged \gset
SELECT api.adoption_apply(:'south',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Clean import');
RESET SESSION AUTHORIZATION;
SELECT listing_id AS simple,head AS before FROM catalogue.listings WHERE catalogue_id=:'south' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.revise_listing(:'south',:'simple',:'before','{"name":"Other office","original_language":"it"}',
    '{}','First independent correction') AS fresh \gset
SELECT pg_temp.assert_true(:'fresh'::jsonb->>'listing_id'<>:'simple','first correction creates an identity');
SELECT pg_temp.expect_error(format('SELECT api.revise_listing(%L,%L,%L,''{}'',''{}'',''bad'')',
    :'south',:'simple',:'before'),'40001');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
