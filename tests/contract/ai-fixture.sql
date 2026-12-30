-- Construct a new workspace for each caller. Never contact an AI provider.
\ir helpers.sql
SELECT 'Pasti Test Altro Penne +39 06 1234 5678 test@example.invalid' AS text_input,
    actor_id AS admin FROM access.accounts WHERE login_name='testadmin' \gset
SELECT encode(sha256(convert_to(:'text_input','UTF8')),'hex') AS digest,
    octet_length(:'text_input') AS size \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.source_register(gen_random_uuid(),'{"name":"AI fixture","source_kind":"text"}') AS source \gset
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','guide',
    'sha256',:'digest','byte_length',:size,'media_type','text/plain','acquired_at',NULL,
    'provenance','{"public":true,"ai_allowed":true}'::jsonb)) AS op \gset
SELECT api.evidence_finish(:'op',jsonb_build_object('sha256',:'digest','size',:size,'media_type','text/plain',
    'region','local','bucket','ai','key',:'source'))->>'acquisition_id' AS acq \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write') AS verified \gset
SELECT api.register_language('it','Italiano','Italian','ltr');
\if :{?defer_ai_admission}
\else
SELECT api.source_admit(:'source','reviewed') AS approval \gset
\endif
SELECT api.set_grants('source',:'source',:'admin','{read,evidence}');
SELECT api.preparation_create(gen_random_uuid(),'AI') AS prep \gset
SELECT api.preparation_link(:'prep',:'acq',0,gen_random_uuid());
SELECT api.preparation_run(:'prep',gen_random_uuid(),'extract','1','{}','{}')->>'run_id' AS run \gset
SELECT api.preparation_ingest(:'prep',gen_random_uuid(),:'run',:'acq',NULL,convert_to(:'text_input','UTF8'),
    jsonb_build_array(jsonb_build_object('key','001','start',0,'end',:size,'quote',:'text_input',
    'facts','{"name":"Pasti","alt":"Test","other":"Altro","food":"Penne"}'::jsonb)))
    #>'{records,0,assertions}' AS claims \gset
SELECT :'claims'::jsonb->>'name' AS fact,:'claims'::jsonb->>'alt' AS alt,:'claims'::jsonb->>'other' AS third,
    :'claims'::jsonb->>'food' AS food \gset
COMMIT;
