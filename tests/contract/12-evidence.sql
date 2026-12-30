\set defer_ai_admission true
\ir ai-fixture.sql
\unset defer_ai_admission
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.catalogue_create(gen_random_uuid(),'evidence-12','Field evidence') AS cat \gset
SELECT api.preparation_save(:'prep',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key','desk',
    'expected',NULL,'kind','service','state','ready','body','{"name":"Pasti","original_language":"it"}'::jsonb,
    'decisions',jsonb_build_object('name',jsonb_build_object('mode','observed','assertions',jsonb_build_array(:'fact'))))),
    'Interpretation') AS saved \gset
SELECT :'saved'::jsonb#>>'{items,0,item_id}' AS item,:'saved'::jsonb#>>'{items,0,item_version}' AS pin \gset
SELECT api.preparation_freeze(:'prep',gen_random_uuid(),(:'saved'::jsonb->>'revision')::int,'Prepared') AS frozen \gset
SELECT api.adoption_stage(:'cat',:'prep',:'frozen',gen_random_uuid(),0) AS staged \gset
SELECT api.adoption_apply(:'cat',(:'staged'::jsonb->>'adoption_id')::uuid,(:'staged'::jsonb->>'token')::uuid,'Install');
-- This is an editor-authored item with no producer ID. Its field
-- decision still points to an observation of an unadmitted source.
SELECT pg_temp.expect_error(format('SELECT api.release_freeze(%L,gen_random_uuid(),1,NULL,''forbidden source'')',
    :'cat'),'42501');
SELECT api.source_admit(:'source','Reviewed observation rights');
SELECT api.release_freeze(:'cat',gen_random_uuid(),1,NULL,'Authorized observation');
COMMIT;
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'read') AS verified \gset
SELECT api.catalogue_snapshot(:'cat','trial',NULL,:'prep') AS trial \gset
SELECT api.catalogue_field_evidence(:'trial',:'item',:'pin') AS links \gset
SELECT pg_temp.assert_true(jsonb_array_length(:'links')=1 AND :'links'::jsonb#>>'{0,field}'='name'
    AND :'links' NOT LIKE '%@example.invalid%' AND :'links' NOT LIKE '%quote%','no raw assertion');
SELECT pg_temp.assert_true(api.catalogue_field_evidence(:'trial',:'item',:'pin',NULL,
    :'links'::jsonb#>>'{0,ref}')->>'quote'=:'text_input','authorized quotation');
SELECT pg_temp.expect_error(format('SELECT api.catalogue_field_evidence(%L,%L,%L,NULL,''forged'')',
    :'trial',:'item',:'pin'),'42501');
SELECT api.catalogue_snapshot(:'cat','working') AS working \gset
SELECT api.catalogue_rows(:'working') AS row \gset
SELECT pg_temp.assert_true(api.catalogue_field_evidence(:'working',(:'row'::jsonb->>'id')::uuid,
    (:'row'::jsonb->>'version')::uuid)#>>'{0,available}'='false','no raw quotations outside private trial');
COMMIT;
