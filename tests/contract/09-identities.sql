\ir offer-fixture.sql
-- R has an editorial name not used on its source. Compare it before
-- and after the last source is detached. No retained data are involved.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'identity-09','Stable identity') AS cat,
    api.preparation_create(gen_random_uuid(),'A') AS pa,api.preparation_create(gen_random_uuid(),'C') AS pc \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.offer(:'pa',:'admin','A','{"name":"Source A","original_language":"it"}')->>'item_id' AS a,
    pg_temp.offer(:'pc',:'admin','C','{"name":"Local office","original_language":"it"}')->>'item_id' AS c \gset
SELECT preparation.freeze(:'pa',:'admin','A') AS va,preparation.freeze(:'pc',:'admin','C') AS vc \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),0) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Install A');
RESET SESSION AUTHORIZATION;
SELECT listing_id AS simple,head AS pin FROM catalogue.listings WHERE catalogue_id=:'cat' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT '{"name":"Local office","original_language":"it"}' AS doc \gset
SELECT api.revise_listing(:'cat',:'simple',:'pin',:'doc','{}','Use local name')->>'listing_id' AS r \gset
SELECT api.adoption_stage(:'cat',:'pc',:'vc',gen_random_uuid(),2) AS staged \gset
SELECT :'staged'::jsonb->>'adoption_id' AS aid,:'staged'::jsonb->>'token' AS token \gset
SELECT pg_temp.assert_true(api.adoption_preview(:'cat',:'aid')#>>'{cases,0,kind}'='identity'
    AND api.adoption_preview(:'cat',:'aid')#>>'{cases,0,listing_id}'=:'r','matches updated editorial name');
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',ARRAY[%L]::uuid[],%L,
    ''{}'',''Incomplete'',%L)',:'cat',:'aid',:'token',:'c',:'doc',:'r'),'22023','include_complete_group_once');
SELECT api.adoption_resolve(:'cat',:'aid',:'token','distinct',ARRAY[:'c']::uuid[],NULL,'{}','Different',:'r') AS no \gset
SELECT pg_temp.assert_true(:'no'::jsonb->>'pending'='0','editorial distinction');
SELECT api.adoption_cancel(:'cat',:'aid',(:'no'::jsonb->>'token')::uuid,'Cancel before installation');

SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),2,NULL,true) AS staged \gset
SELECT api.adoption_resolve(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'retain',ARRAY[:'a']::uuid[],NULL,'{}','Verified without input',:'r') AS kept \gset
SELECT api.adoption_apply(:'cat',(:'kept'::jsonb->>'adoption_id')::uuid,
    (:'kept'::jsonb->>'token')::uuid,'Remove last input');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM catalogue.offer_assignments WHERE listing_id=:'r'),
    'no support remains');
SELECT head AS before FROM catalogue.listings WHERE listing_id=:'r' AND state='current' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;

-- A caller can report a pair even without a shared name or phone.
SELECT api.adoption_stage(:'cat',:'pa',:'va',gen_random_uuid(),3,NULL,false,
    jsonb_build_array(jsonb_build_array(:'a',:'r'))) AS staged \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='1','reported pair with autonomous identity');
SELECT api.adoption_cancel(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,'Cancel');

SELECT api.adoption_stage(:'cat',:'pc',:'vc',gen_random_uuid(),3) AS staged \gset
SELECT :'staged'::jsonb->>'adoption_id' AS aid,:'staged'::jsonb->>'token' AS token \gset
SELECT pg_temp.assert_true(api.adoption_preview(:'cat',:'aid')#>>'{cases,0,target_version}'=:'before',
    'unsupported R still needs review');
SELECT pg_temp.expect_error(format('SELECT api.adoption_apply(%L,%L,%L,''Too early'')',:'cat',:'aid',:'token'),'40001');
SELECT api.adoption_resolve(:'cat',:'aid',:'token','same',ARRAY[:'c']::uuid[],:'doc','{}','C supports R',:'r') AS yes \gset
SELECT api.adoption_apply(:'cat',:'aid',(:'yes'::jsonb->>'token')::uuid,'Keep R');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=1 AND bool_and(listing_id=:'r' AND head<>:'before') FROM catalogue.listings
    WHERE catalogue_id=:'cat' AND state='current') AND EXISTS(SELECT FROM catalogue.offer_assignments
        WHERE listing_id=:'r' AND item_id=:'c'),'reattached without a second public identity');
-- An unresolved pair elsewhere in the batch cannot be used to merge
-- four otherwise disconnected inputs into one service.
SELECT pg_temp.offer(:'pa',:'admin','X1','{"name":"East","original_language":"it"}')->>'item_id' AS x1,
    pg_temp.offer(:'pa',:'admin','X2','{"name":"East","original_language":"it"}')->>'item_id' AS x2,
    pg_temp.offer(:'pa',:'admin','Y1','{"name":"West","original_language":"it"}')->>'item_id' AS y1,
    pg_temp.offer(:'pa',:'admin','Y2','{"name":"West","original_language":"it"}')->>'item_id' AS y2 \gset
SELECT preparation.freeze(:'pa',:'admin','Four offers') AS four \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'pa',:'four',gen_random_uuid(),4) AS staged \gset
SELECT :'staged'::jsonb->>'adoption_id' AS aid,:'staged'::jsonb->>'token' AS token \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='2','two disjoint duplicate pairs');
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',
    ARRAY[%L,%L,%L,%L]::uuid[],%L,''{}'',''Unrelated'')',:'cat',:'aid',:'token',
    :'x1',:'x2',:'y1',:'y2',:'doc'),'22023','unrelated_support');
SET CONSTRAINTS ALL IMMEDIATE;
ROLLBACK;
