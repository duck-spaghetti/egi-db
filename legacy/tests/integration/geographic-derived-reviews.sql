-- Synthetic journal/decision contract. Requires the real library provider 100.
BEGIN;
\ir ../contract/helpers.sql
\ir ../contract/fixtures.sql
CREATE ROLE egi_probe90 LOGIN IN ROLE egi_editorial;
SELECT access.bootstrap_admin('geo90','Geographic editor',repeat('c',64)) AS admin_account \gset
CREATE TEMP TABLE geographic_fixture(context jsonb,service uuid,location uuid,heads jsonb,review uuid,observation uuid);
GRANT SELECT,UPDATE ON geographic_fixture TO egi_probe90;
DO $$
DECLARE revision uuid; loc uuid; service uuid; sr uuid; admin uuid;
BEGIN
 revision:=pg_temp.save('location','{"location_kind":"address","coordinate_state":"known","latitude":41.9,"longitude":12.5,"addresses":[{"formatted":"Via Esempio 12, Roma","line1":"Via Esempio 12","locality":"Roma","country_code":"IT"}]}');
 SELECT entity_id INTO loc FROM data.location_revisions WHERE revision_id=revision;
 sr:=pg_temp.save('service',jsonb_build_object('name','Geographic fixture','delivery_mode','in_person','place',jsonb_build_object('location_id',loc)));
 SELECT entity_id INTO service FROM data.service_revisions WHERE revision_id=sr;
 INSERT INTO editorial.catalogue_cards VALUES('geo-card',service,'57000000-0000-0000-0000-000000000001','working','{"id":"geo-card"}','{}');
 INSERT INTO editorial.catalogue_versions VALUES('geo-card',0,sr,'{}',gen_random_uuid(),'fixture',DEFAULT);
 PERFORM editorial.register_preparation('90000000-0000-0000-0000-000000000090','Geography','cm_catalogue','geo90',NULL,NULL,'{}',gen_random_uuid());
 PERFORM editorial.register_preparation_member('90000000-0000-0000-0000-000000000090','92000000-0000-0000-0000-000000000090','geo-card',1,gen_random_uuid());
 SELECT actor_id INTO admin FROM access.accounts WHERE login_name='geo90';
 PERFORM editorial.set_preparation_grants('90000000-0000-0000-0000-000000000090',admin,ARRAY['read','edit'],2,gen_random_uuid());
 INSERT INTO geographic_fixture VALUES(jsonb_build_object('preparation_id','90000000-0000-0000-0000-000000000090',
 'item_id','92000000-0000-0000-0000-000000000090','item_version_id',sr,'mode','reexamine'),service,loc,editorial.geographic_heads(service,loc),NULL,NULL);
END $$;
-- Two actual parent preparations produce a private union through B's own APIs.
DO $$ DECLARE admin uuid; revision uuid; service uuid;
BEGIN
 SELECT actor_id INTO admin FROM access.accounts WHERE login_name='geo90';
 UPDATE editorial.catalogue_cards SET original=original||'{"name":"Geographic fixture","place":{"address":"Via Esempio 12, Roma"}}',summary='{"name":"Geographic fixture"}' WHERE source_key='geo-card';
 UPDATE editorial.preparation_library SET metadata='{"compatibility":{"schema":"fixture","territory":"Roma"}}'
  WHERE preparation_id='90000000-0000-0000-0000-000000000090';
 PERFORM editorial.set_preparation_grants('90000000-0000-0000-0000-000000000090',admin,ARRAY['read','edit','merge'],3,gen_random_uuid());
 revision:=pg_temp.save('service','{"name":"Second parent service","delivery_mode":"telephone"}');
 SELECT entity_id INTO service FROM data.service_revisions WHERE revision_id=revision;
 INSERT INTO editorial.catalogue_cards VALUES('geo-other',service,'57000000-0000-0000-0000-000000000001','working','{"id":"geo-other","name":"Second parent service"}','{"name":"Second parent service"}');
 INSERT INTO editorial.catalogue_versions VALUES('geo-other',0,revision,'{}',gen_random_uuid(),'fixture',DEFAULT);
 PERFORM editorial.register_preparation('90000000-0000-0000-0000-000000000091','Second geography parent','cm_catalogue','geo91',NULL,NULL,
  '{"compatibility":{"schema":"fixture","territory":"Roma"}}',gen_random_uuid());
 PERFORM editorial.register_preparation_member('90000000-0000-0000-0000-000000000091','92000000-0000-0000-0000-000000000091','geo-other',1,gen_random_uuid());
 PERFORM editorial.set_preparation_grants('90000000-0000-0000-0000-000000000091',admin,ARRAY['read','edit','merge'],2,gen_random_uuid());
