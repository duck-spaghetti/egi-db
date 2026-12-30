-- An approved publisher of A cannot silently include another input B,
-- even when B is readable and the source has general admission.
\ir automation-input.sql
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
