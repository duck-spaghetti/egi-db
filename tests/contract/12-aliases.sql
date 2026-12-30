-- A former service can lead to a corrected identity which is itself
-- superseded when two independent descriptions are reconciled.
BEGIN;
\set slug aliases-12
\ir release-fixture.sql
RESET SESSION AUTHORIZATION;
SELECT head AS web_pin FROM catalogue.listings WHERE listing_id=:'remote' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT jsonb_set(:'doc','{name}','"Front desk"') AS corrected \gset
SELECT api.revise_listing(:'cat',:'listing',:'version',:'corrected','{}','Correct in town')->>'listing_id' AS town \gset
SELECT api.revise_listing(:'cat',:'remote',:'web_pin',
    '{"name":"Front desk","original_language":"it","delivery_mode":"online",
      "contacts":[{"channel":"web","value":"https://example.invalid","is_public":true}]}',
    '{}','Correct online')->>'listing_id' AS online \gset
SELECT :'a'::jsonb->>'item_id' AS item_a,:'web'::jsonb->>'item_id' AS item_b \gset
-- A third input matches both independent names, neither of the
-- original names. One complete decision must cover both cases.
SELECT api.preparation_create(gen_random_uuid(),'Third supplier') AS third \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.offer(:'third',:'admin','C','{"name":"Front desk","original_language":"it"}')->>'item_id' AS item_c \gset
SELECT preparation.freeze(:'third',:'admin','C') AS three \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
-- A comparison can involve several retained identities with no live
-- supporters. They may only be absorbed by explicit, exact choices.
SAVEPOINT detached;
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),8,NULL,true) AS lost \gset
SELECT :'lost'::jsonb->>'adoption_id' AS detach_id \gset
SELECT api.adoption_resolve(:'cat',:'detach_id',(:'lost'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'item_a']::uuid[],NULL,'{}','Keep the desk',:'town') AS keep_a \gset
SELECT api.adoption_resolve(:'cat',:'detach_id',(:'keep_a'::jsonb->>'token')::uuid,'retain',
    ARRAY[:'item_b']::uuid[],NULL,'{}','Keep the web offer',:'online') AS keep_b \gset
SELECT api.adoption_apply(:'cat',:'detach_id',(:'keep_b'::jsonb->>'token')::uuid,'Both retained') AS next_rev \gset
SELECT api.adoption_stage(:'cat',:'third',:'three',gen_random_uuid(),:next_rev) AS compared \gset
SELECT :'compared'::jsonb->>'adoption_id' AS aid,:'compared'::jsonb->>'token' AS token \gset
SELECT h->>'target_version' AS web_head FROM jsonb_array_elements(api.adoption_preview(:'cat',:'aid')->'cases') h
    WHERE h->>'listing_id'=:'online' \gset
SELECT pg_temp.assert_true(:'compared'::jsonb->>'pending'='2','both retained identities require decisions');
SAVEPOINT one;
SELECT api.adoption_resolve(:'cat',:'aid',:'token','same',ARRAY[:'item_c']::uuid[],:'corrected','{}',
    'Only the desk',:'town') AS partial \gset
SELECT pg_temp.assert_true(:'partial'::jsonb->>'pending'='1','no automatic absorption');
SELECT pg_temp.expect_error(format('SELECT api.adoption_apply(%L,%L,%L,''Incomplete'')',
    :'cat',:'aid',:'partial'::jsonb->>'token'),'40001');
ROLLBACK TO SAVEPOINT one;
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',
    ARRAY[%L]::uuid[],%L,''{}'',''Wrong version'',%L,ARRAY[%L]::uuid[])',
    :'cat',:'aid',:'token',:'item_c',:'corrected',:'town',:'web_pin'),'40001');
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',
    ARRAY[%L]::uuid[],%L,''{}'',''Repeated'',%L,ARRAY[%L,%L]::uuid[])',
    :'cat',:'aid',:'token',:'item_c',:'corrected',:'town',:'web_head',:'web_head'),'40001');
SELECT api.adoption_resolve(:'cat',:'aid',:'token','same',ARRAY[:'item_c']::uuid[],:'corrected','{}',
    'Both retained identities describe C',:'town',ARRAY[:'web_head']::uuid[]) AS reunited \gset
SELECT pg_temp.assert_true(:'reunited'::jsonb->>'pending'='0','both retained identities explicitly reconciled');
SELECT api.adoption_apply(:'cat',:'aid',(:'reunited'::jsonb->>'token')::uuid,'Only C supplies the desk');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM catalogue.listings WHERE catalogue_id=:'cat' AND state='current')
    AND EXISTS(SELECT FROM catalogue.identity_aliases WHERE old_id=:'online' AND listing_id=:'town')
    AND (SELECT count(*)=1 AND bool_and(item_id=:'item_c' AND listing_id=:'town')
        FROM catalogue.offer_assignments WHERE catalogue_id=:'cat'),'one survivor, one genuine input, both old links');
ROLLBACK TO SAVEPOINT detached;

SELECT api.adoption_stage(:'cat',:'third',:'three',gen_random_uuid(),8) AS staged \gset
SELECT pg_temp.assert_true(:'staged'::jsonb->>'pending'='2','two independent input comparisons');
SELECT :'staged'::jsonb->>'adoption_id' AS aid,:'staged'::jsonb->>'token' AS token \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_resolve(%L,%L,%L,''same'',
    ARRAY[%L,%L,%L]::uuid[],%L,''{}'',''No survivor'')',:'cat',:'aid',:'token',:'item_a',:'item_b',:'item_c',
    :'corrected'),'22023','select_surviving_identity');
SAVEPOINT alternative;
SELECT api.adoption_resolve(:'cat',:'aid',:'token','distinct',ARRAY[:'item_c']::uuid[],NULL,'{}',
    'Different from the web offer',:'online') AS separate \gset
SELECT pg_temp.assert_true(:'separate'::jsonb->>'pending'='1','only the chosen pair is distinct');
ROLLBACK TO SAVEPOINT alternative;
SELECT api.adoption_resolve(:'cat',:'aid',:'token','same',ARRAY[:'item_a',:'item_b',:'item_c']::uuid[],
    :'corrected','{}','One desk',:'town') AS decision \gset
SELECT pg_temp.assert_true(:'decision'::jsonb->>'pending'='0','one decision covers both independent matches');
SELECT api.adoption_apply(:'cat',(:'decision'::jsonb->>'adoption_id')::uuid,(:'decision'::jsonb->>'token')::uuid,
    'Use the town identity') AS work \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),:work,:'r1','One desk') AS merged \gset
SELECT api.release_review(:'cat',:'merged',true,'Complete') AS approval \gset
SELECT api.release_activate(:'cat',:'merged',:'approval',:'r1','Single public service');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'cat') AS snapshot \gset
SELECT pg_temp.assert_true(api.catalogue_detail(:'snapshot',:'listing')->>'id'=:'town'
    AND api.catalogue_detail(:'snapshot',:'online')->>'id'=:'town','direct aliases');
SELECT pg_temp.assert_true(api.catalogue_detail(:'snapshot',:'remote')->>'id'=:'town',
    'resolve both predecessor hops against this release');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM catalogue.release_aliases WHERE release_id=:'r1')
    AND (SELECT count(*)=3 FROM catalogue.release_aliases WHERE release_id=:'merged' AND listing_id=:'town'),
    'the earlier release keeps its two original identities');
COMMIT;
