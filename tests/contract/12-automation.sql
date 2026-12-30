-- An approved publisher of A cannot silently include another input B,
-- even when B is readable and the source has general admission.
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
SELECT api.preparation_freeze(:'prep_a',gen_random_uuid(),(:'entries'::jsonb->>'revision')::int,
    'Two services',ARRAY[:'provider_service',:'quoted_service']::uuid[]) AS v_a \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sa',:'importer',NULL,'adopt',true,'Authorized A');
SELECT api.automation_grant(:'cat',:'sa',:'importer',NULL,'activate',true,'Authorized A');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,
    ARRAY[%L]::uuid[],false,''[]'',%L)',:'cat',:'prep_a',:'v_a',:'provider_service',:'sa'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,
    ARRAY[%L]::uuid[],false,''[]'',%L)',:'cat',:'prep_a',:'v_a',:'quoted_service',:'sa'),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sb',:'importer',NULL,'adopt',true,'Allow provider adoption');
COMMIT;

SET SESSION AUTHORIZATION fixture_importer;
-- A linked revision must also be selected. A general policy is insufficient.
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),3,
    ARRAY[%L]::uuid[],false,''[]'',%L)',:'cat',:'prep_a',:'v_a',:'provider_service',:'sa'),'42501');
SELECT api.adoption_stage(:'cat',:'prep_b',:'v_b',gen_random_uuid(),3,NULL,false,'[]',:'sb') AS provider \gset
SELECT api.adoption_apply(:'cat',(:'provider'::jsonb->>'adoption_id')::uuid,
    (:'provider'::jsonb->>'token')::uuid,'Select provider B');
SELECT api.adoption_stage(:'cat',:'prep_a',:'v_a',gen_random_uuid(),4,NULL,false,'[]',:'sa') AS both \gset
SELECT api.adoption_apply(:'cat',(:'both'::jsonb->>'adoption_id')::uuid,
    (:'both'::jsonb->>'token')::uuid,'Authorized references to B');
SELECT pg_temp.expect_error(format('SELECT api.release_freeze(%L,gen_random_uuid(),5,NULL,''No B policy'')',:'cat'),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sb',:'importer',NULL,'activate',true,'Allow publication too');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,NULL,'Authorized A and B') AS published \gset
SELECT api.release_review(:'cat',:'published',true,'Approved') AS approval \gset
RESET SESSION AUTHORIZATION;
-- The service references remain pinned, but losing B's evidence grant
-- between review and activation makes the attempted release unsafe.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.registry_begin(gen_random_uuid());
SELECT api.set_grants('source',:'sb',:'importer','{read}');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,NULL,''Stale authority'')',
    :'cat',:'published',:'approval'),'42501');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT active_release IS NULL FROM catalogue.catalogues WHERE catalogue_id=:'cat'),
    'dependency denial does not publish');
ROLLBACK;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.release_activate(:'cat',:'published',:'approval',NULL,'Both authorized');
RESET SESSION AUTHORIZATION;
BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY;
SET LOCAL SESSION AUTHORIZATION fixture_map;
SELECT pg_temp.assert_true(api.catalogue_header(api.catalogue_snapshot(:'cat'))->>'count'='2',
    'two services published with every permission');
COMMIT;
