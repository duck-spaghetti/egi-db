-- Synthetic workspace acquisition, replay, authorization and extraction contract.
\ir helpers.sql
CREATE ROLE egi_sgf_probe LOGIN IN ROLE egi_editorial,egi_archive_writer;
INSERT INTO sources.registry(code,name,source_kind)
 VALUES('sgf-synthetic','Synthetic source','directory') RETURNING source_id AS src \gset
INSERT INTO governance.actors(database_role,display_name) VALUES(NULL,'Synthetic owner') RETURNING actor_id AS owner \gset
INSERT INTO access.accounts(actor_id,login_name,role,state) VALUES(:'owner','sgf-owner','moderator','active');
INSERT INTO access.sessions(account_id,token_hash,method,second_factor,expires_at)
 SELECT account_id,encode(sha256(convert_to('sgf-owner','UTF8')),'hex'),'oidc',true,clock_timestamp()+interval '1 day'
 FROM access.accounts WHERE actor_id=:'owner';
SET SESSION AUTHORIZATION egi_sgf_probe;
BEGIN;
SELECT access.verify_session(encode(sha256(convert_to('sgf-owner','UTF8')),'hex'));
SELECT preparation.create_workspace(:'src','Synthetic workspace',gen_random_uuid())->>'id' AS ws \gset
SELECT gen_random_uuid() AS req \gset
SELECT jsonb_build_object('kind','text','domain','workspace:'||:'ws','resource','synthetic',
 'sha256',encode(sha256(convert_to('Synthetic text','UTF8')),'hex'),'byte_length',14,'media_type','text/plain',
 'acquired_at',NULL,'source_id',:'src','provenance',jsonb_build_object('public_attestation',true)) AS meta \gset
SELECT preparation.begin_acquisition(:'ws',1,:'req',:'meta'::jsonb) AS intent \gset
SELECT jsonb_build_object('region','local-test','bucket','synthetic-originals','key','synthetic/original',
 'sha256',:'meta'::jsonb->>'sha256','size',14,'media_type','text/plain') AS ref \gset
SELECT preparation.complete_acquisition(:'intent',:'ref'::jsonb) AS receipt \gset
SELECT :'receipt'::jsonb->>'acquisition_id' AS aid, :'receipt'::jsonb->>'input_id' AS inp \gset
SELECT pg_temp.assert_true(preparation.begin_acquisition(:'ws',1,:'req',:'meta'::jsonb)=:'intent'::uuid,'acquisition replay');
SELECT pg_temp.assert_true(preparation.complete_acquisition(:'intent',:'ref'::jsonb)=:'receipt'::jsonb,'complete replay');
SELECT pg_temp.expect_error(format('SELECT preparation.complete_acquisition(%L,%L)', :'intent',
 jsonb_set(:'ref'::jsonb,'{key}','"synthetic/other"')),'22000','archive_intent_digest_mismatch');

SELECT pg_temp.expect_error(format('SELECT preparation.begin_acquisition(%L,1,%L,%L)',:'ws',:'req',
 jsonb_set(:'meta'::jsonb,'{resource}','"changed"')),'40001','archive_request_conflict');
SELECT pg_temp.assert_true(preparation.read_acquisition(:'ws',:'aid')->'content'->>'sha256'=:'meta'::jsonb->>'sha256','original resolved');
SELECT preparation.request_extraction(:'ws',:'aid',2,gen_random_uuid(),
 '{"method":"synthetic","version":"1","configuration":{}}')->>'operation_id' AS attempt \gset
SELECT preparation.fail_extraction(:'attempt','parsing');
SELECT preparation.request_extraction(:'ws',:'aid',2,gen_random_uuid(),
 '{"method":"synthetic","version":"1","configuration":{}}')->>'operation_id' AS retry \gset
SELECT preparation.start_extraction(:'retry');
SELECT preparation.complete_extraction(:'retry',jsonb_set(:'ref'::jsonb,'{key}','"synthetic/derived"')) AS extracted \gset
SELECT pg_temp.assert_true(:'extracted'::jsonb->>'acquisition_id'=:'aid','retry retains acquisition');
SELECT pg_temp.assert_true(preparation.prepare_archived_input(:'ws',:'inp',convert_to('Synthetic text','UTF8'))->>'text'='Synthetic text','verified eligibility');
SELECT pg_temp.expect_error(format('SELECT preparation.prepare_archived_input(%L,%L,convert_to(%L,%L))',
  :'ws',:'inp','wrong','UTF8'),'22023','public_source_attestation_required');

SELECT pg_temp.expect_error(format('SELECT preparation.complete_extraction(%L,%L)', :'retry',
 jsonb_set(:'ref'::jsonb,'{key}','"synthetic/other"')),'22000','archive_intent_digest_mismatch');

