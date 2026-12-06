-- EGI-168. Independent service identities and edition-cited intervals with conflicting labels.
BEGIN;
\ir helpers.sql
\ir fixtures.sql
CREATE ROLE egi_probe62 LOGIN IN ROLE egi_editorial;
SELECT access.create_person('offer62','Offering editor','admin',repeat('c',64),NULL) AS acct \gset
SET LOCAL SESSION AUTHORIZATION egi_probe62;
SELECT access.accept_invitation(repeat('c',64),'oidc',NULL,'issuer','offer62',NULL);
SELECT access.open_session(:'acct',repeat('d',64),'oidc',true);
SELECT access.verify_session(repeat('d',64));
DO $$
DECLARE src uuid; ws uuid; edition jsonb; eid uuid; ix uuid; loc uuid; citation uuid; first_rev uuid; first_id uuid;
 lrev uuid; site uuid; other uuid; other_rev uuid; scoped uuid; restore uuid; merged uuid; split uuid; cycle uuid;
 payload jsonb; facts jsonb:='[]'; schedules jsonb:='[]'; rows jsonb; label text; activity text; weekday int; interval_id uuid;
 html jsonb; territory uuid; vocabulary uuid; vocabulary_rev uuid; axis uuid; tr uuid; term uuid; release uuid; adoption uuid;
 passages text[]:=ARRAY['Pre-A1 Mar Gio 18-20','Base Mar Gio 18-20','A1 Lun Mer 18-20','Segreteria giovedì 15-17','Organizzazione citata'];
 bytes bytea; selection jsonb; scoped_body jsonb;
