BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sa',:'importer',NULL,'adopt',true,'Authorized A');
SELECT api.automation_grant(:'cat',:'sa',:'importer',NULL,'activate',true,'Authorized A');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.adoption_stage(%L,%L,%L,gen_random_uuid(),2,
    NULL,false,''[]'',%L)',:'cat',:'prep_a',:'v_a',:'sa'),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sb',:'importer',NULL,'adopt',true,'Include the cited source');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.adoption_stage(:'cat',:'prep_a',:'v_a',gen_random_uuid(),3,NULL,false,'[]',:'sa') AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,
    (:'staged'::jsonb->>'token')::uuid,'Select') AS rev \gset
SELECT pg_temp.expect_error(format('SELECT api.release_freeze(%L,gen_random_uuid(),%s,NULL,''Check B'')',
    :'cat',:rev),'42501');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.automation_grant(:'cat',:'sb',:'importer',NULL,'activate',true,'Include B in publication');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.release_freeze(:'cat',gen_random_uuid(),5,NULL,'Authorized A and B') AS published \gset
SELECT api.release_review(:'cat',:'published',true,'Approved') AS approval \gset
SELECT api.release_activate(:'cat',:'published',:'approval',NULL,'Authorized A and B');
RESET SESSION AUTHORIZATION;
