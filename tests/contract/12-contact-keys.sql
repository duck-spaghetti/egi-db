-- A component is unique within one revision. A service and its provider
-- can legitimately have the same component key and different numbers.
BEGIN;
\set slug collision-12
\ir release-fixture.sql
SELECT jsonb_set(jsonb_set(:'doc'::jsonb #- '{places,0,specific,schedules}',
    '{contacts,0,component_id}',to_jsonb(:'linked'::text)),
    '{contacts,0,value}','"06 2222 3333"') AS shared_ids \gset
SELECT api.revise_listing(:'cat',:'listing',:'version',:'shared_ids','{}','Recheck contacts') AS revised \gset
SELECT :'revised'::jsonb->>'listing_id' AS current_id,:'revised'::jsonb->>'listing_version' AS current_pin \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),7,:'r1','New phone') AS updated \gset
SELECT api.release_review(:'cat',:'updated',true,'Verified') AS decision \gset
SELECT api.release_activate(:'cat',:'updated',:'decision',:'r1','Public phone');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_snapshot(:'cat') AS before \gset
SELECT api.catalogue_detail(:'before',:'current_id') AS visible \gset
SELECT pg_temp.assert_true(:'visible'::jsonb#>>'{contacts,0,value}'='06 2222 3333'
    AND :'visible'::jsonb#>>'{linked_contacts,0,value}'='06 12345678','both numbers initially public');
COMMIT;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.contact_protect(:'cat',:'current_id',:'current_pin',:'linked',0,'Restrict shared identifier') AS holds \gset
SELECT pg_temp.assert_true(cardinality(:'holds'::uuid[])=2
    AND (:'holds'::uuid[])[1]<>(:'holds'::uuid[])[2],'protect each matching revision');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.assert_true(NOT api.catalogue_check(:'before'),'policy invalidates cached data without a release');
SELECT api.catalogue_snapshot(:'cat') AS after \gset
SELECT api.catalogue_detail(:'after',:'listing') AS hidden \gset
SELECT pg_temp.assert_true(:'hidden'::jsonb->'contacts'='[]' AND :'hidden'::jsonb->'linked_contacts'='[]'
    AND (SELECT x->'linked_contacts'='[]' FROM api.catalogue_supplements(:'after',ARRAY[:'current_id']::uuid[]) x),
    'one successful command hides both values through the old URL and the new listing');
COMMIT;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.contact_resolve(:'cat',(:'holds'::uuid[])[1],1,'Only one number cleared');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT api.catalogue_detail(api.catalogue_snapshot(:'cat'),:'current_id') AS partial \gset
SELECT pg_temp.assert_true(jsonb_array_length(:'partial'::jsonb->'contacts')
    +jsonb_array_length(:'partial'::jsonb->'linked_contacts')=1,'the second protection remains');
COMMIT;
