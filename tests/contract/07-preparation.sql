\ir helpers.sql
-- An actual UTF-8 capture. The documentary claim is a verified slice of this input.
SELECT gen_random_uuid() AS reg,gen_random_uuid() AS create_key,gen_random_uuid() AS attach,
    gen_random_uuid() AS run_key,gen_random_uuid() AS ingest_key,gen_random_uuid() AS nonce,
    'Caffè e pasti' AS excerpt \gset
SELECT convert_to(:'excerpt','UTF8') AS bytes \gset
SELECT encode(sha256(:'bytes'::bytea),'hex') AS sha,length(:'bytes'::bytea) AS size \gset
SELECT actor_id AS who FROM access.accounts WHERE login_name='testadmin' \gset
SELECT actor_id AS other_actor FROM access.accounts WHERE login_name='testeditor' \gset
SELECT actor_id AS importer FROM access.actors WHERE database_role='fixture_importer' \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.source_register(:'reg','{"name":"Rome food guide","source_kind":"guide"}') AS source \gset
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','guide',
    'sha256',:'sha','byte_length',:size,'media_type','text/plain','acquired_at',NULL,
    'provenance',jsonb_build_object('public',true,'ai_allowed',true))) AS op \gset
SELECT api.evidence_finish(:'op',jsonb_build_object('sha256',:'sha','size',:size,'media_type','text/plain',
    'region','local','bucket','controlled','key',:'sha'))->>'acquisition_id' AS acq \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.source_admit(:'source','verified permission');
SELECT api.set_grants('source',:'source',:'who','{read,evidence}');
SELECT api.set_grants('source',:'source',:'other_actor','{read,evidence}');
SELECT api.set_grants('source',:'source',:'importer','{read,evidence}');
SELECT api.preparation_create(:'create_key','A') AS prep \gset
SELECT api.preparation_create(gen_random_uuid(),'B') AS second \gset
SELECT pg_temp.assert_true(api.preparation_create(:'create_key','A')=:'prep'
    AND (SELECT count(*)=2 FROM api.preparation_list() p WHERE p->>'preparation_id' IN (:'prep',:'second')),
    'workspace retry and list');
SELECT api.set_grants('preparation',:'prep',:'other_actor','{read,evidence}');
SELECT api.set_grants('preparation',:'second',:'other_actor','{read,evidence}');
SELECT api.set_grants('preparation',:'prep',:'importer','{read,edit,run,evidence,adopt}');
SELECT api.preparation_link(:'prep',:'acq',0,:'attach') AS attached \gset
SELECT pg_temp.assert_true(api.preparation_link(:'prep',:'acq',0,:'attach')=:'attached','replay exact membership');
SELECT api.preparation_link(:'second',:'acq',0,gen_random_uuid());
SELECT api.preparation_run(:'prep',:'run_key','meals','v2','{"map":"names","transform":"trim"}',
    '{"mapping_version":"2"}')->>'run_id' AS run \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_run(%L,gen_random_uuid(),''meals'',''v2'',''{}'',''{}'')',
    :'prep'),'40001');
SELECT jsonb_build_array(jsonb_build_object('key','001','start',0,'end',:size,'quote',:'excerpt',
    'facts',jsonb_build_object('name',:'excerpt'),'kind','service','normalized','{"name":"Meals"}'::jsonb,
    'proposal','{"name":"Coffee"}'::jsonb)) AS records \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_ingest(%L,%L,%L,%L,NULL,%L,%L)',
    :'prep',:'ingest_key',:'run',:'acq','wrong',:'records'),'22000');
SELECT pg_temp.expect_error(format('SELECT api.preparation_ingest(%L,%L,%L,%L,NULL,%L,%L)',
    :'prep',:'ingest_key',:'run',:'acq',:'bytes',replace(:'records','pasti','pranzi')),'22023','quote_mismatch');
SELECT api.preparation_ingest(:'prep',:'ingest_key',:'run',:'acq',NULL,:'bytes',:'records') AS observed \gset
SELECT :'observed'::jsonb#>>'{records,0,assertions,name}' AS fact,:'observed'::jsonb#>>'{records,0,proposal}' AS proposal \gset
SELECT pg_temp.assert_true(api.preparation_ingest(:'prep',:'ingest_key',:'run',:'acq',NULL,:'bytes',:'records')=:'observed',
    'no duplicate record');
