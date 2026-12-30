-- A former service can lead to a corrected identity which is itself
-- superseded when two independent descriptions are reconciled.
BEGIN;
\set slug aliases-12
\ir release-fixture.sql
RESET SESSION AUTHORIZATION;
SELECT head AS web_pin FROM catalogue.listings WHERE listing_id=:'remote' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.revise_listing(:'cat',:'listing',:'version',:'doc','{}','Correct in town')->>'listing_id' AS town \gset
SELECT api.revise_listing(:'cat',:'remote',:'web_pin',
    '{"name":"Web","original_language":"it","delivery_mode":"online",
      "contacts":[{"channel":"web","value":"https://example.invalid","is_public":true}]}',
    '{}','Correct online')->>'listing_id' AS online \gset
SELECT :'a'::jsonb->>'item_id' AS item_a,:'web'::jsonb->>'item_id' AS item_b \gset
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),8,NULL,false,
    jsonb_build_array(jsonb_build_array(:'item_a',:'item_b'))) AS staged \gset
SELECT api.adoption_resolve(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,
    'same',ARRAY[:'item_a',:'item_b']::uuid[],:'doc','{}','One desk',:'town') AS decision \gset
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