BEGIN
 src:=(editorial.register_community_source('{"name":"School evidence fixture","source_kind":"directory"}',gen_random_uuid())->>'source_id')::uuid;
 ws:=(preparation.create_workspace(src,'School evidence',gen_random_uuid())->>'id')::uuid;
 bytes:=convert_to(jsonb_build_object('passages',passages)::text,'UTF8');
 edition:=preparation.register_edition(ws,gen_random_uuid(),jsonb_build_object('scope','{}'::jsonb,'members',jsonb_build_array(jsonb_build_object(
  'key','school','encoding','UTF8','format','json','sha256',encode(sha256(bytes),'hex')))),ARRAY[bytes],
  jsonb_build_array(jsonb_build_object('parser_version','fixture','settings','{}'::jsonb,'records',jsonb_build_array(
   jsonb_build_object('start',0,'end',octet_length(bytes),'path','[]'::jsonb)))));
 eid:=(edition->>'edition_id')::uuid; ix:=(edition#>>'{members,0,index_id}')::uuid;
 src:=(editorial.register_community_source('{"name":"Independent HTML source","source_kind":"directory"}',gen_random_uuid())->>'source_id')::uuid;
 ws:=(preparation.create_workspace(src,'Page evidence',gen_random_uuid())->>'id')::uuid;
 bytes:=convert_to(jsonb_build_object('passage',passages[2])::text,'UTF8');
 html:=preparation.register_edition(ws,gen_random_uuid(),jsonb_build_object('scope','{}'::jsonb,'members',jsonb_build_array(jsonb_build_object(
  'key','page','encoding','UTF8','format','json','sha256',encode(sha256(bytes),'hex')))),ARRAY[bytes],
  jsonb_build_array(jsonb_build_object('parser_version','fixture','settings','{}'::jsonb,'records',jsonb_build_array(
   jsonb_build_object('start',0,'end',octet_length(bytes),'path','[]'::jsonb)))));
 territory:=pg_temp.save('territory','{"code":"lazio-62","name":"Lazio","timezone_name":"Europe/Rome"}');PERFORM pg_temp.publish(territory);
 SELECT entity_id INTO territory FROM governance.entity_revisions WHERE revision_id=territory;
 vocabulary_rev:=pg_temp.save('taxonomy_vocabulary','{"code":"education-62","name":"Offerings"}');PERFORM pg_temp.publish(vocabulary_rev);
 SELECT entity_id INTO vocabulary FROM governance.entity_revisions WHERE revision_id=vocabulary_rev;
 axis:=governance.create_taxonomy_axis(vocabulary,'offer');
 tr:=pg_temp.save('taxonomy_term',jsonb_build_object('name','Learning','vocabulary_id',vocabulary,'axis_id',axis,'code','learning'));PERFORM pg_temp.publish(tr);
 SELECT entity_id INTO term FROM governance.entity_revisions WHERE revision_id=tr;
 release:=governance.freeze_taxonomy_release(vocabulary_rev,'v1',jsonb_build_array(jsonb_build_object('axis_id',axis,'label','Offer')),
  jsonb_build_array(jsonb_build_object('term_id',term,'revision_id',tr)),'[]','Test taxonomy');
 adoption:=governance.adopt_taxonomy_release(territory,release,'2026-01-01',NULL,'Test adoption');
 lrev:=pg_temp.save('location','{"name":"Via del Pioppeto 13","location_kind":"site","coordinate_state":"unknown"}');
 PERFORM pg_temp.publish(lrev);
 SELECT entity_id INTO site FROM governance.entity_revisions WHERE revision_id=lrev;
 payload:=jsonb_build_object('name','First school','description','Learning','delivery_mode','in_person','place',jsonb_build_object('location_id',site));
 first_rev:=pg_temp.save('service',payload);
 other_rev:=pg_temp.save('service',payload||'{"name":"Other operator"}');
 PERFORM pg_temp.publish(first_rev); PERFORM pg_temp.publish(other_rev);
 SELECT entity_id INTO first_id FROM governance.entity_revisions WHERE revision_id=first_rev;
 SELECT entity_id INTO other FROM governance.entity_revisions WHERE revision_id=other_rev;
 FOR n IN 1..5 LOOP
  selection:=preparation.resolve_edition_fact(eid,ix,0,jsonb_build_object('path',jsonb_build_array('passages',n-1)));
  IF n=2 THEN
   selection:=preparation.resolve_edition_fact((html->>'edition_id')::uuid,(html#>>'{members,0,index_id}')::uuid,0,'{"path":["passage"]}');
  END IF;
  loc:=(selection->>'locator_id')::uuid;
  citation:=editorial.disclose_offering_citation(first_id,loc,0,length(passages[n]),n<>5,'Fixture disclosure of selected attribution and permitted passage');
  IF n=1 THEN
   facts:=facts||jsonb_build_object('fact_id',gen_random_uuid(),'kind','contextual_category','label','Learning',
    'binding','reviewed_interpretation','relation','contextual','adoption_id',adoption,'term_id',term,'citation_id',citation);
  END IF;
  IF n=5 THEN
   facts:=facts||jsonb_build_object('fact_id',gen_random_uuid(),'kind','organization_mention','label','Organization A',
    'binding','unknown_role','relation','supporting','citation_id',citation);
  ELSE
   label:=(ARRAY['Pre-A1','Base','A1','Segreteria'])[n]; activity:=CASE WHEN n=4 THEN 'office' ELSE 'course' END;
   rows:='[]';
   FOREACH weekday IN ARRAY CASE WHEN n IN (1,2) THEN ARRAY[2,4] WHEN n=3 THEN ARRAY[1,3] ELSE ARRAY[4] END LOOP
    interval_id:=gen_random_uuid();
    rows:=rows||jsonb_build_object('weekday',weekday,'state','intervals','intervals',jsonb_build_array(jsonb_build_object(
     'component_id',interval_id,'opens',CASE WHEN n=4 THEN '15:00' ELSE '18:00' END,'closes',CASE WHEN n=4 THEN '17:00' ELSE '20:00' END)));
    facts:=facts||jsonb_build_object('fact_id',gen_random_uuid(),'kind','interval','label',label,'binding',activity,
     'relation',CASE WHEN n=2 THEN 'contradicting' ELSE 'supporting' END,'interval_id',interval_id,'citation_id',citation);
   END LOOP;
   schedules:=schedules||jsonb_build_object('scope',CASE WHEN n=4 THEN 'intake' ELSE 'service' END,'timezone','Europe/Rome','days',rows);
  END IF;
 END LOOP;
 scoped:=pg_temp.save('service',payload||jsonb_build_object('schedules',schedules,'offering_facts',facts,
  'territories',jsonb_build_array(territory),'classifications',jsonb_build_array(jsonb_build_object('adoption_id',adoption,'term_id',term))),first_id,first_rev,first_rev);
 scoped_body:=editorial.revision_body(scoped);
 PERFORM pg_temp.assert_true(jsonb_array_length(scoped_body->'offering_facts')=9 AND jsonb_array_length(scoped_body->'schedules')=4,'each interval keeps source binding');
 PERFORM pg_temp.assert_true(NOT editorial.revision_body(other_rev) ? 'offering_facts','same site different service');
 restore:=governance.restore_revision(scoped,scoped,first_rev,'Restore scoped evidence');
 PERFORM pg_temp.assert_true(editorial.revision_body(restore)=scoped_body,'restore exact associations');
 PERFORM pg_temp.publish(restore,first_rev);
 merged:=pg_temp.save('service',editorial.revision_body(other_rev)||jsonb_build_object('offering_matches',jsonb_build_array(
  jsonb_build_object('other_service',first_id,'decision','merge_into','reason','Moderator resolved match'))),other,other_rev,other_rev);
 PERFORM pg_temp.publish(merged,other_rev);
 cycle:=pg_temp.save('service',scoped_body||jsonb_build_object('offering_matches',jsonb_build_array(
  jsonb_build_object('other_service',other,'decision','merge_into','reason','Would form a cycle'))),first_id,restore,restore);
 PERFORM pg_temp.expect_error(format('SELECT pg_temp.publish(%L,%L)',cycle,restore),'23514','offering_redirect_cycle');
 PERFORM set_config('egi.test_merged',merged::text,true);
 split:=governance.restore_revision(other_rev,merged,merged,'Reopen identity as independently accessible');
 PERFORM pg_temp.publish(split,merged);
 PERFORM set_config('egi.test_other',other::text,true);
 PERFORM set_config('egi.test_scoped',scoped::text,true);
 PERFORM set_config('egi.test_edition',eid::text,true);
END $$;
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(governance.offering_destination(current_setting('egi.test_other')::uuid)=current_setting('egi.test_other')::uuid
 AND EXISTS(SELECT FROM data.offering_matches WHERE revision_id=current_setting('egi.test_merged')::uuid),'identity restored, historical redirect retained');
SELECT pg_temp.assert_true((SELECT count(*)=7 FROM data.offering_facts f JOIN data.schedule_intervals i
 ON (i.revision_id,i.component_id)=(f.revision_id,f.interval_id)
 WHERE f.revision_id=current_setting('egi.test_scoped')::uuid AND
 ((f.label IN ('Pre-A1','Base') AND i.iso_weekday IN (2,4)) OR (f.label='A1' AND i.iso_weekday IN (1,3)) OR
  (f.binding='office' AND i.iso_weekday=4 AND i.opens_at='15:00'))),'labels stay attached to exact source intervals');
DELETE FROM preparation.editions WHERE id=current_setting('egi.test_edition')::uuid;
SELECT pg_temp.assert_true((SELECT count(*)=4 AND count(excerpt)=4 FROM editorial.offering_citations WHERE excerpt IS NOT NULL)
 AND (SELECT count(DISTINCT source_id)=2 FROM editorial.offering_citations)
 AND EXISTS(SELECT FROM editorial.offering_citations WHERE excerpt IS NULL),'independent disclosure survives private expiry');
ROLLBACK;