SELECT pg_temp.assert_true(preparation.read_acquisition(:'ws',:'aid')->'content'->>'sha256'=:'meta'::jsonb->>'sha256','original remains');
SELECT gen_random_uuid() AS delivery \gset
SELECT jsonb_build_object('kind','edition_member','domain','workspace:'||:'ws','resource','synthetic-edition',
 'sha256',encode(sha256(convert_to('name,city'||chr(10)||'A,Roma'||chr(10),'UTF8')),'hex'),
 'byte_length',17,'media_type','text/csv','acquired_at',NULL,'source_id',:'src',
 'provenance',jsonb_build_object('public_attestation',false),'format','csv','encoding','UTF8',
 'delivery',:'delivery','member','upload') AS edition_meta \gset
SELECT preparation.begin_acquisition(:'ws',2,:'delivery',:'edition_meta'::jsonb) AS edition_intent \gset
SELECT jsonb_set(jsonb_set(jsonb_set(jsonb_set(:'ref'::jsonb,'{key}','"synthetic/edition"'),'{sha256}',to_jsonb(:'edition_meta'::jsonb->>'sha256')),
 '{size}','17'),'{media_type}','"text/csv"') AS edition_ref \gset
SELECT preparation.complete_acquisition(:'edition_intent',:'edition_ref'::jsonb)->>'acquisition_id' AS edition_aid \gset
SELECT jsonb_build_object('members',jsonb_build_array(jsonb_build_object('key','upload','format','csv','encoding','UTF8',
  'sha256',:'edition_meta'::jsonb->>'sha256')),'complete',false,'scope','{}'::jsonb) AS edition_manifest \gset
SELECT pg_temp.expect_error(format('SELECT preparation.register_archived_edition(%L,%L,%L,convert_to(%L,%L),%L)',
 :'ws',:'delivery',:'edition_manifest','name,city'||chr(10)||'A,Roma'||chr(10),'UTF8','{}'),'55000','extraction_not_ready');
SELECT preparation.request_extraction(:'ws',:'edition_aid',2,gen_random_uuid(),
 '{"method":"community-records","version":"1","configuration":{"format":"csv","encoding":"UTF8"}}')->>'operation_id' AS edition_attempt \gset
SELECT preparation.start_extraction(:'edition_attempt');
SELECT preparation.complete_extraction(:'edition_attempt',jsonb_set(:'ref'::jsonb,'{key}','"synthetic/edition-index"'));
SELECT preparation.register_archived_edition(:'ws',:'delivery',:'edition_manifest'::jsonb,
 convert_to('name,city'||chr(10)||'A,Roma'||chr(10),'UTF8'),
 '{"parser_version":"synthetic","settings":{"delimiter":","},"records":[{"start":0,"end":10},{"start":10,"end":17}]}')
 AS edition_receipt \gset
SELECT :'edition_receipt'::jsonb->>'edition_id' AS eid, :'edition_receipt'::jsonb#>>'{members,0,index_id}' AS ix \gset
SELECT pg_temp.assert_true(preparation.resolve_edition_fact(:'eid',:'ix',1,'{"column":1}')->>'original_value'='Roma','archived CSV fact');
SELECT pg_temp.assert_true(preparation.read_archived_delivery(:'ws',:'delivery')->>'edition_member_id' IS NOT NULL,'archived receipt');


-- Validate citations against transient, hash-verified original bytes.
SELECT preparation.create_items(:'ws',:'inp',NULL,
 jsonb_build_array(jsonb_build_object('creation_key',gen_random_uuid())),gen_random_uuid()) AS cards \gset
SELECT :'cards'::jsonb#>>'{items,0,item_id}' AS card, :'cards'::jsonb#>>'{items,0,version_id}' AS version \gset
SELECT preparation.read_item(:'ws',:'card',NULL)#>'{version,payload}' AS blank \gset
SELECT jsonb_set(jsonb_set(:'blank'::jsonb,'{service}',jsonb_build_object('name','Synthetic')),
 '{evidence}',jsonb_build_array(jsonb_build_object('id',gen_random_uuid(),'path','/service/name',
 'input_id',:'inp','input_hash',:'meta'::jsonb->>'sha256','kind','stated',
 'span',jsonb_build_object('start',0,'end',9),'quote','Synthetic'))) AS filled \gset
SELECT jsonb_build_array(jsonb_build_object('item_id',:'card','expected_version',:'version',
 'payload',:'filled'::jsonb)) AS changes \gset
SELECT pg_temp.expect_error(format('SELECT preparation.save_archived_items(%L,%L,gen_random_uuid(),%L)',
 :'ws',:'changes',jsonb_build_object(:'inp',encode(convert_to('wrong','UTF8'),'base64'))),
 '22000','archive_intent_digest_mismatch');
SELECT preparation.save_archived_items(:'ws',:'changes',gen_random_uuid(),
 jsonb_build_object(:'inp',encode(convert_to('Synthetic text','UTF8'),'base64'))) AS saved \gset
SELECT pg_temp.assert_true(preparation.read_item(:'ws',:'card',NULL)#>'{version,payload}'=:'filled'::jsonb,
 'verified archived citation');

COMMIT;
RESET SESSION AUTHORIZATION;
