-- A reviewer can keep the service after the last input is detached.
-- The two-session test reopens this report during the next activation.
\ir helpers.sql
\set historical false
\set direct false
\set editor fixture_editor
\set reader fixture_map
\set submitter fixture_submitter
\set slug detached-report
\ir retained-report.sql
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(d.mode='authored' AND d.basis IS NOT NULL)
    FROM catalogue.release_entries e JOIN cards.value_decisions d USING(revision_id)
    WHERE e.release_id=:'active' AND d.present),'reasoned retention keeps both decision bases');

-- A later independent edit carries the retained fields. Only editors
-- who can still read the preparation may see their exact input version.
SELECT actor_id AS other FROM access.accounts WHERE login_name='testeditor' \gset
SELECT listing_id AS listing,listing_version AS version FROM catalogue.release_entries WHERE release_id=:'active' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.set_grants('catalogue',:'cid',:'other','{read,moderate}');
SELECT api.revise_listing(:'cid',:'listing',:'version',:'doc'::jsonb||'{"description":"Open for everyone"}'::jsonb,
    '{}','Add description') AS revised \gset
SELECT api.release_freeze(:'cid',gen_random_uuid(),(:'revised'::jsonb->>'revision')::bigint,:'active','Update') AS newer \gset
SELECT api.release_review(:'cid',:'newer',true,'Review') AS approval \gset
SELECT api.release_activate(:'cid',:'newer',:'approval',:'active','Checked');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read');
SELECT api.catalogue_lineage(api.catalogue_snapshot(:'cid'),:'listing',
    (:'revised'::jsonb->>'listing_version')::uuid) AS trail \gset
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(choice->'inputs'=jsonb_build_array(
    jsonb_build_object('relationship','supports','item_version',:'ready','item_id',:'item','preparation_id',:'sheet')))
    FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice WHERE choice->>'mode'='carried')
    AND :'trail'::jsonb->'support'='[]' AND :'trail' NOT LIKE '%Girasole%','retained fields keep exactly one input');
SELECT pg_temp.assert_true((SELECT choice->'inputs'='[]' FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice
    WHERE choice->>'field'='description'),'new values have no inferred source');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read',:'cid');
SELECT api.catalogue_lineage(api.catalogue_snapshot(:'cid'),:'listing',
    (:'revised'::jsonb->>'listing_version')::uuid) AS limited \gset
SELECT pg_temp.assert_true((SELECT bool_and(choice->'inputs'='[]')
    FROM jsonb_array_elements(:'limited'::jsonb->'choices') choice),'no inferred references without access');
COMMIT;
