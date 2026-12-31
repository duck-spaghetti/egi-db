-- Populate both historical conversion paths under the actual 018 bodies.
-- The caller upgrades the database without changing the saved decisions.
\ir helpers.sql
CREATE ROLE legacy_intake LOGIN IN ROLE egi_intake;
CREATE ROLE legacy_map LOGIN IN ROLE egi_map_reader;
SELECT access.register_machine('legacy_intake','Previous intake');
SELECT access.register_machine('legacy_map','Previous reader');
\set historical true
\set editor legacy_editor
\set reader legacy_map
\set submitter legacy_intake
\set direct true
\set slug prior-correction
\ir retained-report.sql
\set direct false
\set slug prior-resolution
\ir retained-report.sql

-- 018 accepted a numeric edition member and an overlong comparison key.
-- Leave one completed receipt of each kind for a lost-reply retry.
CREATE ROLE legacy_writer LOGIN IN ROLE egi_evidence_writer;
CREATE ROLE legacy_importer LOGIN IN ROLE egi_importer;
SELECT access.register_machine('legacy_writer','Previous writer');
SELECT access.register_machine('legacy_importer','Previous importer') AS producer \gset
SET SESSION AUTHORIZATION legacy_writer;
SELECT api.source_register(gen_random_uuid(),'{"name":"Previous edition","source_kind":"fixture"}') AS source \gset
SELECT api.evidence_begin(:'source',gen_random_uuid(),jsonb_build_object('operation','original','resource','legacy',
    'sha256',repeat('a',64),'byte_length',2,'media_type','text/csv','acquired_at',NULL,'provenance','{}'::jsonb,
    'edition',jsonb_build_object('delivery',gen_random_uuid(),'member',1,'format','csv','encoding','UTF8'))) AS op \gset
SELECT api.evidence_finish(:'op',jsonb_build_object('region','local','bucket','test','key','legacy',
    'sha256',repeat('a',64),'size',2,'media_type','text/csv'))->>'acquisition_id' AS acq \gset
RESET SESSION AUTHORIZATION;
BEGIN;
SET LOCAL SESSION AUTHORIZATION legacy_editor;
SELECT api.verify_session(repeat('a',64),'write');
SELECT api.preparation_create(gen_random_uuid(),'Historical input') AS prep \gset
SELECT api.set_grants('preparation',:'prep',:'producer','{read,edit,evidence,run}');
SELECT api.set_grants('source',:'source',:'producer','{read,evidence}');
COMMIT;
SET SESSION AUTHORIZATION legacy_importer;
SELECT api.preparation_link(:'prep',:'acq',0,gen_random_uuid());
SELECT api.preparation_run(:'prep',gen_random_uuid(),'file','1','{}','{}')->>'run_id' AS run \gset
SELECT api.sync_stage(:'prep',gen_random_uuid(),jsonb_build_object(
    'acquisition_id',:'acq','run_id',:'run','complete',true,'items',
    jsonb_build_array(jsonb_build_object('key',repeat('x',501),'kind','service','state','partial','body','{}'::jsonb))))
    ->>'token' AS token \gset
SELECT api.sync_confirm(:'prep',:'token');
RESET SESSION AUTHORIZATION;
