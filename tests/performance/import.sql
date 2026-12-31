-- Reuse the same service population to time import, replays and catalogue
-- publication. All temporary helper calls still use the real login.
\ir ../contract/helpers.sql
\ir measure.sql
\if :{?size}
\else
\set size 10000
\endif
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.source_register(gen_random_uuid(),'{"name":"Sample guides","source_kind":"bulk"}') AS source \gset
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','bulk',
    'sha256',repeat('c',64),'byte_length',40,'media_type','text/plain','acquired_at',NULL,'provenance','{}'::jsonb)) AS op \gset
SELECT api.evidence_finish(:'op',jsonb_build_object('sha256',repeat('c',64),'size',40,'media_type','text/plain',
    'region','local','bucket','test','key','bulk'))->>'acquisition_id' AS acq \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT api.source_admit(:'source','approved synthetic reference') AS admitted \gset
SELECT api.preparation_create(gen_random_uuid(),'Bulk') AS prep \gset
SELECT api.set_grants('preparation',:'prep',:'importer','{read,edit,run,evidence,adopt}');
SELECT api.set_grants('source',:'source',:'importer','{read,evidence}');
SELECT api.preparation_save(:'prep',gen_random_uuid(),'[
    {"key":"A","kind":"organization","state":"ready","expected":null,"body":{"name":"Office","original_language":"it"}},
    {"key":"L1","kind":"location","state":"ready","expected":null,"body":{"name":"North","original_language":"it",
     "addresses":[{"address_id":"00000000-0000-0000-0000-000000000001","line1":"Via Roma 1","city":"Roma"}]}},
    {"key":"L2","kind":"location","state":"ready","expected":null,"body":{"name":"South","original_language":"it",
     "addresses":[{"address_id":"00000000-0000-0000-0000-000000000002","line1":"Via Roma 2","city":"Roma"}]}}
]','bulk references') AS refs \gset
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.preparation_link(:'prep',:'acq',1,gen_random_uuid()) AS link \gset
SELECT api.preparation_run(:'prep',gen_random_uuid(),'bulk','1','{}','{}')->>'run_id' AS run \gset
RESET SESSION AUTHORIZATION;

CREATE FUNCTION pg_temp.import_trial(pid uuid,acquisition uuid,run uuid,refs jsonb,n int)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE batch jsonb; preview jsonb; started timestamptz; applied jsonb; replay jsonb; request uuid:=gen_random_uuid();
    duration numeric; replay_ms numeric; version uuid; frozen_ms numeric; p uuid;
BEGIN
    SELECT jsonb_build_object('run_id',run,'acquisition_id',acquisition,'complete',true,'items',
        jsonb_agg(jsonb_build_object('kind','service','key',lpad(i::text,6,'0'),'state','ready','body',
        jsonb_build_object('name','Social assistance '||lpad(i::text,6,'0'),'original_language','it',
            'description','Free information and referrals '||i,'organizations',jsonb_build_array(
                jsonb_build_object('revision_id',refs#>>'{items,0,revision_id}','role','provider')),
            'prestations',jsonb_build_array(jsonb_build_object('code','offer-'||(i%20))),
            'delivery_mode',CASE WHEN i%5=0 THEN 'telephone' ELSE 'in_person' END,
            'contacts',jsonb_build_array(jsonb_build_object('channel','phone','value','06555'||lpad(i::text,6,'0'),
                'is_public',true)),
            'places',CASE WHEN i%5=0 THEN '[]'::jsonb ELSE jsonb_build_array(
                jsonb_build_object('location_revision',refs#>>'{items,1,revision_id}','binding_id',md5('n'||i)::uuid))
                || CASE WHEN i%5=1 THEN jsonb_build_array(
                  jsonb_build_object('location_revision',refs#>>'{items,2,revision_id}','binding_id',md5('s'||i)::uuid,
                    'specific','{"contacts":[],"conditions":[{"type":"local"}]}'::jsonb)) ELSE '[]'::jsonb END END))))
    INTO batch FROM generate_series(1,n) i;
    started:=clock_timestamp();
    preview:=api.sync_stage(pid,request,batch);
    p:=(preview->>'token')::uuid;
    applied:=api.sync_confirm(pid,p);
    duration:=1000*extract(epoch FROM clock_timestamp()-started);
    IF (SELECT count(*) FROM jsonb_array_elements(applied->'entries') x WHERE x->>'status'='applied')<>n THEN
        RAISE EXCEPTION 'Incomplete bulk import %',applied#>'{entries,0}';
    END IF;
    started:=clock_timestamp();
    preview:=api.sync_stage(pid,request,batch);
    replay:=api.sync_confirm(pid,(preview->>'token')::uuid);
    replay_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    IF replay<>applied THEN RAISE EXCEPTION 'Changed replay'; END IF;
    started:=clock_timestamp();
    version:=api.preparation_freeze(pid,gen_random_uuid(),(applied->>'revision')::bigint,'bulk sample');
    frozen_ms:=1000*extract(epoch FROM clock_timestamp()-started);
    RETURN jsonb_build_object('case','sync','n',n,'stage_confirm_ms',duration,'replay_ms',replay_ms,'freeze_ms',frozen_ms);
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.import_trial TO fixture_importer;
SET SESSION AUTHORIZATION fixture_importer;
BEGIN;
SELECT pg_temp.import_trial(:'prep',:'acq',:'run',:'refs',:size);
ROLLBACK;
BEGIN;
SELECT pg_temp.import_trial(:'prep',:'acq',:'run',:'refs',:size);
ROLLBACK;
BEGIN;
SELECT pg_temp.import_trial(:'prep',:'acq',:'run',:'refs',:size);
COMMIT;
RESET SESSION AUTHORIZATION;
ANALYZE;
SELECT latest_version AS frozen,revision AS work_revision FROM preparation.preparations WHERE preparation_id=:'prep' \gset
SELECT count(*),pg_total_relation_size('cards.entity_revisions') FROM cards.entity_revisions;
