BEGIN;
CREATE FUNCTION pg_temp.fail_second_private_item() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF EXISTS(SELECT FROM editorial.preparation_members m JOIN editorial.preparation_work_versions v USING(item_id)
  WHERE m.preparation_id=(SELECT preparation_id FROM editorial.preparation_members WHERE item_id=NEW.item_id)) THEN
  RAISE EXCEPTION USING ERRCODE='P0001',MESSAGE='injected_last_item_failure'; END IF;
 RETURN NEW;
END $$;
\ir helpers.sql
\ir fixtures.sql
DO $$
DECLARE parent_a uuid:='93000000-0000-0000-0000-000000000001'; parent_b uuid:='93000000-0000-0000-0000-000000000002';
 item_a uuid:='94000000-0000-0000-0000-000000000001'; item_b uuid:='94000000-0000-0000-0000-000000000002';
 rev_a uuid; rev_b uuid; service_a uuid; service_b uuid; parents jsonb; attempt jsonb; confirmed jsonb;
 rollback_attempt jsonb; child uuid; item uuid; other uuid; old uuid; newer uuid; result jsonb; canonical_before jsonb; private_before jsonb;
 -- Other contract fixtures can retain canonical rows in the same disposable database.
 initial_services bigint := (SELECT count(*) FROM data.services);
 initial_versions bigint := (SELECT count(*) FROM editorial.catalogue_versions);
 initial_publications bigint := (SELECT count(*) FROM governance.published_heads);
 geo jsonb; key uuid; snapshot jsonb; failed jsonb;
