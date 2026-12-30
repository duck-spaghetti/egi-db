-- I5 / C2. The importer must really cross the transaction boundary before
-- storage I/O. Use a hypothetical verified two-byte object, never a network.
\ir helpers.sql
SELECT gen_random_uuid() AS reg,gen_random_uuid() AS req,gen_random_uuid() AS nonce,
       gen_random_uuid() AS delivery \gset
SELECT actor_id AS other_actor FROM access.accounts WHERE login_name='testeditor' \gset
SELECT jsonb_build_object('name','North guide','source_kind','feed') AS origin,
    jsonb_build_object('operation','original','resource','guide','sha256',repeat('1',64),'byte_length',2,
    'media_type','text/csv','acquired_at','2023-01-02T10:00:00Z','provenance','{"uses_classified":true}'::jsonb,
    'edition',jsonb_build_object('delivery',:'delivery','member','first','format','csv','encoding','UTF8')) AS body,
    jsonb_build_object('region','test','bucket','private','key','fixture/original','sha256',repeat('1',64),
        'size',2,'media_type','text/csv') AS original \gset
SET SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.expect_error('SELECT * FROM sources.acquisitions','42501');
SELECT api.source_register(:'reg',:'origin') AS source \gset
SELECT pg_temp.assert_true(api.source_register(:'reg',:'origin')=:'source','registration replay');
SELECT pg_temp.expect_error(format('SELECT api.source_register(%L,%L)',:'reg',
    '{"name":"different","source_kind":"feed"}'),'40001');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM api.source_list() s WHERE s->>'source_id'=:'source'
    AND s->'admission'='null'),'no implied admission');
SELECT pg_temp.expect_error(format('SELECT api.source_admit(%L,''allowed'')',:'source'),'42501');
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,%L,%L)',:'source',:'req',
    jsonb_set(:'body','{edition,member}',bad)),'22023','invalid_edition')
    FROM unnest(ARRAY['1','true','{}','[]','null']::jsonb[]) AS bad;
-- A 32-digit JSON number also casts to UUID through ->>. It is not a string.
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,%L,%L)',:'source',:'req',
    jsonb_set(:'body','{edition,delivery}',repeat('1',32)::jsonb)),'22023','invalid_edition');
BEGIN;
SELECT api.evidence_begin(:'source',:'req',:'body') AS op \gset
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',:'original'),
    '22023','commit_intent_first');
COMMIT;
SELECT pg_temp.assert_true(api.evidence_begin(:'source',:'req',:'body')=:'op','recover intent');
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,%L,%L)',:'source',:'req',
    :'body'::jsonb||'{"resource":"different"}'::jsonb),'40001');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',
    :'original'::jsonb||'{"size":3}'::jsonb),'22000','capture_mismatch');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',
    :'original'::jsonb||jsonb_build_object('sha256',repeat('2',64))),'22000','capture_mismatch');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',
    :'original'::jsonb||'{"key":"../denied"}'::jsonb),'22023');
SELECT api.evidence_finish(:'op',:'original') AS receipt \gset
SELECT :'receipt'::jsonb->>'acquisition_id' AS acq \gset
SELECT pg_temp.assert_true(api.evidence_finish(:'op',:'original')=:'receipt'
    AND api.evidence_status(:'op')->'receipt'=:'receipt','replay exact receipt');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',
    :'original'::jsonb||'{"key":"another"}'::jsonb),'40001');
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_set(:'body'::jsonb-'edition','{acquired_at}','null')) AS next \gset
SELECT api.evidence_finish(:'next',:'original')->>'acquisition_id' AS later \gset
SELECT pg_temp.assert_true(:'acq'<>:'later' AND api.evidence_read(:'source',:'acq')->'edition'->>'member'='first',
    'independent observations');
SELECT jsonb_build_object('operation','extraction','acquisition_id',:'acq','method','text','version','2',
        'configuration','{}'::jsonb) AS recipe,
    :'original'::jsonb||jsonb_build_object('key','fixture/text','media_type','text/plain','sha256',repeat('2',64)) AS derived \gset
SELECT pg_temp.expect_error(format('SELECT api.evidence_begin(%L,gen_random_uuid(),%L)',:'source',
    jsonb_set(:'recipe',ARRAY[field],bad)),'22023','invalid_extraction')
    FROM unnest(ARRAY['method','version']) field CROSS JOIN unnest(ARRAY['1','true','{}','[]','null']::jsonb[]) bad;
SELECT api.evidence_begin(:'source',gen_random_uuid(),:'recipe') AS failed \gset
SELECT api.evidence_step(:'failed','running');
SELECT pg_temp.expect_error(format('SELECT api.evidence_step(%L,''failed'',''private payload'')',:'failed'),'22023');
SELECT api.evidence_step(:'failed','failed','parsing');
SELECT pg_temp.assert_true(api.evidence_status(:'failed')->>'failure'='parsing','failed attempt retained');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'failed',:'derived'),'40001');
SELECT api.evidence_begin(:'source',gen_random_uuid(),:'recipe') AS retry \gset
SELECT api.evidence_step(:'retry','running');
SELECT api.evidence_finish(:'retry',:'derived')->>'extraction_id' AS extraction \gset
SELECT pg_temp.assert_true(api.evidence_read(:'source',:'acq')->>'key'='fixture/original'
    AND api.evidence_read(:'source',:'acq',:'extraction')->>'key'='fixture/text','explicit extraction only');
