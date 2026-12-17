-- Synthetic committed setup, only for the owned preview test runner.
BEGIN;
\ir helpers.sql
\ir fixtures.sql
DO $$ DECLARE
 pid uuid:='99000000-0000-0000-0000-000000000001'; foreign_pid uuid:='99000000-0000-0000-0000-000000000002';
 archive_pid uuid:='99000000-0000-0000-0000-000000000003';
 placed uuid; shared uuid; remote uuid; missing uuid; foreign_service uuid; site uuid; site_revision uuid; service_revision uuid;
 revisions uuid[]; services uuid[]; keys text[]:=ARRAY['preview-placed','preview-shared','preview-remote','preview-missing','preview-foreign'];
 i integer; item uuid; remote_item uuid; ctx jsonb; old_ctx jsonb; public_ctx jsonb; old_public jsonb;
 value jsonb; detail jsonb; counter_before jsonb; union_attempt jsonb; child uuid; body jsonb; expected bigint;
BEGIN
 site_revision:=pg_temp.save('location','{"location_kind":"address","latitude":41.9,"longitude":12.5,"coordinate_state":"known","addresses":[{"formatted":"Via prova 1"}]}');
 SELECT entity_id INTO site FROM data.location_revisions WHERE revision_id=site_revision;
 FOR i IN 1..5 LOOP
  body:=jsonb_build_object('name','Published baseline '||i,'description','Source-backed service description','operational_status','active','delivery_mode',CASE WHEN i=3 THEN 'telephone' ELSE 'in_person' END);
  IF i IN (1,2) THEN body:=body||jsonb_build_object('place',jsonb_build_object('location_id',site)); END IF;
  IF i=3 THEN body:=body||'{"contacts":[{"channel_type":"whatsapp","value":"+390612345678","is_public":true}]}'::jsonb; END IF;
  service_revision:=pg_temp.save('service',body);
  SELECT entity_id INTO placed FROM data.service_revisions WHERE revision_id=service_revision;
  revisions:=array_append(revisions,service_revision);services:=array_append(services,placed);
  INSERT INTO editorial.catalogue_cards VALUES(keys[i],placed,'57000000-0000-0000-0000-000000000001','working',
   jsonb_build_object('id',keys[i],'name','Trial source '||i,'place',jsonb_build_object('address','Via prova '||i),
    'r2_detail',jsonb_build_object('description','Owned field '||i,'contacts','[]'::jsonb,'conditions','[]'::jsonb,'costs','[]'::jsonb,'schedules','[]'::jsonb,'prestations','[]'::jsonb),
    'private_note','never-in-map-detail'),
   jsonb_build_object('id',keys[i],'name','Trial source '||i,'address','Via prova '||i,'status','active','category',jsonb_build_object('code','salute','label','Salute'),'contract','{}'::jsonb));
  INSERT INTO editorial.catalogue_versions VALUES(keys[i],0,service_revision,'{}',gen_random_uuid(),'fixture',DEFAULT);
 END LOOP;
 INSERT INTO editorial.catalogue_archives VALUES
 ('metadata','fixture','{"categories":[{"code":"salute","label":"Salute"}],"concepts":[]}',DEFAULT),
 ('preview-run','fixture','{}',DEFAULT),('preview-archive','fixture','{"document":{"rows":[]}}',DEFAULT);
 PERFORM editorial.register_preparation(pid,'Trial library','cm_catalogue','preview-main',NULL,NULL,'{"compatibility":{"schema":"fixture"}}',gen_random_uuid());
 PERFORM editorial.register_preparation(foreign_pid,'Other library','cm_catalogue','preview-other',NULL,NULL,'{"compatibility":{"schema":"fixture"}}',gen_random_uuid());
 FOR i IN 1..4 LOOP
  item:=('99100000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid;
  PERFORM editorial.register_preparation_member(pid,item,keys[i],i,gen_random_uuid());
  IF i=3 THEN remote_item:=item; END IF;
 END LOOP;
 PERFORM editorial.register_preparation_member(foreign_pid,'99100000-0000-0000-0000-000000000005',keys[5],1,gen_random_uuid());
 PERFORM editorial.register_preparation(archive_pid,'Read only','recovered_archive','preview-archive','preview-archive','fixture','{}',gen_random_uuid());
 INSERT INTO editorial.catalogue_findings VALUES
 ('preview-run','selected','first',keys[1],'{"options":[{}],"decision":{"action":"pending"}}'),
 ('preview-run','selected','second',keys[1],'{"options":[{}],"decision":{"action":"pending"}}'),
 ('preview-run','historical','third',keys[2],'{"options":[{}],"decision":{"action":"pending"}}');
 PERFORM editorial.activate_preparation_run(pid,'preview-run','selected',5,gen_random_uuid());
END $$;
CREATE ROLE egi_lane_b_preview_reader NOLOGIN;
GRANT egi_writer TO egi_lane_b_preview_reader;
INSERT INTO governance.actors(actor_id,database_role,display_name) VALUES('10000000-0000-0000-0000-000000000093','egi_lane_b_preview_reader','Catalogue reader');
SELECT editorial.set_preparation_grants('99000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000093',ARRAY['read'],6,gen_random_uuid());
COMMIT;
