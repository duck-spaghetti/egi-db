-- Exercise the visitor path without a moderator workspace.
\set keep_m1_transaction 1
\ir 46-edition-receipts.sql
\unset keep_m1_transaction
SET LOCAL SESSION AUTHORIZATION egi_m1_intake;
SELECT repeat('a',64) AS secret,gen_random_uuid() AS req,gen_random_uuid() AS subkey \gset
SELECT editorial.stage_visitor_draft(:'secret',:'req','{"text":"Office at 10","public_attestation":true,"source":"flyer"}',convert_to('private flyer','UTF8'),'text/plain') AS staged \gset
SELECT :'staged'::jsonb->>'draft_id' AS dr, :'staged'::jsonb->>'evidence_id' AS ev \gset
SELECT pg_temp.assert_true(editorial.stage_visitor_draft(:'secret',:'req','{"text":"Office at 10","public_attestation":true,"source":"flyer"}',convert_to('private flyer','UTF8'),'text/plain')=:'staged'::jsonb,'stage idempotent');
SELECT pg_temp.expect_error(format('SELECT editorial.read_visitor_draft_result(%L,%L)',:'dr',repeat('b',64)),'P0002');
SELECT editorial.request_visitor_draft_analysis(:'dr',:'secret',1,gen_random_uuid());
RESET SESSION AUTHORIZATION;
\ir fixtures.sql
SELECT pg_temp.save('organization', '{"name":"Private contact test","contacts":[{"channel_type":"other","value":"Office","is_public":false}]}');
SET LOCAL SESSION AUTHORIZATION egi_m1_worker;
SELECT editorial.claim_visitor_analysis() AS work \gset
SELECT pg_temp.assert_true(:'work'::jsonb->>'text'=repeat(' ',length('Office'))||' at 10' AND NOT (:'work'::jsonb ? 'original_base64'),'eligible text only');
SELECT editorial.finish_visitor_analysis((:'work'::jsonb->>'job_id')::uuid,(:'work'::jsonb->>'lease')::uuid,
 '{"candidates":[{"field":"hours","value":"10","start":10,"end":12,"quote":"10"}]}');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_intake;
SELECT pg_temp.assert_true(editorial.read_visitor_draft_result(:'dr',:'secret')#>>'{result,candidates,0,value}'='10','own result');
SELECT '{"kind":"new_service","proposals":[{"field":"name","value":"School"},{"field":"hours","value":"10"}]}' AS form,
 jsonb_build_object('evidence_id',:'ev','fields',jsonb_build_array('hours')) AS chosen \gset
SELECT pg_temp.expect_error(format('SELECT editorial.submit_visitor_draft(%L,%L,1,%L,%L,%L)',:'dr',:'secret',:'subkey',:'form',jsonb_build_object('evidence_id',gen_random_uuid())),'22023','invalid_visitor_binding');
SELECT pg_temp.assert_true(editorial.submit_visitor_draft(:'dr',:'secret',1,:'subkey',:'form',:'chosen')->>'status'='stored','store and attach');
SELECT pg_temp.assert_true(editorial.submit_visitor_draft(:'dr',:'secret',1,:'subkey',:'form',:'chosen')->>'status'='stored','replay after commit outcome');
SELECT pg_temp.expect_error(format('SELECT editorial.read_visitor_draft_result(%L,%L)',:'dr',:'secret'),'P0002');
RESET SESSION AUTHORIZATION;
SELECT contribution_id AS cid FROM editorial.visitor_drafts WHERE id=:'dr' \gset
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT pg_temp.assert_true(editorial.read_contribution(:'cid')#>>'{visitor_citations,0,quote}'='10' AND editorial.read_contribution(:'cid')#>>'{visitor_citations,0,source}'='flyer','chosen suggestion and attribution retained');
SELECT pg_temp.assert_true(editorial.read_contribution(:'cid')#>>'{visitor_evidence,evidence_id}'=:'ev','visible on submitted contribution');
SELECT pg_temp.assert_true(convert_from(decode(editorial.read_visitor_evidence(:'cid',:'ev')->>'original_base64','base64'),'UTF8')='private flyer','retained proof');
SAVEPOINT before_closure;
SELECT editorial.claim(:'cid');
SELECT editorial.close_contribution(:'cid','rejected','outdated');
SELECT pg_temp.expect_error(format('SELECT editorial.read_visitor_evidence(%L,%L)',:'cid',:'ev'),'P0002');
ROLLBACK TO SAVEPOINT before_closure;
RESET SESSION AUTHORIZATION;
UPDATE editorial.visitor_drafts SET submitted_at=clock_timestamp()-interval '90 days' WHERE id=:'dr';
SET LOCAL SESSION AUTHORIZATION egi_m1_editor;
SELECT pg_temp.expect_error(format('SELECT editorial.read_visitor_evidence(%L,%L)',:'cid',:'ev'),'P0002');
RESET SESSION AUTHORIZATION;
SET LOCAL SESSION AUTHORIZATION egi_m1_intake;
SELECT editorial.stage_visitor_draft(repeat('b',64),gen_random_uuid(),'{"text":"private text"}',NULL,NULL)->>'draft_id' AS abandoned \gset
SELECT pg_temp.assert_true(editorial.request_visitor_draft_analysis(:'abandoned',repeat('b',64),1,gen_random_uuid())->>'status'='ineligible','private text not dispatched');
RESET SESSION AUTHORIZATION;
UPDATE editorial.visitor_drafts SET expires_at=clock_timestamp() WHERE id=:'abandoned';
SET LOCAL SESSION AUTHORIZATION egi_m1_retention;
SELECT editorial.purge_expired_contributions();
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM editorial.visitor_evidence WHERE id=:'ev') AND NOT EXISTS(SELECT FROM editorial.visitor_drafts WHERE id=:'abandoned'),'two retention domains purged');
ROLLBACK;