SELECT pg_temp.expect_error(format('SELECT api.evidence_read(%L,%L,%L)',:'source',:'later',:'extraction'),'42501');
SELECT pg_temp.assert_true(api.evidence_alias(:'source','CM','guide') IS NULL,'unmigrated');
SELECT api.evidence_alias(:'source','CM','guide',:'acq',:'extraction');
SELECT pg_temp.assert_true(api.evidence_alias(:'source','CM','guide')->>'extraction_id'=:'extraction','alias pinned');
SELECT pg_temp.expect_error(format('SELECT api.evidence_alias(%L,''CM'',''guide'',%L)',:'source',:'later'),'40001');
SELECT api.evidence_use(:'source',:'acq','hold','review');
SELECT api.evidence_use(:'source',:'acq','hold','review');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(DISTINCT content_id)=1 FROM sources.acquisitions
    WHERE source_id=:'source') AND (SELECT count(*)=1 FROM sources.uses WHERE acquisition_id=:'acq'),'shared bytes and one hold');
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.source_admit(:'source','licensed') AS admitted \gset
SELECT pg_temp.assert_true(api.source_admit(:'source','retry')=:'admitted','preserve first admission');
SELECT api.set_grants('source',:'source',:'other_actor','{read,evidence}');
COMMIT;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read');
SELECT pg_temp.assert_true(api.evidence_read(:'source',:'acq')->>'source_id'=:'source','authorized original');
SELECT pg_temp.expect_error(format('SELECT api.evidence_finish(%L,%L)',:'op',:'original'),'42501');
COMMIT;
SET SESSION AUTHORIZATION fixture_backup;
SELECT pg_temp.assert_true((SELECT NOT eligible AND 'unknown_time'=ANY(holds)
    FROM api.retention_plan() WHERE acquisition_id=:'later'),'unknown acquisition time preserved');
SELECT pg_temp.assert_true((SELECT NOT eligible AND ARRAY['in_use','shared_content']<@holds
    FROM api.retention_plan() WHERE acquisition_id=:'acq'),'shared bytes protected');
SELECT api.backup_begin(now()+interval '30 days') AS backup \gset
SELECT pg_temp.expect_error(format('SELECT api.backup_manifest(%L)',:'backup'),'22023','snapshot_required');
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT api.backup_manifest(:'backup') AS manifest \gset
SELECT pg_temp.assert_true(jsonb_array_length(:'manifest'::jsonb->'contents')>=2
    AND api.backup_manifest(:'backup')=:'manifest','frozen membership');
COMMIT;
SELECT pg_temp.expect_error(format('SELECT api.backup_finish(%L,''{}'',''encrypted'')',:'backup'),'40001');
SELECT api.backup_finish(:'backup',:'manifest','encrypted-copy');
SELECT pg_temp.assert_true((SELECT 'backup'=ANY(holds) FROM api.retention_plan() WHERE acquisition_id=:'later'),
    'secondary protects original');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT pg_temp.expect_error(format('SELECT api.set_grants(''source'',%L,%L,''{read}'')',
    :'source',:'other_actor'),'55000','registry_fence_required');
SELECT api.registry_begin(:'nonce');
SELECT api.set_grants('source',:'source',:'other_actor','{read}');
COMMIT;
SET SESSION AUTHORIZATION fixture_backup;
SELECT api.registry_export() AS head \gset
SELECT pg_temp.assert_true(:'head'::jsonb->>'nonce'=:'nonce','secondary acknowledgement due');
SELECT pg_temp.expect_error(format('SELECT api.registry_ack(%L,''wrong'')',:'nonce'),'40001');
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION fixture_editor;
SELECT api.verify_session(repeat('b',64),'read');
SELECT pg_temp.expect_error(format('SELECT api.evidence_read(%L,%L)',:'source',:'acq'),'42501');
COMMIT;
SET SESSION AUTHORIZATION fixture_evidence;
SELECT pg_temp.expect_error('SELECT api.registry_begin(gen_random_uuid())','55000','registry_pending');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_backup;
SELECT api.registry_ack(:'nonce',:'head'::jsonb->>'digest');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_evidence;
SELECT api.evidence_use(:'source',:'acq','hold','review',true);
SELECT gen_random_uuid() AS nonce \gset
BEGIN;
SELECT api.registry_begin(:'nonce');
SELECT api.evidence_suppress(:'source',:'later','withdrawn observation');
COMMIT;
SELECT pg_temp.expect_error(format('SELECT api.evidence_read(%L,%L)',:'source',:'later'),'42501');
SELECT pg_temp.assert_true(api.evidence_read(:'source',:'acq')->>'key'='fixture/original','other acquisition survives');
RESET SESSION AUTHORIZATION;
SET SESSION AUTHORIZATION fixture_backup;
SELECT api.registry_ack(:'nonce',api.registry_export()->>'digest');
RESET SESSION AUTHORIZATION;
