-- Real roles throughout; fixtures roll back after checks.
\ir helpers.sql
BEGIN;
CREATE ROLE egi_m1_editor LOGIN IN ROLE egi_editorial;
CREATE ROLE egi_m1_intake LOGIN IN ROLE egi_intake;
CREATE ROLE egi_m1_worker LOGIN IN ROLE egi_preparation_worker;
CREATE ROLE egi_m1_retention LOGIN IN ROLE egi_retention;
SELECT access.create_person('m1-admin','M1 admin','admin',encode(sha256(convert_to('m1-invite','UTF8')),'hex'),NULL) AS acct \gset
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT access.accept_invitation(encode(sha256(convert_to('m1-invite','UTF8')),'hex'),'password','$argon2id$a',NULL,NULL,'JBSWY3DPEHPK3PXP');
SELECT access.open_session(:'acct',encode(sha256(convert_to('m1-session','UTF8')),'hex'),'password',true);
SELECT access.verify_session(encode(sha256(convert_to('m1-session','UTF8')),'hex'));
SELECT editorial.register_community_source('{"name":"M1 fixture","source_kind":"directory"}',gen_random_uuid())->>'source_id' AS src \gset
SELECT preparation.create_workspace(:'src','M1 fixture',gen_random_uuid())->>'id' AS ws, gen_random_uuid() AS delivery \gset
SELECT E'a;b\r\n1;"a\n""b"""\r\n' AS csv, '[{"courses":[{"hours":"10"}],"extra":null}]' AS js \gset
SELECT jsonb_build_object('scope','{}'::jsonb,'members',jsonb_build_array(
 jsonb_build_object('key','a','encoding','UTF8','format','csv','sha256',encode(sha256(convert_to(:'csv','UTF8')),'hex')),
 jsonb_build_object('key','b','encoding','UTF8','format','json','sha256',encode(sha256(convert_to(:'js','UTF8')),'hex')))) AS manifest,
 jsonb_build_array(jsonb_build_object('parser_version','fixture1','settings','{"delimiter":";","header":true}'::jsonb,'records',
 jsonb_build_array(jsonb_build_object('start',0,'end',5),jsonb_build_object('start',5,'end',octet_length(:'csv')))),
 jsonb_build_object('parser_version','fixture1','settings','{}'::jsonb,'records',jsonb_build_array(jsonb_build_object('start',1,'end',octet_length(:'js')-1,'path','[0]'::jsonb)))) AS ix \gset
SELECT preparation.register_edition(:'ws',:'delivery',:'manifest',ARRAY[convert_to(:'csv','UTF8'),convert_to(:'js','UTF8')],:'ix') AS receipt \gset
SELECT :'receipt'::jsonb->>'edition_id' AS edition, :'receipt'::jsonb#>>'{members,0,index_id}' AS ci, :'receipt'::jsonb#>>'{members,1,index_id}' AS ji, :'receipt'::jsonb#>>'{members,1,member_id}' AS jm \gset
SELECT '[{"x":1},{"x":1}]' AS twins, jsonb_build_object('members',jsonb_build_array(jsonb_build_object(
 'key','twins','format','json','encoding','UTF8','sha256',encode(sha256(convert_to('[{"x":1},{"x":1}]','UTF8')),'hex'))),'scope','{}'::jsonb) AS twin_manifest \gset
SELECT pg_temp.expect_error(format('SELECT preparation.register_edition(%L,gen_random_uuid(),%L,ARRAY[convert_to(%L,''UTF8'')],%L)',:'ws',:'twin_manifest',:'twins',
 '[{"parser_version":"1","settings":{},"records":[{"start":9,"end":16,"path":[1]}]}]'),'22023','incomplete_json_index');
SELECT pg_temp.expect_error(format('SELECT preparation.register_edition(%L,gen_random_uuid(),%L,ARRAY[convert_to(%L,''UTF8'')],%L)',:'ws',:'twin_manifest',:'twins',
 '[{"parser_version":"1","settings":{"record_path":[1]},"records":[{"start":1,"end":8,"path":[1]}]}]'),'22023','invalid_record_path');