SELECT pg_temp.assert_true(api.preparation_passage(:'prep',:'fact')#>>'{locator,quote}'=:'excerpt','exact UTF8 bytes');
SELECT pg_temp.expect_error(format('SELECT api.preparation_passage(%L,%L)',:'second',:'fact'),'42501');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.registry_begin(:'nonce');
SELECT api.set_grants('preparation',:'prep',:'other_actor','{read}');
COMMIT;
SET SESSION AUTHORIZATION fixture_backup;
SELECT api.registry_ack(:'nonce',api.registry_export()->>'digest');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read');
SELECT pg_temp.expect_error(format('SELECT api.preparation_original(%L,%L)',:'prep',:'acq'),'42501');
SELECT pg_temp.assert_true(api.preparation_original(:'second',:'acq')->>'sha256'=:'sha','other grant remains');
COMMIT;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.register_language('it','Italiano','Italian','ltr');
SELECT pg_temp.assert_true(api.preparation_read(:'second')->'items'='[]','originals only');
SELECT pg_temp.assert_true(api.preparation_inputs(:'prep')->'runs'->0->>'run_id'=:'run'
    AND api.preparation_inputs(:'prep',:'run')#>>'{records,0,proposal,body,name}'='Coffee','run and proposal');
SELECT api.preparation_freeze(:'second',gen_random_uuid(),1,'empty items') AS empty \gset
SELECT gen_random_uuid() AS save_key,gen_random_uuid() AS pin_key \gset
SELECT replace(replace('[
 {"key":"A1","kind":"service","expected":null,"state":"ready","proposal":"PROPOSAL",
  "body":{"name":"Caffè e pasti","description":"Draft","original_language":"it"},
  "decisions":{"name":{"mode":"source","assertions":["FACT"]}}},
 {"key":"O","kind":"organization","expected":null,"state":"ready","body":{"name":"O","original_language":"it"}},
 {"key":"R","kind":"record","expected":null,"state":"partial","body":{}}
]','FACT',:'fact'),'PROPOSAL',:'proposal') AS batch \gset
SELECT api.preparation_save(:'prep',:'save_key',:'batch','first') AS saved \gset
SELECT :'saved'::jsonb#>>'{items,0,item_id}' AS a,:'saved'::jsonb#>>'{items,0,item_version}' AS a1,
       :'saved'::jsonb#>>'{items,1,item_version}' AS org,(:'saved'::jsonb->>'revision')::int AS r \gset
SELECT pg_temp.assert_true(api.preparation_save(:'prep',:'save_key',:'batch','first')=:'saved','item replay');
SELECT pg_temp.expect_error(format('SELECT api.preparation_save(%L,%L,%L,''changed'')',:'prep',:'save_key',:'batch'),'40001');
SELECT pg_temp.expect_error(format('SELECT api.preparation_save(%L,gen_random_uuid(),%L,''same'')',:'prep',:'batch'),'40001');
SELECT api.preparation_freeze(:'prep',:'pin_key',:r,'first selection') AS v1 \gset
SELECT pg_temp.assert_true(api.preparation_freeze(:'prep',:'pin_key',:r,'first selection')=:'v1','version replay');
SELECT pg_temp.assert_true(jsonb_array_length(api.preparation_read(:'prep',:'v1')->'items')=3
    AND (SELECT count(*)=1 FROM api.preparation_compare(:'prep',NULL,:'v1') WHERE outcome='partial'),
    'non-service and partial version members');
SELECT pg_temp.expect_error(format('SELECT api.preparation_read(%L,%L)',:'second',:'v1'),'42501');
SELECT api.preparation_save(:'prep',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key','A1',
    'kind','service','expected',:'a1','state','ready','body','{"name":"Pasti","original_language":"it"}'::jsonb)),
    'corrected') AS changed \gset
SELECT :'changed'::jsonb#>>'{items,0,item_version}' AS a2,(:'changed'::jsonb->>'revision')::int AS r \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_freeze(%L,gen_random_uuid(),%s,''stale'')',
    :'prep',:r-1),'40001');
