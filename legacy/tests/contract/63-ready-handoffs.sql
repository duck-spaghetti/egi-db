-- EGI-169. Pin concurrent issues, selection, permission, reopening and exact receipts.
BEGIN;
\ir helpers.sql
\ir fixtures.sql
CREATE ROLE egi_probe63 LOGIN IN ROLE egi_editorial;
SELECT access.create_person('mod63','Moderator','moderator',repeat('3',64),NULL) AS acct \gset
SELECT access.create_person('admin63','Admin','admin',repeat('4',64),NULL) AS admin_acct \gset
SET LOCAL SESSION AUTHORIZATION egi_probe63;
SELECT access.accept_invitation(repeat('3',64),'oidc',NULL,'issuer','mod63',NULL);
SELECT access.open_session(:'acct',repeat('5',64),'oidc',false);
SELECT access.accept_invitation(repeat('4',64),'oidc',NULL,'issuer','admin63',NULL);
SELECT access.open_session(:'admin_acct',repeat('6',64),'oidc',true);
SELECT access.verify_session(repeat('5',64));
DO $$
DECLARE src uuid; ws uuid; eid uuid; rid uuid; h uuid; v uuid; earlier uuid; locator jsonb;
 published uuid; rev uuid; service uuid; key uuid; receipt jsonb; reopened jsonb; body jsonb;
