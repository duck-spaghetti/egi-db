-- Link an assertion after review to exercise activation against the
-- same bytes in local private, foreign public, suppressed and public cases.
SELECT gen_random_uuid() AS question \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.visitor_upload_begin(:'at_catalogue',:'question',1,:'file') AS att \gset
SELECT api.visitor_upload_finish(:'att',:'d1'::jsonb||jsonb_build_object('key','visitor/'||:'att'),'clean');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_submitter;
SELECT api.visitor_submit(:'at_catalogue',:'question',encode(sha256(convert_to(:'question','UTF8')),'hex'),
    '{"kind":"general"}',ARRAY[:'att']::uuid[]) AS msgid \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.visitor_admit(:'at_catalogue',:'msgid',:'att',0,
    jsonb_build_object('public',:is_public,'ai_allowed',false),'Individual decision') AS capture \gset
SELECT api.preparation_create(gen_random_uuid(),'Test assertion') AS work \gset
SELECT api.preparation_link(:'work',:'capture',0,gen_random_uuid());
SELECT api.preparation_run(:'work',gen_random_uuid(),'file','1','{}','{}')->>'run_id' AS ingest \gset
SELECT api.preparation_ingest(:'work',gen_random_uuid(),:'ingest',:'capture',NULL,convert_to('ok','UTF8'),
    '[{"key":"1","start":0,"end":2,"quote":"ok","facts":{"name":"ok"}}]')
        #>>'{records,0,assertions,name}' AS fact \gset
RESET SESSION AUTHORIZATION;
-- Repeat each policy case through real synchronization without assertions.
-- A confirmation creates evidence even when the importer supplies no
-- per-field decisions. Keep the existing direct assertion case independent.
SAVEPOINT applied_version;
SELECT actor_id AS producer FROM access.actors WHERE database_role='fixture_importer' \gset
SELECT source_id AS captured_source FROM sources.acquisitions WHERE acquisition_id=:'capture' \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.set_grants('preparation',:'work',:'producer','{read,edit,evidence,run}');
SELECT api.set_grants('source',:'captured_source',:'producer','{read,evidence}');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT api.sync_stage(:'work',gen_random_uuid(),jsonb_build_object(
    'acquisition_id',:'capture','run_id',:'ingest','complete',true,
    'items','[{"key":"visitor","kind":"service","state":"ready",
      "body":{"name":"Sync-only contribution","original_language":"it"}}]'::jsonb))->>'token' AS imported \gset
SELECT api.sync_confirm(:'work',:'imported') AS receipt \gset
SELECT pg_temp.assert_true(:'receipt'::jsonb#>>'{entries,0,status}'='applied','applied without field choices');
SELECT api.preparation_freeze(:'work',gen_random_uuid(),(:'receipt'::jsonb->>'revision')::bigint,'Exact') AS pin \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.adoption_stage(:'cat',:'work',:'pin',gen_random_uuid(),6) AS adoption \gset
SELECT api.adoption_apply(:'cat',(:'adoption'::jsonb->>'adoption_id')::uuid,
    (:'adoption'::jsonb->>'token')::uuid,'Select') AS selected \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),:selected,:'r1','Sync') AS candidate \gset
SELECT api.release_review(:'cat',:'candidate',true,'Review') AS review \gset
\if :suppress
SELECT api.registry_begin(gen_random_uuid());
SELECT api.evidence_suppress(:'own_source',:'capture','Suppress');
\endif
\if :publish
SELECT api.release_activate(:'cat',:'candidate',:'review',:'r1','Select');
\else
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Select'')',
    :'cat',:'candidate',:'review',:'r1'),'42501');
SELECT pg_temp.assert_true(api.public_sequence(:'cat')->>'release_id'=:'r1','old active release');
\endif
ROLLBACK TO applied_version;
SELECT EXISTS(SELECT FROM ai.settings WHERE enabled) AS configured \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
\if :configured
SELECT pg_temp.expect_error(format('SELECT api.ai_request(%L,%L,gen_random_uuid())',:'work',:'fact'),'42501');
\endif
SELECT api.release_freeze(:'cat',gen_random_uuid(),6,:'r1','Recheck visitor evidence') AS r2 \gset
SELECT api.release_review(:'cat',:'r2',true,'Review') AS approval \gset
RESET SESSION AUTHORIZATION;
SELECT decision_id AS decision FROM cards.value_decisions WHERE revision_id=:'org' AND present LIMIT 1 \gset
INSERT INTO cards.value_evidence(decision_id,assertion_id,relationship) VALUES(:'decision',:'fact','supports');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
\if :suppress
SELECT api.registry_begin(gen_random_uuid());
SELECT api.evidence_suppress(:'own_source',:'capture','Suppress');
\endif
\if :publish
SELECT api.release_activate(:'cat',:'r2',:'approval',:'r1','Publish');
\else
SELECT pg_temp.expect_error(format('SELECT api.release_activate(%L,%L,%L,%L,''Publish'')',
    :'cat',:'r2',:'approval',:'r1'),'42501');
\endif
ROLLBACK;
