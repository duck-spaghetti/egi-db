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
 revision:=pg_temp.save('location','{"location_kind":"address","addresses":[{"formatted":"Via Esempio 12, Roma","line1":"Via Esempio 12","locality":"Roma","country_code":"IT"}]}');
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
CREATE FUNCTION pg_temp.geo_heads(service uuid,location uuid) RETURNS jsonb LANGUAGE sql SECURITY DEFINER AS $$ SELECT editorial.geographic_heads(service,location) $$;
CREATE FUNCTION pg_temp.geo_start() RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE f geographic_fixture;
BEGIN
 SELECT * INTO f FROM geographic_fixture;
 RETURN editorial.start_geographic_review(f.context,f.service,f.location,
  editorial.geographic_heads(f.service,f.location),'{"literal":"Via Esempio 12, Roma","normalized":{}}',
  '{"providers":["fixture"],"policy_version":"fixture/1"}',gen_random_uuid());
END $$;
SET LOCAL SESSION AUTHORIZATION egi_probe90;
SELECT access.accept_invitation(repeat('c',64),'oidc',NULL,'issuer','geo90',NULL);
SELECT access.open_session(:'admin_account',repeat('d',64),'oidc',true);
SELECT access.verify_session(repeat('d',64));
DO $$
#variable_conflict use_variable
DECLARE f geographic_fixture; result jsonb; review uuid; observation jsonb; complete jsonb;
 key uuid:=gen_random_uuid(); start_key uuid:=gen_random_uuid(); chosen jsonb; saved jsonb; receipt uuid:=gen_random_uuid();