BEGIN
 src:=(editorial.register_community_source('{"name":"Readiness fixture","source_kind":"directory"}',gen_random_uuid())->>'source_id')::uuid;
 ws:=(preparation.create_workspace(src,'Review',gen_random_uuid())->>'id')::uuid;
 eid:=(preparation.register_edition(ws,gen_random_uuid(),jsonb_build_object('scope','{}'::jsonb,'members',jsonb_build_array(jsonb_build_object(
  'key','test','encoding','UTF8','format','csv','sha256',encode(sha256(convert_to('offer','UTF8')),'hex')))),ARRAY[convert_to('offer','UTF8')],
  '[{"parser_version":"fixture","settings":{"delimiter":",","header":false},"records":[{"start":0,"end":5}]}]')->>'edition_id')::uuid;
 body:=preparation.read_worksheet(eid,0,1)#>'{rows,0}';
 rid:=(body->>'row_id')::uuid; h:=(body->>'head')::uuid;
 -- A real correction against the original 040 value is immediately visible in both queues, before binding.
 BEGIN
  locator:=preparation.resolve_edition_fact(eid,(body->>'index_id')::uuid,0,'{"column":0}');
  PERFORM preparation.save_worksheet_rows(ws,jsonb_build_array(jsonb_build_object('row_id',rid,'expected_head',h,
   'cells',jsonb_build_object('name',jsonb_build_object('value','Changed','locator_id',locator->>'locator_id','reason','Correction')))),
   gen_random_uuid());
  PERFORM pg_temp.assert_true(preparation.moderation_rows(eid,'conflict',0,10)#>>'{0,cases,0,field}'='name'
   AND preparation.moderation_rows(NULL,'conflict',0,10)#>>'{0,row_id}'=rid::text,'worksheet conflict in both stage queues');
  RAISE EXCEPTION USING ERRCODE='Z0063',MESSAGE='end isolated worksheet branch';
 EXCEPTION WHEN SQLSTATE 'Z0063' THEN NULL; END;
 rev:=pg_temp.save('service','{"name":"Independent service","description":"Advice","delivery_mode":"telephone","contacts":[{"channel_type":"phone","value":"06 000"}]}');
 SELECT entity_id INTO service FROM governance.entity_revisions WHERE revision_id=rev;
 PERFORM pg_temp.publish(rev);
 published:=rev;
 rev:=pg_temp.save('service',editorial.revision_body(rev),service,rev,published);
 v:=preparation.bind_offering_review(eid,rid,h,NULL,service,rev);
 BEGIN
  earlier:=h;
  locator:=preparation.resolve_edition_fact(eid,(body->>'index_id')::uuid,0,'{"column":0}');
  body:=preparation.save_worksheet_rows(ws,jsonb_build_array(jsonb_build_object('row_id',rid,'expected_head',h,'cells',
   jsonb_build_object('name',jsonb_build_object('value','First','reason','Compared','locator_id',locator->>'locator_id')))),gen_random_uuid());
  h:=(body#>>'{rows,0,head}')::uuid;
  v:=preparation.bind_offering_review(eid,rid,h,v,service,rev);
  v:=preparation.decide_moderation_case(eid,rid,h,v,'conflict','name','resolved','Reviewed the selected passage');
  PERFORM pg_temp.assert_true(preparation.moderation_rows(eid,'conflict',0,1)='[]','resolved conflict hidden');
  body:=preparation.save_worksheet_rows(ws,jsonb_build_array(jsonb_build_object('row_id',rid,'expected_head',h,'cells',
   '{"name":{"value":"Second","reason":"A different correction"}}'::jsonb)),gen_random_uuid());
  PERFORM pg_temp.assert_true(preparation.moderation_rows(eid,'conflict',0,1)#>>'{0,cases,0,decision}'='open','changed cell invalidates only its prior conflict decision');
  RAISE EXCEPTION USING ERRCODE='Z0063',MESSAGE='end isolated conflict branch';
 EXCEPTION WHEN SQLSTATE 'Z0063' THEN h:=earlier; END;
 v:=preparation.bind_offering_review(eid,rid,h,(preparation.moderation_selection(ARRAY[rid])#>>'{0,review_version}')::uuid,service,rev);
 v:=preparation.decide_moderation_case(eid,rid,h,v,'geography','address','open',NULL);
 earlier:=v;
 v:=preparation.decide_moderation_case(eid,rid,h,v,'missing','course','open',NULL);
 PERFORM pg_temp.expect_error(format('SELECT preparation.mark_offering_ready(%L,%L,%L,%L,%L,NULL,gen_random_uuid())',eid,rid,h,v,rev),
  '55000','outstanding_moderation');
 PERFORM pg_temp.expect_error(format('SELECT preparation.decide_moderation_case(%L,%L,%L,%L,%L,%L,%L,NULL)',eid,rid,h,earlier,'geography','address','resolved'),
  '40001','review_changed');
 v:=preparation.decide_moderation_case(eid,rid,h,v,'geography','address','resolved','Point verified');
 PERFORM pg_temp.assert_true(preparation.moderation_rows(NULL,'geography',0,5)='[]'
  AND jsonb_array_length(preparation.moderation_rows(eid,'missing',0,5))=1,'independent queues');
 v:=preparation.decide_moderation_case(eid,rid,h,v,'missing','course','accept_gap',NULL);
 key:=gen_random_uuid();
 receipt:=preparation.mark_offering_ready(eid,rid,h,v,rev,'Course still unknown',key);
 PERFORM pg_temp.assert_true(preparation.mark_offering_ready(eid,rid,h,v,rev,'Course still unknown',key)=receipt,'lost ready response has one receipt');
 PERFORM pg_temp.expect_error(format('SELECT pg_temp.save(%L,%L,%L,%L,%L)','service',editorial.revision_body(rev),service,rev,published),'55000','reopen_required');
 PERFORM pg_temp.expect_error('SELECT editorial.list_ready_handoffs(0,5)','42501','admin_required');
 key:=gen_random_uuid();
 reopened:=preparation.reopen_offering(eid,rid,(receipt->>'handoff_id')::uuid,'Review source again',key);
 PERFORM pg_temp.assert_true(preparation.reopen_offering(eid,rid,(receipt->>'handoff_id')::uuid,'Review source again',key)=reopened,'reopen replay');
 PERFORM pg_temp.assert_true((SELECT revision_id=published FROM governance.published_heads WHERE entity_id=service),'reopen preserves prior public head');
 PERFORM set_config('egi.test_ready_handoff',receipt->>'handoff_id',true);
 -- Reopening with a substantive worksheet edit requires a different canonical revision.
 BEGIN
  earlier:=h;
  body:=preparation.save_worksheet_rows(ws,jsonb_build_array(jsonb_build_object('row_id',rid,'expected_head',h,
   'cells','{"name":{"value":"Changed after reopening","reason":"Verification"}}'::jsonb)),gen_random_uuid());
  h:=(body#>>'{rows,0,head}')::uuid;
  v:=preparation.bind_offering_review(eid,rid,h,(reopened->>'review_version')::uuid,service,rev);
  v:=preparation.decide_moderation_case(eid,rid,h,v,'geography','address','resolved','Reviewed');
  v:=preparation.decide_moderation_case(eid,rid,h,v,'missing','course','accept_gap',NULL);
  PERFORM pg_temp.expect_error(format('SELECT preparation.mark_offering_ready(%L,%L,%L,%L,%L,NULL,gen_random_uuid())',eid,rid,h,v,rev),
   '40001','updated_revision_required');
  RAISE EXCEPTION USING ERRCODE='Z0063',MESSAGE='end isolated worksheet branch';
 EXCEPTION WHEN SQLSTATE 'Z0063' THEN h:=earlier; END;
 receipt:=preparation.mark_offering_ready(eid,rid,h,(reopened->>'review_version')::uuid,rev,'Second handoff',gen_random_uuid());
 PERFORM set_config('egi.test_second_ready',receipt->>'handoff_id',true);
 PERFORM set_config('egi.test_ready_edition',eid::text,true);
END $$;
RESET SESSION AUTHORIZATION;
DELETE FROM access.request_actors WHERE transaction_id=pg_current_xact_id();
SET LOCAL SESSION AUTHORIZATION egi_probe63;
SELECT access.verify_session(repeat('6',64));
SELECT pg_temp.assert_true(preparation.moderation_rows(NULL,NULL,0,10)='[]','unshared workspace cases remain private');
SELECT pg_temp.assert_true(EXISTS(SELECT FROM jsonb_array_elements(editorial.list_ready_handoffs(0,5)) h
 WHERE h->>'handoff_id'=current_setting('egi.test_ready_handoff') AND h->>'reopen_reason'='Review source again'
 AND h->'accepted_gaps' @> '[{"code":"missing","field":"course"}]'),'admin sees accepted gaps and reopening notification');
SELECT editorial.reopen_ready_handoff(current_setting('egi.test_second_ready')::uuid,'Superseded');
SELECT editorial.reopen_ready_handoff(current_setting('egi.test_second_ready')::uuid,'Superseded');
RESET SESSION AUTHORIZATION;
ROLLBACK;
