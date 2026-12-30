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
-- An explicit relabel on the first independent revision cannot break
-- the path back to a synchronized observation. No assertion was supplied.
SAVEPOINT independent_listing;
RESET SESSION AUTHORIZATION;
SELECT l.listing_id AS simple,l.head AS simple_head FROM catalogue.listings l
    JOIN catalogue.support s ON s.listing_version=l.head
    WHERE l.catalogue_id=:'cat' AND s.item_version=(:'receipt'::jsonb#>>'{entries,0,item_version}')::uuid \gset
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SAVEPOINT replaced;
-- Neither field is retained. The item is still a member but its private
-- observation is not the origin of any value in this new service.
SELECT api.revise_listing(:'cat',:'simple',:'simple_head',
    '{"name":"Independent wording","original_language":"en"}',
    '{"name":{"mode":"authored"},"original_language":{"mode":"observed"}}',
    'Both values replaced')->>'revision' AS revised \gset
SELECT api.release_freeze(:'cat',gen_random_uuid(),:revised,:'r1','Replacement') AS alternate \gset
SELECT api.release_review(:'cat',:'alternate',true,'Review') AS alt_review \gset
SELECT api.release_activate(:'cat',:'alternate',:'alt_review',:'r1','Independent values');
ROLLBACK TO replaced;
SELECT api.revise_listing(:'cat',:'simple',:'simple_head',
    '{"name":"Sync-only contribution","original_language":"it"}',
    '{"name":{"mode":"authored"},"original_language":{"mode":"observed"}}',
    'Recheck the same values') AS corrected \gset
SELECT :'corrected'::jsonb->>'revision' AS revision \gset
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=2 AND bool_and(d.field=b.field AND d.value=b.value)
    FROM cards.value_decisions d JOIN cards.value_decisions b ON b.decision_id=d.basis
    JOIN preparation.item_versions v ON v.revision_id=b.revision_id
    WHERE d.revision_id=(:'corrected'::jsonb->>'revision_id')::uuid
        AND d.mode IN ('authored','observed') AND v.item_version=(:'receipt'::jsonb#>>'{entries,0,item_version}')::uuid),
    'explicit decisions preserve the two original bases');
SET LOCAL SESSION AUTHORIZATION fixture_editor;
\ir visitor-activation.sql
ROLLBACK TO independent_listing;
\set revision :selected
\ir visitor-activation.sql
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