BEGIN
 SELECT * INTO f FROM geographic_fixture;
 result:=editorial.start_geographic_review(f.context,f.service,f.location,f.heads,
  '{"literal":"Via Esempio 12, Roma","normalized":{"line1":"Via Esempio 12","municipality":"Roma"}}',
  '{"providers":["fixture"],"policy_version":"fixture/1"}',start_key);
 review:=(result->>'review_id')::uuid;
 PERFORM pg_temp.assert_true(editorial.start_geographic_review(f.context,f.service,f.location,f.heads,
  '{"literal":"Via Esempio 12, Roma","normalized":{"line1":"Via Esempio 12","municipality":"Roma"}}',
  '{"providers":["fixture"],"policy_version":"fixture/1"}',start_key)=result,'start retry exact');
 observation:=jsonb_build_object('request_key',key,'provider','fixture','stage','attempt','outcome','started','candidates','[]'::jsonb);
 result:=editorial.record_geographic_observation(review,0,observation);
 PERFORM pg_temp.assert_true(editorial.record_geographic_observation(review,0,observation)=result,'observation retry exact');
 complete:=jsonb_build_object('request_key',gen_random_uuid(),'provider','fixture','stage','complete','outcome','succeeded',
 'candidates',jsonb_build_array(jsonb_build_object('id','one','latitude',41.9,'longitude',12.5,'precision','civic','method','fixture','label','Exact fixture')),'cache','miss');
 result:=editorial.record_geographic_observation(review,0,complete);
 chosen:=jsonb_build_object('action','adopt','scope','single','note','Explicit candidate choice, no civic verification',
  'verify',false,'observation_id',result->>'observation_id','candidate_id','one');
 saved:=editorial.decide_geographic_review(review,f.heads,editorial.site_impact(f.location),chosen,receipt);
 PERFORM pg_temp.assert_true(editorial.decide_geographic_review(review,f.heads,editorial.site_impact(f.location),chosen,receipt)=saved,'decision retry exact');
 PERFORM pg_temp.assert_true(saved->>'verification_id' IS NULL,'adoption is not verification');
 PERFORM pg_temp.assert_true(editorial.read_item_geography('90000000-0000-0000-0000-000000000090',
  '92000000-0000-0000-0000-000000000090')#>>'{geography,state}'='accepted_exact','accepted choice projected independently of verification');
 PERFORM pg_temp.assert_true(jsonb_array_length(editorial.read_geographic_review(review)->'observations')=2,'durable evidence independent of cache');
 UPDATE geographic_fixture SET review=review,observation=(result->>'observation_id')::uuid;
END $$;

DO $$
DECLARE f geographic_fixture; r jsonb; choice jsonb; impact jsonb; heads jsonb; receipt uuid:=gen_random_uuid();
 saved jsonb; address uuid; before_revision uuid; locrev uuid; other uuid; resolved jsonb;
BEGIN
 SELECT * INTO f FROM geographic_fixture;
 r:=pg_temp.geo_start(); heads:=r->'expected_heads'; impact:=editorial.site_impact(f.location);
 choice:='{"action":"manual","scope":"shared","note":"Useful approximate road point","verify":false,"point":{"latitude":41.91,"longitude":12.51},"precision":"street","method":"explicit manual pin"}';
 BEGIN
  PERFORM editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,choice,receipt);
  RAISE EXCEPTION 'expected approximation consent';
 EXCEPTION WHEN invalid_parameter_value THEN
  PERFORM pg_temp.assert_true(SQLERRM='approximation_consent_required','specific approximation diagnostic');
 END;
 PERFORM pg_temp.assert_true(pg_temp.geo_heads(f.service,f.location)=heads,'failed choice rolls back point');
 PERFORM pg_temp.assert_true(editorial.read_geographic_review((r->>'review_id')::uuid)->>'decision' IS NULL,'no failed receipt');
 choice:=choice||'{"useful":true,"directions":"Near the signed entrance, exact civic still uncertain"}';
 saved:=editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,choice,receipt);
 PERFORM pg_temp.assert_true(editorial.read_item_geography('90000000-0000-0000-0000-000000000090',
  '92000000-0000-0000-0000-000000000090')#>>'{geography,banner}'='app. sulla via','approximation banner explicit');
 BEGIN
  PERFORM editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,choice||'{"note":"Different intent"}',receipt);
  RAISE EXCEPTION 'expected request key collision';
 EXCEPTION WHEN invalid_parameter_value THEN
  PERFORM pg_temp.assert_true(SQLERRM='geographic_request_key_reused','different retry rejected');
 END;
 -- A stale review is retained, but its decision needs a new confirmation.
 r:=pg_temp.geo_start(); heads:=r->'expected_heads';
 -- Failure in the final verification step rolls back the already staged point.
 BEGIN
  PERFORM editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,
   '{"action":"manual","scope":"shared","note":"Fail only at verification","verify":true,"verification_precision":"civic","address_id":"00000000-0000-0000-0000-000000000099","point":{"latitude":41.925,"longitude":12.525},"precision":"civic","method":"explicit manual pin"}',gen_random_uuid());
  RAISE EXCEPTION 'expected verification failure';
 EXCEPTION WHEN serialization_failure THEN
  PERFORM pg_temp.assert_true(SQLERRM='current_address_with_point_required','final-step verification failure');
 END;
 PERFORM pg_temp.assert_true(pg_temp.geo_heads(f.service,f.location)=heads,'final-step failure rolls back revision');
 locrev:=editorial.correct_shared_site(f.location,(heads->>'location_work')::uuid,NULL,impact,
  jsonb_build_object('addresses',editorial.revision_body((heads->>'location_work')::uuid)->'addresses',
   'latitude',41.92,'longitude',12.52,'coordinate_state','known'),'Concurrent correction fixture');
 BEGIN
  PERFORM editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,
   '{"action":"keep","scope":"single","note":"Old confirmation","verify":false}',gen_random_uuid());
  RAISE EXCEPTION 'expected stale head';
 EXCEPTION WHEN serialization_failure THEN
  PERFORM pg_temp.assert_true(SQLERRM='geographic_heads_changed','stale subject requires confirmation');
 END;
 -- Deliberate civic verification is a separate, attributable operation.
 r:=pg_temp.geo_start(); heads:=r->'expected_heads';
 SELECT component_id INTO address FROM data.addresses WHERE revision_id=(heads->>'location_work')::uuid;
 saved:=editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,
  jsonb_build_object('action','keep','scope','single','note','Observed civic sign at retained point','verify',true,
   'address_id',address,'verification_precision','civic'),gen_random_uuid());
 PERFORM pg_temp.assert_true(saved->>'verification_id' IS NOT NULL,'explicit verification retained');
 PERFORM pg_temp.assert_true(editorial.lookup_civic('IT','Roma','Via Esempio 12')->>'status'='verified','explicit verification enters registry');
 -- Another service at the site makes the single-service action a true detach.
 other:=pg_temp.save('service',jsonb_build_object('name','Other shared service','delivery_mode','in_person',
  'place',jsonb_build_object('location_id',f.location)));
 r:=pg_temp.geo_start(); heads:=r->'expected_heads'; impact:=editorial.site_impact(f.location);
 choice:='{"action":"manual","scope":"single","note":"Move this service only","verify":false,"point":{"latitude":41.93,"longitude":12.53},"precision":"civic","method":"explicit manual pin"}';
 receipt:=gen_random_uuid();
 saved:=editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,choice,receipt);
 PERFORM pg_temp.assert_true((SELECT location_id<>f.location FROM data.service_places
  WHERE revision_id=(saved->>'service_revision_id')::uuid),'single service detached');
 PERFORM pg_temp.assert_true((SELECT revision_id=(heads->>'location_work')::uuid FROM governance.working_heads
  WHERE entity_id=f.location),'shared point unchanged');
 PERFORM pg_temp.assert_true((SELECT location_id=f.location FROM data.service_places WHERE revision_id=other),'other service unchanged');
 PERFORM pg_temp.assert_true(editorial.decide_geographic_review((r->>'review_id')::uuid,heads,impact,choice,receipt)=saved,'detach retry survives own new service head');
 PERFORM pg_temp.assert_true(editorial.read_geographic_review((r->>'review_id')::uuid)->'decision'=saved,'receipt and history exact');
 PERFORM pg_temp.assert_true(editorial.read_item_geography('90000000-0000-0000-0000-000000000090',
  '92000000-0000-0000-0000-000000000090')#>>'{geography,state}'='accepted_exact','detached choice bound to new service and location revisions');
END $$;
SELECT pg_temp.expect_error('SELECT * FROM editorial.geographic_reviews','42501');
SELECT pg_temp.expect_error('SELECT editorial.geographic_heads(NULL,NULL)','42501');
RESET SESSION AUTHORIZATION;
SELECT pg_temp.assert_true((SELECT count(*)=1 FROM editorial.civic_positions),'only the one explicit verification enters registry');
SELECT pg_temp.assert_true(NOT EXISTS(SELECT FROM governance.publications),'no implicit publication');
SELECT pg_temp.expect_error('DELETE FROM editorial.geographic_observations','55000');
SELECT pg_temp.expect_error('UPDATE editorial.geographic_decisions SET choice=choice','55000');
ROLLBACK;
