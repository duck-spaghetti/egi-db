\set editor fixture_editor
\set submitter fixture_submitter
\ir retained-empty.sql
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read');
SELECT api.catalogue_lineage(api.catalogue_snapshot(:'cid'),(:'updated'::jsonb->>'listing_id')::uuid,
    (:'updated'::jsonb->>'listing_version')::uuid) AS trail \gset
SELECT pg_temp.assert_true((SELECT count(*)=3 AND bool_and((choice->>'basis' IS NOT NULL)=
    (choice->>'field' IN ('contacts','description'))) FROM jsonb_array_elements(:'trail'::jsonb->'choices') choice
    WHERE choice->>'mode'='cleared'),'only identical empty values retain a basis');
COMMIT;
\ir recheck-empty.sql