SELECT api.preparation_freeze(:'prep',gen_random_uuid(),:r,'single organization',ARRAY[:'org'::uuid]) AS v2 \gset
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM api.preparation_compare(:'prep',:'v1',:'v2') WHERE outcome='missing')
    AND api.preparation_read(:'prep',:'v1')#>>'{items,0,body,name}'=:'excerpt','immutable subset and old head');
SELECT pg_temp.assert_true((SELECT h#>>'{origins,name,mode}'='source' FROM api.preparation_history(:'prep',:'a') h
    WHERE h->>'item_version'=:'a1'),'provenance and history');
SELECT pg_temp.expect_error(format('SELECT api.preparation_recovery_preview(%L,%L,%L,''{name}'')',
    :'prep',:'a2',:'org'),'40001');
SELECT api.preparation_recovery_preview(:'prep',:'a2',:'a1','{description}') AS preview \gset
SELECT pg_temp.assert_true(:'preview'::jsonb#>>'{changes,description,present}'='false','missing distinguished');
SELECT api.preparation_recover( :'prep',(:'preview'::jsonb->>'preview_id')::uuid,'restore') AS restored \gset
SELECT pg_temp.assert_true(api.preparation_recover(:'prep',(:'preview'::jsonb->>'preview_id')::uuid,'restore')=:'restored'
    AND api.preparation_read(:'prep')#>>'{items,0,body,description}'='Draft'
    AND api.preparation_read(:'prep')#>>'{items,0,body,name}'='Pasti','recovery preserves unrelated values');
SELECT api.preparation_trash(:'second',2,true,'trash') AS n \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_read(%L)',:'second'),'42501');
SELECT api.preparation_trash(:'second',:n,false,'restore');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'write');
SELECT pg_temp.expect_error(format('SELECT api.preparation_save(%L,%L,%L,''first'')',:'prep',:'save_key',:'batch'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.preparation_inputs(%L)',:'prep'),'42501');
COMMIT;

-- I1 / I2. Commit valid rows, retry only rejects and compare again after
-- every intervening private edit, source relation or confirmed version.
SELECT jsonb_build_object('acquisition_id',:'acq','run_id',:'run','complete',true,'items',
    '[{"key":"01","kind":"service","state":"ready","body":{"name":"Soup","original_language":"it"}},
      {"key":"02","kind":"service","state":"ready","body":{"name":"Bread","original_language":"it"}},
      {"key":"03","kind":"service","state":"ready","body":{"name":"","original_language":"it"}}]'::jsonb) AS sync_body,
    gen_random_uuid() AS sync_key \gset
SET SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.preparation_save(%L,gen_random_uuid(),%L,''bypass'')',:'prep',:'batch'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.sync_stage(%L,%L,%L)',:'prep',:'sync_key',
    jsonb_set(:'sync_body','{items,0,key}',to_jsonb(bad))),'22023','invalid_sync_keys')
    FROM unnest(ARRAY[repeat('x',501),E'\t\n',U&'\00A0\200B']) bad;
SELECT pg_temp.assert_true(api.sync_stage(:'prep',gen_random_uuid(),
    jsonb_set(:'sync_body','{items,0,key}',to_jsonb(repeat('è',500))))->>'token' IS NOT NULL,
    '500 characters allowed at preview');
SELECT api.sync_stage(:'prep',:'sync_key',:'sync_body') AS preview \gset
SELECT pg_temp.assert_true(api.sync_stage(:'prep',:'sync_key',:'sync_body')=:'preview','staged replay');
SELECT pg_temp.expect_error(format('SELECT api.sync_stage(%L,%L,%L)',:'prep',:'sync_key',
    replace(:'sync_body','Soup','Other')),'40001');
SELECT :'preview'::jsonb->>'token' AS token \gset
SELECT api.sync_stage(:'prep',gen_random_uuid(),:'sync_body')->>'token' AS stale \gset
SELECT api.sync_confirm(:'prep',:'token') AS first \gset
SELECT pg_temp.assert_true(api.sync_confirm(:'prep',:'token')=:'first'
    AND :'first'::jsonb#>>'{entries,0,status}'='applied' AND :'first'::jsonb#>>'{entries,2,status}'='rejected'
    AND :'first'::jsonb#>>'{entries,2,failure}'='22023','partial source result and exact replay');
SELECT pg_temp.expect_error(format('SELECT api.sync_confirm(%L,%L,''{01}'')',:'prep',:'token'),'40001');
SELECT pg_temp.expect_error(format('SELECT api.sync_confirm(%L,%L)',:'prep',:'stale'),'40001');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM jsonb_array_elements(api.preparation_read(:'prep')->'items') i
    WHERE i->>'key'='03'),'no rejected subject');
