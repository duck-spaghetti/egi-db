-- A partial draft has no typed revision. Completing it must preserve the
-- first writer's identity and the independent acquisition behind it.
\ir helpers.sql
CREATE ROLE fixture_drafter LOGIN IN ROLE egi_importer;
SELECT access.register_machine('fixture_drafter','Earlier writer') AS drafter \gset
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SELECT actor_id AS admin FROM access.accounts WHERE login_name='testadmin' \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.catalogue_create(gen_random_uuid(),'draft-20','Draft policy') AS cat \gset
SELECT api.set_grants('catalogue',:'cat',:'importer','{read,adopt,approve,publish}');
COMMIT;
\set first true
\set day 1
\set edition draft-A
\ir journey-input.sql
SELECT :'acq' AS initial \gset
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.set_grants('source',:'source',:'drafter','{read,evidence}');
SELECT api.set_grants('preparation',:'pid',:'drafter','{read,edit,adopt,run,evidence}');
SELECT api.automation_grant(:'cat',:'source',:'importer',NULL,'adopt',true,'Authorized');
SELECT api.automation_grant(:'cat',:'source',:'importer',NULL,'activate',true,'Authorized');
COMMIT;
SET SESSION AUTHORIZATION fixture_drafter;
\set draft mixed
\ir partial-input.sql
SET SESSION AUTHORIZATION fixture_importer;
\set draft single
\ir partial-input.sql
\set first false
\set day 2
\set edition draft-B
\ir journey-input.sql
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.sync_stage(:'pid',gen_random_uuid(),jsonb_build_object('run_id',:'run','acquisition_id',:'acq',
    'complete',false,'items','[{"key":"mixed","kind":"service","state":"ready",
    "body":{"name":"Office","original_language":"it"}},{"key":"single","kind":"service","state":"ready",
    "body":{"name":"Office","original_language":"it"}}]'::jsonb))->>'token' AS token \gset
SELECT api.sync_confirm(:'pid',:'token') AS applied \gset
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(x->>'status'='applied')
    FROM jsonb_array_elements(:'applied'::jsonb->'entries') x),'both drafts completed');
SELECT :'applied'::jsonb#>>'{entries,0,item_version}' AS mixed,:'applied'::jsonb#>>'{entries,1,item_version}' AS single \gset
SELECT api.preparation_freeze(:'pid',gen_random_uuid(),(:'applied'::jsonb->>'revision')::int,
    'Complete') AS frozen \gset
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,
    ARRAY[%L]::uuid[],false,''[]'',%L)',:'cat',:'pid',:'frozen',:'mixed',:'source'),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.registry_begin(gen_random_uuid());
SELECT api.set_grants('source',:'source',:'admin','{read,evidence,manage}');
SELECT api.evidence_suppress(:'source',:'initial','Withdraw the draft');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,
    ARRAY[%L]::uuid[],false,''[]'',%L)',:'cat',:'pid',:'frozen',:'single',:'source'),'42501');
ROLLBACK;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.adoption_stage(:'cat',:'pid',:'frozen',gen_random_uuid(),2,ARRAY[:'single']::uuid[],
    false,'[]',:'source') AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'One writer') AS rev \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),:rev,NULL,'All evidence available');
RESET SESSION AUTHORIZATION;