SELECT pg_temp.assert_true(preparation.list_workspace_editions(:'ws')#>>'{editions,0,edition_id}'=:'edition','reopen workspace');
SELECT pg_temp.expect_error(format('SELECT preparation.register_edition(%L,gen_random_uuid(),%L,ARRAY[convert_to(%L,''UTF8''),convert_to(%L,''UTF8'')],%L)',:'ws',:'manifest',:'csv',:'js',jsonb_set(:'ix'::jsonb,'{0,records,0,end}','999999')),'22023','invalid_record_range');
SELECT pg_temp.assert_true(preparation.read_edition_receipt(:'ws',:'delivery')=:'receipt'::jsonb,'durable receipt');
SELECT pg_temp.assert_true(preparation.register_edition(:'ws',:'delivery',:'manifest',ARRAY[convert_to(:'csv','UTF8'),convert_to(:'js','UTF8')],:'ix')=:'receipt'::jsonb,'retry once');
SELECT pg_temp.expect_error(format('SELECT preparation.register_edition(%L,%L,%L,ARRAY[convert_to(%L,''UTF8''),convert_to(%L,''UTF8'')],%L)',:'ws',:'delivery',:'manifest',:'csv'||'x',:'js',:'ix'),'40001','delivery_conflict');
SELECT pg_temp.assert_true(preparation.resolve_edition_fact(:'edition',:'ci',1,'{"column":1}')->>'original_value'=E'a\n"b"','logical csv record');
SELECT preparation.resolve_edition_fact(:'edition',:'ji',0,'{"path":[0,"courses",0,"hours"]}')->>'locator_id' AS lid \gset
SELECT pg_temp.assert_true(preparation.read_edition_fact(:'lid')->>'original_value'='10','typed nested JSON reference');
SELECT pg_temp.assert_true(preparation.resolve_edition_fact(:'edition',:'ji',0,'{"path":[0,"extra"]}')->'original_value'='null'::jsonb,'JSON null distinct from missing');
SELECT pg_temp.assert_true(convert_from(decode(preparation.read_edition_member(:'edition',:'jm')->>'original_base64','base64'),'UTF8')=:'js','exact bytes after reload');
RESET SESSION AUTHORIZATION;
INSERT INTO governance.actors(database_role,display_name) VALUES(NULL,'independent moderator') RETURNING actor_id AS outsider \gset
INSERT INTO access.accounts(actor_id,login_name,role,state) VALUES(:'outsider','m1-outside','moderator','active') RETURNING account_id AS oa \gset
INSERT INTO access.sessions(account_id,token_hash,method,second_factor,expires_at) VALUES(:'oa',encode(sha256(convert_to('m1-outsider','UTF8')),'hex'),'oidc',true,clock_timestamp()+interval '1 day');
-- Isolate the next simulated HTTP request inside this rollback-only fixture.
DELETE FROM access.request_actors WHERE transaction_id=pg_current_xact_id();
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT access.verify_session(encode(sha256(convert_to('m1-outsider','UTF8')),'hex'));
SELECT pg_temp.expect_error(format('SELECT preparation.read_edition_fact(%L)',:'lid'),'P0002');
SELECT preparation.create_workspace(:'src','Independent retention',gen_random_uuid())->>'id' AS second_ws \gset
SELECT preparation.register_edition(:'second_ws',:'delivery',:'manifest',ARRAY[convert_to(:'csv','UTF8'),convert_to(:'js','UTF8')],:'ix')->>'edition_id' AS second_edition \gset
RESET SESSION AUTHORIZATION;
UPDATE preparation.editions SET expires_at=clock_timestamp()-interval '1 minute' WHERE id=:'edition';
-- Isolate the next simulated HTTP request inside this rollback-only fixture.
DELETE FROM access.request_actors WHERE transaction_id=pg_current_xact_id();
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT access.verify_session(encode(sha256(convert_to('m1-session','UTF8')),'hex'));
SELECT pg_temp.expect_error(format('SELECT preparation.read_edition_fact(%L)',:'lid'),'P0002');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_retention;
SELECT preparation.purge_trash();
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM preparation.editions WHERE id=:'edition') AND EXISTS(SELECT FROM preparation.editions WHERE id=:'second_edition'),'independent purge');
\if :{?keep_m1_transaction}
\else
ROLLBACK;
\endif