SELECT jsonb_set(:'sync_body','{items,2,body,name}','"Tea"') AS corrected \gset
SELECT api.sync_stage(:'prep',gen_random_uuid(),:'corrected')->>'token' AS selective \gset
SELECT api.sync_confirm(:'prep',:'selective','{03}') AS retry \gset
SELECT pg_temp.assert_true(:'retry'::jsonb#>>'{entries,0,status}'='skipped'
    AND :'retry'::jsonb#>>'{entries,2,status}'='applied'
    AND (SELECT count(*)=2 FROM api.sync_history(:'prep')),'selective retry');
SELECT api.sync_stage(:'prep',gen_random_uuid(),:'corrected')->>'token' AS stale \gset
SELECT i->>'item_id' AS first_id,i->>'item_version' AS first_head FROM jsonb_array_elements(
    api.preparation_read(:'prep')->'items') i WHERE i->>'key'='01' \gset
SELECT i->>'item_id' AS second_id FROM jsonb_array_elements(api.preparation_read(:'prep')->'items') i
    WHERE i->>'key'='02' \gset
SELECT api.preparation_relate(:'prep',:'first_id',:'second_id','distinct',(:'retry'::jsonb->>'revision')::bigint,'reviewed');
SELECT pg_temp.assert_true((SELECT relation->>'relation'='distinct' FROM api.preparation_relations(:'prep') relation),
    'explicit relationship');
SELECT pg_temp.expect_error(format('SELECT api.sync_confirm(%L,%L)',:'prep',:'stale'),'40001');
SELECT api.sync_stage(:'prep',gen_random_uuid(),:'corrected')->>'token' AS stale \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.preparation_save(:'prep',gen_random_uuid(),jsonb_build_array(jsonb_build_object('key','01',
    'expected',:'first_head','kind','service','state','ready','body','{"name":"Private edit","original_language":"it"}'::jsonb)),
    'correct import');
COMMIT;
SET SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.sync_confirm(%L,%L)',:'prep',:'stale'),'40001');
SELECT api.sync_stage(:'prep',gen_random_uuid(),:'corrected'::jsonb#-'{items,1}')->>'token' AS compare \gset
SELECT api.sync_confirm(:'prep',:'compare') AS last \gset
SELECT pg_temp.assert_true(:'last'::jsonb#>>'{entries,0,status}'='conflict'
    AND :'last'::jsonb#>>'{entries,1,status}'='missing' AND :'last'::jsonb#>>'{entries,2,status}'='unchanged',
    'manual protection and no withdrawal on absence');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM jsonb_array_elements(api.preparation_read(:'prep')->'items') i
    WHERE i->'body'->>'name' IN ('Private edit','Bread')),'source cannot overwrite or remove');
RESET SESSION AUTHORIZATION;

-- Structured editions require every member to be linked, parsed and pinned.
SELECT gen_random_uuid() AS new_delivery,convert_to('[{"name":"Caffè"}]','UTF8') AS json_bytes,
    convert_to('1,"A,B"','UTF8') AS csv_bytes \gset
SELECT encode(sha256(:'json_bytes'::bytea),'hex') AS json_sha,encode(sha256(:'csv_bytes'::bytea),'hex') AS csv_sha \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','json',
    'sha256',:'json_sha','byte_length',length(:'json_bytes'::bytea),'media_type','application/json','acquired_at',NULL,
    'provenance','{}'::jsonb,'edition',jsonb_build_object('delivery',:'new_delivery','member','schools',
    'format','json','encoding','UTF8'))) AS json_op \gset
SELECT api.evidence_finish(:'json_op',jsonb_build_object('sha256',:'json_sha','size',length(:'json_bytes'::bytea),
    'media_type','application/json','region','test','bucket','private','key',:'json_sha'))->>'acquisition_id' AS json_acq \gset
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','csv',
    'sha256',:'csv_sha','byte_length',length(:'csv_bytes'::bytea),'media_type','text/csv','acquired_at',NULL,
    'provenance','{}'::jsonb,'edition',jsonb_build_object('delivery',:'new_delivery','member','locations',
    'format','csv','encoding','UTF8'))) AS csv_op \gset
