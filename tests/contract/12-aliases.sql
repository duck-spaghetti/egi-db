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