BEGIN
 rev_a:=pg_temp.save('service','{"name":"Root A","delivery_mode":"telephone"}');
 rev_b:=pg_temp.save('service','{"name":"Root B","delivery_mode":"telephone"}');
 SELECT entity_id INTO service_a FROM data.service_revisions WHERE revision_id=rev_a;
 SELECT entity_id INTO service_b FROM data.service_revisions WHERE revision_id=rev_b;
 INSERT INTO editorial.catalogue_cards VALUES('derive-a',service_a,'57000000-0000-0000-0000-000000000001','working',
  '{"id":"derive-a","name":"Root A","place":{"address":"Via esempio 1"}}','{"name":"Root A"}');
 INSERT INTO editorial.catalogue_cards VALUES('derive-b',service_b,'57000000-0000-0000-0000-000000000001','working',
  '{"id":"derive-b","name":"Root B","place":{"address":"Via esempio 2"}}','{"name":"Root B"}');
 INSERT INTO editorial.catalogue_versions VALUES('derive-a',0,rev_a,'{}',gen_random_uuid(),'fixture',DEFAULT);
 INSERT INTO editorial.catalogue_versions VALUES('derive-b',0,rev_b,'{}',gen_random_uuid(),'fixture',DEFAULT);
 PERFORM editorial.register_preparation(parent_a,'A','cm_catalogue','derive-parent-a',NULL,NULL,
  '{"compatibility":{"profile":"cm-v1","territory":"roma","vocabulary":"fixture"}}',gen_random_uuid());
 PERFORM editorial.register_preparation(parent_b,'B','cm_catalogue','derive-parent-b',NULL,NULL,
  '{"compatibility":{"profile":"cm-v1","territory":"roma","vocabulary":"fixture"}}',gen_random_uuid());
 PERFORM editorial.register_preparation_member(parent_a,item_a,'derive-a',1,gen_random_uuid());
 PERFORM editorial.register_preparation_member(parent_b,item_b,'derive-b',1,gen_random_uuid());
 parents:=jsonb_build_array(jsonb_build_object('preparation_id',parent_a,'expected_metadata_revision',2),
  jsonb_build_object('preparation_id',parent_b,'expected_metadata_revision',2));
 PERFORM pg_temp.expect_error(format('SELECT editorial.prepare_preparation_union(%L::jsonb,%L,gen_random_uuid())',
  jsonb_build_array(parents->0,parents->0),'duplicate'),'22023','duplicate_union_parent');
 UPDATE editorial.preparation_library SET metadata='{"compatibility":{"profile":"other"}}' WHERE preparation_id=parent_b;
 PERFORM pg_temp.expect_error(format('SELECT editorial.prepare_preparation_union(%L::jsonb,%L,gen_random_uuid())',parents,'incompatible'),
  '22023','incompatible_preparation_union');
 UPDATE editorial.preparation_library SET metadata='{"compatibility":{"profile":"cm-v1","territory":"roma","vocabulary":"fixture"}}'
  WHERE preparation_id=parent_b;
 rollback_attempt:=editorial.prepare_preparation_union(parents,'Rollback C',gen_random_uuid());
 EXECUTE 'CREATE TRIGGER injected_last_private_item BEFORE INSERT ON editorial.preparation_work_versions FOR EACH ROW EXECUTE FUNCTION pg_temp.fail_second_private_item()';
 PERFORM pg_temp.expect_error(format('SELECT editorial.confirm_preparation_union(%L::uuid,%L,gen_random_uuid())',
  rollback_attempt->>'attempt_id',rollback_attempt->>'digest'),'P0001','injected_last_item_failure');
 EXECUTE 'DROP TRIGGER injected_last_private_item ON editorial.preparation_work_versions';
 PERFORM pg_temp.assert_true(NOT EXISTS(SELECT FROM editorial.preparation_library
  WHERE preparation_id=(rollback_attempt->>'preparation_id')::uuid),'last item failure rolls back the entire child');
 PERFORM pg_temp.assert_true((SELECT state='prepared' FROM editorial.preparation_derivations
  WHERE attempt_id=(rollback_attempt->>'attempt_id')::uuid),'failed confirmation remains retryable');
 key:=gen_random_uuid(); attempt:=editorial.prepare_preparation_union(parents,'C',key);
 PERFORM pg_temp.assert_true(attempt=editorial.prepare_preparation_union(parents,'C',key),'union exact prepare replay');
 PERFORM pg_temp.expect_error(format('SELECT editorial.prepare_preparation_union(%L::jsonb,%L,%L::uuid)',parents,'Different C',key),
  '40001','union_request_conflict');
 -- Later parent content stays independent: child uses the exact frozen version.
 newer:=pg_temp.save('service','{"name":"Later A","delivery_mode":"telephone"}',service_a,rev_a);
 PERFORM editorial.catalogue_record('derive-a',0,newer,'{"edits":{"name":"Later A"}}',gen_random_uuid(),'later','{}');
 confirmed:=editorial.confirm_preparation_union((attempt->>'attempt_id')::uuid,attempt->>'digest',gen_random_uuid());
 child:=(confirmed->>'preparation_id')::uuid;
 PERFORM pg_temp.assert_true(child NOT IN (parent_a,parent_b),'new preparation identity');
 PERFORM pg_temp.assert_true((SELECT count(*)=2 FROM editorial.preparation_lineage WHERE child_id=child),'both parents retained');
 PERFORM pg_temp.assert_true((SELECT count(*)=2 FROM editorial.preparation_members WHERE preparation_id=child),'no automatic deduplication');
 SELECT item_id INTO STRICT item FROM editorial.preparation_members WHERE preparation_id=child AND canonical_service_id=service_a;
 SELECT item_id INTO STRICT other FROM editorial.preparation_members WHERE preparation_id=child AND canonical_service_id=service_b;
 snapshot:=editorial.read_preparation_item(child,item,NULL);
 PERFORM pg_temp.assert_true(snapshot#>>'{origin,revision_id}'=rev_a::text,'exact original parent version frozen');
 PERFORM pg_temp.assert_true(snapshot#>>'{draft,edits,name}' IS NULL,'later parent edit did not propagate');
 old:=(snapshot->>'item_version_id')::uuid;
 canonical_before:=(SELECT jsonb_agg(to_jsonb(h) ORDER BY entity_id) FROM governance.working_heads h);
 result:=editorial.save_preparation_work(child,item,old,'{"name":"Child edited"}','Da verificare','Explicit child correction',gen_random_uuid());
 old:=(result->>'item_version_id')::uuid;
 PERFORM pg_temp.expect_error(format('SELECT editorial.save_preparation_work(%L,%L,%L,%L,%L,%L,gen_random_uuid())',
  child,item,old,'{"untrusted_geography":{"latitude":1}}','Da verificare','unknown input'),'22023','unknown_cm_work_field');
 PERFORM pg_temp.expect_error(format('SELECT editorial.read_preparation_item(%L,%L,NULL)',parent_a,item),'P0002','preparation_item_not_found');
 PERFORM pg_temp.assert_true(editorial.read_preparation_item(child,item,NULL)#>>'{draft,edits,name}'='Child edited','independent private save');
 PERFORM pg_temp.assert_true((SELECT jsonb_agg(to_jsonb(h) ORDER BY entity_id)=canonical_before FROM governance.working_heads h),'no canonical target mutated');
 BEGIN
  PERFORM editorial.save_preparation_work(child,item,(snapshot->>'item_version_id')::uuid,'{}','Da verificare','stale',gen_random_uuid());
  RAISE EXCEPTION 'accepted stale child';
 EXCEPTION WHEN serialization_failure THEN NULL; END;
 result:=editorial.resolve_preparation_item(child,item,old,'edit');
 PERFORM pg_temp.assert_true(result->>'target_kind'='derived' AND result->'canonical_service_id'='null'
  AND result->'location_id'='null' AND result->'source_key'='null','no inherited canonical permission');
 PERFORM pg_temp.assert_true(result#>>'{geographical_body,address}'='Via esempio 1','own geographic body');
 geo:=jsonb_build_object('schema_version',1,'decision_id',gen_random_uuid(),'review_id',gen_random_uuid(),
  'state','accepted_approximate','latitude',41.9,'longitude',12.5,'precision','civic_estimate','method','fixture manual',
  'directions','Ingresso da confermare sul posto','banner','approssimazione al civico','useful',true,
  'verification_intent',true,'reason','Explicit private geographic choice');
 key:=gen_random_uuid(); result:=editorial.write_preparation_geography(child,item,old,geo,key);
 PERFORM pg_temp.assert_true(result=editorial.write_preparation_geography(child,item,old,geo,key),'staged geography lost-response replay');
 old:=(result->>'item_version_id')::uuid;
 PERFORM pg_temp.assert_true(editorial.read_preparation_item(child,item,NULL)#>>'{draft,geography,banner}'='approssimazione al civico','private geographic selection retained');
 PERFORM pg_temp.assert_true((SELECT jsonb_agg(to_jsonb(h) ORDER BY entity_id)=canonical_before FROM governance.working_heads h),'private geography does not change canonical');
 result:=editorial.save_preparation_work(child,item,old,'{"address":"Via esempio 241/g"}','Da verificare','New private address',gen_random_uuid());
 old:=(result->>'item_version_id')::uuid;
 PERFORM pg_temp.assert_true(NOT (editorial.read_preparation_item(child,item,NULL)->'draft') ? 'geography','changed address invalidates selection');
 snapshot:=editorial.read_preparation_item(child,other,NULL);
 result:=editorial.resolve_preparation_identity(child,item,other,old,(snapshot->>'item_version_id')::uuid,
  'Private duplicate decision; canonical targets still require explicit acceptance',gen_random_uuid());
 PERFORM pg_temp.assert_true(result->'canonical_identity_resolved'='false','different canonical targets never silently merged');
 PERFORM pg_temp.assert_true(editorial.read_preparation_item(child,other,NULL)->>'item_state'='retired','retired copy kept in history');
 snapshot:=editorial.read_preparation_item(child,other,NULL);
 PERFORM pg_temp.expect_error(format('SELECT editorial.resolve_preparation_item(%L,%L,%L,%L)',
  child,other,snapshot->>'item_version_id','edit'),'55000','preparation_item_read_only');
 PERFORM pg_temp.assert_true(editorial.preparation_descriptor(child)#>>'{counts,active_items}'='1','active item count after private deduplication');
 PERFORM pg_temp.assert_true((SELECT count(*)=initial_services+2 FROM data.services),'no canonical service copied');
 PERFORM pg_temp.assert_true((SELECT count(*)=initial_versions+3 FROM editorial.catalogue_versions),'no source versions rewritten by derivation');
 PERFORM pg_temp.assert_true((SELECT count(*)=initial_publications FROM governance.published_heads),'no publication');
 PERFORM pg_temp.assert_true(editorial.read_preparation_item(parent_a,item_a,NULL)#>>'{draft,edits,name}'='Later A','parent work retained');
 attempt:=editorial.prepare_preparation_union(jsonb_build_array(
  jsonb_build_object('preparation_id',parent_a,'expected_metadata_revision',2),
  jsonb_build_object('preparation_id',child,'expected_metadata_revision',1)),'D with overlapping canonical target',gen_random_uuid());
 PERFORM pg_temp.assert_true(editorial.read_preparation_union((attempt->>'attempt_id')::uuid)->>'canonical_conflict_groups'='1',
  'same canonical target exposed in union preview');
 result:=editorial.confirm_preparation_union((attempt->>'attempt_id')::uuid,attempt->>'digest',gen_random_uuid());
 SELECT item_id INTO item FROM editorial.preparation_members WHERE preparation_id=(result->>'preparation_id')::uuid LIMIT 1;
 PERFORM pg_temp.assert_true(editorial.read_preparation_item((result->>'preparation_id')::uuid,item)->>'canonical_conflict'='true',
  'same canonical target remains a visible unresolved conflict');
END $$;
SELECT pg_temp.expect_error('UPDATE editorial.preparation_work_versions SET reason=''rewritten''','55000');
SELECT pg_temp.expect_error('DELETE FROM editorial.preparation_item_origins','55000');
SELECT pg_temp.assert_true(NOT has_function_privilege('egi_writer',
 'editorial.write_preparation_geography(uuid,uuid,uuid,jsonb,uuid)','EXECUTE'),'geographic staging writer private to the trusted journal');
CREATE ROLE egi_lane_b_union_reader NOLOGIN;
GRANT egi_writer TO egi_lane_b_union_reader;
INSERT INTO governance.actors(actor_id,database_role,display_name)
 VALUES('10000000-0000-0000-0000-000000000092','egi_lane_b_union_reader','Scoped union actor');
SELECT editorial.set_preparation_grants('93000000-0000-0000-0000-000000000001',
 '10000000-0000-0000-0000-000000000092',ARRAY['read','merge'],2,gen_random_uuid());
SELECT editorial.set_preparation_grants('93000000-0000-0000-0000-000000000002',
 '10000000-0000-0000-0000-000000000092',ARRAY['read','merge'],2,gen_random_uuid());
SET SESSION AUTHORIZATION egi_lane_b_union_reader;
SELECT pg_temp.expect_error('SELECT editorial.read_preparation_item((SELECT preparation_id FROM jsonb_to_recordset(editorial.list_preparations()->''items'') AS x(preparation_id uuid) LIMIT 1),gen_random_uuid())',
 'P0002');
SELECT set_config('egi.test.union_attempt',editorial.prepare_preparation_union(
 '[{"preparation_id":"93000000-0000-0000-0000-000000000001","expected_metadata_revision":3},
   {"preparation_id":"93000000-0000-0000-0000-000000000002","expected_metadata_revision":3}]',
 'Scoped C',gen_random_uuid())::text,false);
RESET SESSION AUTHORIZATION;
SELECT editorial.set_preparation_grants('93000000-0000-0000-0000-000000000002',
 '10000000-0000-0000-0000-000000000092',ARRAY[]::text[],3,gen_random_uuid());
SET SESSION AUTHORIZATION egi_lane_b_union_reader;
SELECT pg_temp.expect_error(format('SELECT editorial.confirm_preparation_union(%L::uuid,%L,gen_random_uuid())',
 current_setting('egi.test.union_attempt')::jsonb->>'attempt_id',current_setting('egi.test.union_attempt')::jsonb->>'digest'),
 'P0002','preparation_not_found');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM editorial.preparation_library
 WHERE preparation_id=(current_setting('egi.test.union_attempt')::jsonb->>'preparation_id')::uuid),
 'parent revocation leaves no child');
ROLLBACK;