SELECT api.evidence_finish(:'csv_op',jsonb_build_object('sha256',:'csv_sha','size',length(:'csv_bytes'::bytea),
    'media_type','text/csv','region','test','bucket','private','key',:'csv_sha'))->>'acquisition_id' AS csv_acq \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT api.preparation_read(:'prep')->>'revision' AS num \gset
SELECT api.preparation_link(:'prep',:'json_acq',:num,gen_random_uuid());
SELECT api.preparation_link(:'prep',:'csv_acq',:num+1,gen_random_uuid());
SELECT jsonb_build_array(jsonb_build_object('key','r1','start',1,'end',length(:'json_bytes'::bytea)-1,
    'path','[0]'::jsonb,'quote','{"name":"Caffè"}','facts','{"name":"Caffè"}'::jsonb)) AS jr \gset
SELECT pg_temp.expect_error(format('SELECT api.preparation_ingest(%L,gen_random_uuid(),%L,%L,NULL,%L,%L)',
    :'prep',:'run',:'json_acq',:'json_bytes',replace(:'jr','[0]','["0"]')),'22023','wrong_path_type');
SELECT api.preparation_ingest(:'prep',gen_random_uuid(),:'run',:'json_acq',NULL,:'json_bytes',:'jr');
SELECT api.preparation_ingest(:'prep',gen_random_uuid(),:'run',:'csv_acq',NULL,:'csv_bytes',
    jsonb_build_array(jsonb_build_object('key','r2','start',0,'end',length(:'csv_bytes'::bytea),
        'quote','1,"A,B"','facts','{"name":"A,B"}'::jsonb)));
SELECT jsonb_build_object('scope','city','members',jsonb_build_array(
    jsonb_build_object('key','schools','run_id',:'run','acquisition_id',:'json_acq','count',1,'sha256',:'json_sha'),
    jsonb_build_object('key','locations','run_id',:'run','acquisition_id',:'csv_acq','count',1,'sha256',:'csv_sha'))) AS manifest \gset
SELECT api.edition_seal(:'prep',:'source',:'new_delivery',:'manifest') AS receipt \gset
SELECT :'receipt'::jsonb->>'edition_id' AS edition \gset
SELECT pg_temp.assert_true(api.edition_seal(:'prep',:'source',:'new_delivery',:'manifest')=:'receipt'
    AND (SELECT count(*)=1 FROM api.edition_receipts(:'prep',:'new_delivery')),'complete edition and replay');
SELECT pg_temp.expect_error(format('SELECT api.edition_seal(%L,%L,%L,%L)',:'prep',:'source',:'new_delivery',
    replace(:'manifest','city','county')),'40001');
SELECT pg_temp.assert_true(api.edition_value(:'prep',:'edition','locations','r2','[1]')->>'value'='A,B'
    AND api.edition_value(:'prep',:'edition','schools','r1','["name"]')->>'value'='Caffè','record locators');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.expect_error(format('SELECT api.preparation_save(%L,gen_random_uuid(),%L,''manual'')',:'prep',
    '[{"key":"manual","kind":"service","state":"ready","expected":null,"body":{"name":"X","original_language":"it"}}]'),
    '42501','manual_service_requires_intake');
ROLLBACK;
-- Check that the exact member remains subject to live authorization.
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.registry_begin(gen_random_uuid());
SELECT api.set_grants('source',:'source',:'importer','{read}');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.edition_value(%L,%L,''locations'',''r2'',''[1]'')',:'prep',:'edition'),'42501');
ROLLBACK;

BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_evidence;
SELECT api.registry_begin(gen_random_uuid());
SELECT api.evidence_suppress(:'source',:'json_acq','synthetic withdrawal');
SET LOCAL SESSION AUTHORIZATION fixture_importer;
SELECT pg_temp.expect_error(format('SELECT api.edition_value(%L,%L,''schools'',''r1'',''["name"]'')',:'prep',:'edition'),'42501');
ROLLBACK;
