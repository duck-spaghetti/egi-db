\ir helpers.sql
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SELECT actor_id AS admin FROM access.accounts WHERE login_name='testadmin' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'autopolicy-12','Policy') AS cat \gset
SELECT api.set_grants('catalogue',:'cat',:'importer','{read,adopt,approve,publish}');
COMMIT;

\set first true
\set day 1
\set edition policy-A
\ir journey-input.sql
SELECT :'source' AS sa,:'pid' AS prep_a,:'run' AS run_a,:'acq' AS capture_a \gset
\set edition policy-B
\ir journey-input.sql
SELECT :'source' AS sb,:'pid' AS prep_b \gset

SET SESSION AUTHORIZATION fixture_importer;
SELECT api.sync_stage(:'prep_b',gen_random_uuid(),jsonb_build_object('run_id',:'run','acquisition_id',:'acq',
    'complete',false,'items','[{"key":"org","kind":"organization","state":"ready",
        "body":{"name":"Office","original_language":"it"}}]'::jsonb))->>'token' AS token \gset
SELECT api.sync_confirm(:'prep_b',:'token') AS offices \gset
SELECT :'offices'::jsonb#>>'{entries,0,item_version}' AS org_pin \gset
SELECT api.preparation_freeze(:'prep_b',gen_random_uuid(),(:'offices'::jsonb->>'revision')::int,
    'Provider only',ARRAY[:'org_pin']::uuid[]) AS v_b \gset
SELECT api.preparation_read(:'prep_b',:'v_b')#>>'{items,0,revision_id}' AS org_ref \gset

-- Add a second observation in A using B's acquisition and cite it from
-- a separate service. Its source requires an independent policy too.
SELECT api.preparation_read(:'prep_a')->>'revision' AS prior \gset
SELECT api.preparation_link(:'prep_a',:'acq',:prior,gen_random_uuid());
SELECT api.preparation_ingest(:'prep_a',gen_random_uuid(),:'run_a',:'acq',NULL,:'bytes',
    jsonb_build_array(jsonb_build_object('key','other','path','[]'::jsonb,'start',0,'end',:size,'quote',:'body',
        'facts',jsonb_build_object('name','Help Desk'))))#>>'{records,0,assertions,name}' AS from_b \gset
SELECT api.sync_stage(:'prep_a',gen_random_uuid(),jsonb_build_object('run_id',:'run_a','acquisition_id',:'capture_a',
    'complete',false,'items',jsonb_build_array(
    jsonb_build_object('key','dependent','kind','service','state','ready','body',
        jsonb_build_object('name','Provider desk','original_language','it','organizations',
            jsonb_build_array(jsonb_build_object('role','provider','revision_id',:'org_ref')))),
    jsonb_build_object('key','quote','kind','service','state','ready',
        'body','{"name":"Help Desk","original_language":"it"}'::jsonb,'decisions',
        jsonb_build_object('name',jsonb_build_object('mode','observed','assertions',jsonb_build_array(:'from_b'))))
    )))->>'token' AS token \gset
SELECT api.sync_confirm(:'prep_a',:'token') AS entries \gset
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(x->>'status'='applied')
    FROM jsonb_array_elements(:'entries'::jsonb->'entries') x),'both cross-source references are legal in private');
SELECT :'entries'::jsonb#>>'{entries,0,item_version}' AS provider_service,
    :'entries'::jsonb#>>'{entries,1,item_version}' AS quoted_service \gset