END $$;
CREATE FUNCTION pg_temp.fail_geographic_application() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF current_setting('egi.test.fail_geo_application',true)='on' THEN
  RAISE EXCEPTION USING ERRCODE='P0001',MESSAGE='fixture_application_failure'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER geographic_fixture_failure BEFORE INSERT ON editorial.geographic_applications
 FOR EACH ROW EXECUTE FUNCTION pg_temp.fail_geographic_application();
SET LOCAL SESSION AUTHORIZATION egi_probe90;
SELECT access.accept_invitation(repeat('c',64),'oidc',NULL,'issuer','geo90',NULL);
SELECT access.open_session(:'admin_account',repeat('d',64),'oidc',true);
SELECT access.verify_session(repeat('d',64));
DO $$
DECLARE prepared jsonb; confirmed jsonb; pid uuid; item uuid; version uuid; resolved jsonb; context jsonb;
 r jsonb; choice jsonb; saved jsonb; receipt uuid:=gen_random_uuid(); heads jsonb; after_choice jsonb;
 f geographic_fixture; other_item uuid; other_version uuid; root_before jsonb; address uuid; verification uuid; civic jsonb;
BEGIN
 SELECT * INTO f FROM geographic_fixture;
 SELECT component_id INTO address FROM data.addresses WHERE revision_id=(f.heads->>'location_work')::uuid;
 verification:=editorial.verify_position((f.heads->>'location_work')::uuid,address,'civic','site visit','Explicit parent civic fixture');
 civic:=editorial.geographic_civic_evidence('90000000-0000-0000-0000-000000000090',
  '92000000-0000-0000-0000-000000000090','IT','Roma','Via Esempio 12');
 PERFORM pg_temp.assert_true(civic->>'status'='verified' AND civic#>>'{evidence,0,verification_id}'=verification::text,
  'registry lookup retains the actual immutable verification reference');
 prepared:=editorial.prepare_preparation_union('[
 {"preparation_id":"90000000-0000-0000-0000-000000000090","expected_metadata_revision":4},
 {"preparation_id":"90000000-0000-0000-0000-000000000091","expected_metadata_revision":3}]','Private geography C',gen_random_uuid());
 confirmed:=editorial.confirm_preparation_union((prepared->>'attempt_id')::uuid,prepared->>'digest',gen_random_uuid());
 pid:=(confirmed->>'preparation_id')::uuid;
 SELECT (value->>'item_id')::uuid,(value->>'item_version_id')::uuid INTO item,version
  FROM jsonb_array_elements(editorial.list_preparation_items(pid)->'items') WHERE value->>'name'='Geographic fixture';
 IF item IS NULL THEN RAISE EXCEPTION 'fixture private item missing'; END IF;
 SELECT (value->>'item_id')::uuid,(value->>'item_version_id')::uuid INTO other_item,other_version
  FROM jsonb_array_elements(editorial.list_preparation_items(pid)->'items') WHERE value->>'name'='Second parent service';
 resolved:=editorial.resolve_preparation_item(pid,item,version,'edit');
 PERFORM pg_temp.assert_true(resolved->>'source_key' IS NULL AND resolved->'canonical_write_allowed'='false','private ownership is not parent source key');
 PERFORM pg_temp.assert_true(editorial.read_item_geography(pid,item)#>>'{geography,state}'='to_verify','inherited point is not adopted');
 context:=jsonb_build_object('preparation_id',pid,'item_id',item,'item_version_id',version,'mode','reexamine');
 heads:=jsonb_build_object('item_version_id',version);
 r:=editorial.start_geographic_review(context,NULL,NULL,heads,'{"literal":"Via Esempio 12, Roma","normalized":{}}',
  '{"providers":["fixture"],"policy_version":"private/1"}',gen_random_uuid());
 choice:='{"action":"manual","scope":"single","note":"Private C approximate point, verification intent only","verify":true,"verification_precision":"approximate","point":{"latitude":41.95,"longitude":12.55},"precision":"civic_estimate","method":"explicit manual pin","useful":true,"directions":"Look for the signed entrance"}';
 saved:=editorial.decide_geographic_review((r->>'review_id')::uuid,heads,'[]',choice,receipt);
 PERFORM pg_temp.assert_true(saved->>'service_revision_id' IS NULL AND saved->>'verification_id' IS NULL,'private choice is neither canonical nor civic verification');
 PERFORM pg_temp.assert_true(saved#>>'{application,output_version_id}'<>version::text,'private version advances');
 PERFORM pg_temp.assert_true(editorial.decide_geographic_review((r->>'review_id')::uuid,heads,'[]',choice,receipt)=saved,'private decision retry exact');
 after_choice:=editorial.read_item_geography(pid,item);
 PERFORM pg_temp.assert_true(after_choice#>>'{geography,state}'='accepted_approximate' AND
  after_choice#>>'{geography,banner}'='approssimazione al civico','private point and banner projected');
 PERFORM pg_temp.assert_true((editorial.resolve_preparation_item(pid,other_item,other_version,'read')->>'item_version_id')::uuid=other_version,
  'other private item unchanged');
 SELECT * INTO f FROM geographic_fixture;
 PERFORM pg_temp.assert_true(editorial.read_item_geography('90000000-0000-0000-0000-000000000090',
  '92000000-0000-0000-0000-000000000090')#>>'{geography,latitude}'='41.9','parent point unchanged');
 -- A stale private version cannot be reused for a second choice.
 BEGIN
  PERFORM editorial.start_geographic_review(context,NULL,NULL,heads,'{"literal":"Via Esempio 12, Roma","normalized":{}}',
   '{"providers":["fixture"],"policy_version":"private/1"}',gen_random_uuid());
  RAISE EXCEPTION 'expected private version conflict';
 EXCEPTION WHEN serialization_failure THEN
  PERFORM pg_temp.assert_true(SQLERRM='preparation_item_version_conflict','private version CAS');
 END;
 -- A forged canonical target is rejected even when the actor can read its origin.
 context:=jsonb_set(context,'{item_version_id}',to_jsonb(saved#>>'{application,output_version_id}'));
 heads:=jsonb_build_object('item_version_id',saved#>>'{application,output_version_id}');
 BEGIN
  PERFORM editorial.start_geographic_review(context,f.service,f.location,heads,'{"literal":"Via Esempio 12, Roma","normalized":{}}',
   '{"providers":["fixture"],"policy_version":"private/1"}',gen_random_uuid());
  RAISE EXCEPTION 'expected canonical target rejection';
 EXCEPTION WHEN insufficient_privilege THEN
  PERFORM pg_temp.assert_true(SQLERRM='derived_canonical_write_forbidden','no parent identity substitution');
 END;
 -- Fail after B has staged its version, at A's final application receipt insert.
 r:=editorial.start_geographic_review(context,NULL,NULL,heads,'{"literal":"Via Esempio 12, Roma","normalized":{}}',
  '{"providers":["fixture"],"policy_version":"private/1"}',gen_random_uuid());
 PERFORM set_config('egi.test.fail_geo_application','on',true);
 BEGIN
  PERFORM editorial.decide_geographic_review((r->>'review_id')::uuid,heads,'[]',choice,gen_random_uuid());
  RAISE EXCEPTION 'expected application failure';
 EXCEPTION WHEN raise_exception THEN
  PERFORM pg_temp.assert_true(SQLERRM='fixture_application_failure','injected final application failure');
 END;
 PERFORM set_config('egi.test.fail_geo_application','off',true);
 PERFORM pg_temp.assert_true(editorial.read_geographic_review((r->>'review_id')::uuid)->>'decision' IS NULL,'decision rolls back with B writer');
 PERFORM pg_temp.assert_true(editorial.resolve_preparation_item(pid,item,(saved#>>'{application,output_version_id}')::uuid,'read')->>'item_version_id'=
  saved#>>'{application,output_version_id}','B version and head roll back with A receipt');
 PERFORM pg_temp.assert_true((editorial.list_geographic_reviews(pid,item,0,1)->>'total')::int=2 AND
  jsonb_array_length(editorial.list_geographic_reviews(pid,item,0,1)->'items')=1,'history summaries preserve total and page boundary');

END $$;
SELECT pg_temp.expect_error('SELECT editorial.write_preparation_geography(NULL,NULL,NULL,NULL,NULL)','42501');
SELECT pg_temp.expect_error('SELECT * FROM editorial.geographic_applications','42501');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM editorial.civic_positions),'private verification intent adds no civic registry entry');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM governance.publications),'private choice never publishes');
SELECT pg_temp.assert_true((SELECT count(*)=2 FROM data.service_revisions),'no canonical service revision created');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM data.location_revisions),'no canonical location revision created');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM editorial.geographic_decisions),'failed staged decision not retained as committed');
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM editorial.geographic_applications),'failed application leaves no receipt');
SELECT pg_temp.expect_error('UPDATE editorial.geographic_applications SET receipt=receipt','55000');
ROLLBACK;
