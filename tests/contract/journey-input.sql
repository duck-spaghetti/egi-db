-- One source document. The actual importer will do the I/O in between
-- the intent and completion transactions. This fixture uses UTF-8 bytes.
SELECT jsonb_build_object('name','Help Desk','original_language','it','description',:'edition',
    'contacts',jsonb_build_array(jsonb_build_object('channel','phone','value','06 5555 4321','is_public',true)),
    'schedules',jsonb_build_array(jsonb_build_object('timezone','Europe/Rome','scope','service',
        'days',jsonb_build_array(jsonb_build_object('weekday',:day,'state','intervals',
            'intervals','[{"opens":"09:00","closes":"12:00"}]'::jsonb))))) AS body \gset
SELECT convert_to(:'body','UTF8') AS bytes \gset
SELECT encode(sha256(:'bytes'::bytea),'hex') AS sha,length(:'bytes'::bytea) AS size \gset
SET SESSION AUTHORIZATION fixture_evidence;
\if :first
SELECT api.source_register(gen_random_uuid(),jsonb_build_object('name',:'edition','source_kind','guide')) AS source \gset
\endif
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','guide',
    'sha256',:'sha','byte_length',:size,'media_type','application/json','acquired_at',NULL,
    'provenance','{"public":true}'::jsonb,'edition',jsonb_build_object('delivery',gen_random_uuid(),
        'member','guide','format','json','encoding','UTF8'))) AS op \gset
SELECT api.evidence_finish(:'op',jsonb_build_object('sha256',:'sha','size',:size,'media_type','application/json',
    'region','local','bucket','journey','key',:'sha'))->>'acquisition_id' AS acq \gset
RESET SESSION AUTHORIZATION;
\if :first
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
\if :{?defer_guide_admission}
\else
SELECT api.source_admit(:'source','Authorized guide');
\endif
SELECT api.set_grants('source',:'source',:'importer','{read,evidence}');
SELECT api.set_grants('source',:'source',:'admin','{read,evidence}');
SELECT api.preparation_create(gen_random_uuid(),:'edition') AS pid \gset
SELECT api.set_grants('preparation',:'pid',:'importer','{read,edit,adopt,run,evidence}');
COMMIT;
\endif
SET SESSION AUTHORIZATION fixture_importer;
SELECT api.preparation_read(:'pid')->>'revision' AS prior \gset
SELECT api.preparation_link(:'pid',:'acq',:prior,gen_random_uuid());
SELECT api.preparation_run(:'pid',gen_random_uuid(),'fixture','1','{}','{}')->>'run_id' AS run \gset
SELECT api.preparation_ingest(:'pid',gen_random_uuid(),:'run',:'acq',NULL,:'bytes',
    jsonb_build_array(jsonb_build_object('key','desk','path','[]'::jsonb,'start',0,'end',:size,'quote',:'body',
        'facts',jsonb_build_object('name','Help Desk','schedules',:'body'::jsonb->'schedules'))))
    #>'{records,0,assertions}' AS claims \gset
SELECT api.sync_stage(:'pid',gen_random_uuid(),jsonb_build_object('run_id',:'run','acquisition_id',:'acq',
    'complete',true,'items',jsonb_build_array(jsonb_build_object('key','desk','kind','service','state','ready',
    'body',:'body'::jsonb,'decisions',jsonb_build_object(
        'name',jsonb_build_object('mode','observed','assertions',jsonb_build_array(:'claims'::jsonb->>'name')),
        'schedules',jsonb_build_object('mode','observed','assertions',jsonb_build_array(:'claims'::jsonb->>'schedules')))))))
    ->>'token' AS token \gset
SELECT api.sync_confirm(:'pid',:'token') AS applied \gset
SELECT pg_temp.assert_true(:'applied'::jsonb#>>'{entries,0,status}'='applied','imported input');
SELECT api.preparation_freeze(:'pid',gen_random_uuid(),(:'applied'::jsonb->>'revision')::int,:'edition') AS version \gset
SELECT api.preparation_read(:'pid',:'version')#>>'{items,0,item_id}' AS item,
    api.preparation_read(:'pid',:'version')#>>'{items,0,item_version}' AS pin \gset
RESET SESSION AUTHORIZATION;
