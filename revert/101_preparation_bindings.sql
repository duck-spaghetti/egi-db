BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM editorial.local_operator) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='local_operator_configured'; END IF; END $$;
CREATE OR REPLACE FUNCTION editorial.verify_position(revision uuid, address uuid, pin_precision text, method text, evidence text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE key text[]; v uuid; point_state text;
BEGIN
 PERFORM preparation.actor();
 PERFORM governance.lock_operation();
 SELECT CASE WHEN upper(a.country_code)='IT' THEN editorial.civic_key(a.locality,a.line1) END,l.coordinate_state
 INTO key,point_state FROM data.addresses a JOIN governance.working_heads h USING(revision_id)
 JOIN data.location_revisions l USING(revision_id)
 WHERE a.revision_id=revision AND a.component_id=address AND l.latitude IS NOT NULL;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='current_address_with_point_required'; END IF;
 IF pin_precision IS NULL OR pin_precision NOT IN ('civic','approximate') OR
    (pin_precision='civic' AND (key IS NULL OR point_state<>'known')) OR
    nullif(btrim(method),'') IS NULL OR nullif(btrim(evidence),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_position_verification';
 END IF;
 v:=governance.verify_revision(revision,'component',NULL,address,clock_timestamp(),method,evidence,
   CASE pin_precision WHEN 'civic' THEN 'confirmed' ELSE 'uncertain' END);
 -- Retain every verification in governance, including a moderator retracting prior certainty.
 INSERT INTO editorial.civic_positions VALUES(revision,address,key,pin_precision,v)
 ON CONFLICT(revision_id,address_id) DO UPDATE SET precision=EXCLUDED.precision,verification_id=EXCLUDED.verification_id;
 RETURN v;
END $$;

CREATE OR REPLACE FUNCTION editorial.lookup_civic(country text, municipality text, line1 text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM preparation.actor();
 RETURN editorial.lookup_civic_points(country,municipality,line1);
END $$;

CREATE OR REPLACE FUNCTION editorial.site_impact(site uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM preparation.actor();
 IF NOT EXISTS(SELECT FROM data.locations WHERE entity_id=site) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='location_not_found';
 END IF;
 SELECT coalesce(jsonb_agg(to_jsonb(offers) ORDER BY service_id),'[]') INTO result FROM (
  SELECT s.entity_id AS service_id,w.revision_id AS working_revision,p.revision_id AS public_revision
  FROM data.services s LEFT JOIN governance.working_heads w USING(entity_id)
  LEFT JOIN governance.published_heads p USING(entity_id)
  WHERE EXISTS(SELECT FROM data.service_places sp WHERE sp.location_id=site
   AND sp.revision_id IN (w.revision_id,p.revision_id))
 ) offers;
 RETURN result;
END $$;

CREATE OR REPLACE FUNCTION editorial.correct_shared_site(site uuid, expected_work uuid, expected_public uuid,
 expected_impact jsonb, changes jsonb, reason text) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE body jsonb; revision uuid; observation jsonb; point_support jsonb; address_support jsonb;
 addresses jsonb:='[]'; address jsonb; prior jsonb;
BEGIN
 PERFORM preparation.actor();
 PERFORM governance.lock_expected(site,expected_work,expected_public);
 IF expected_impact IS DISTINCT FROM editorial.site_impact(site) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed';
 END IF;
 PERFORM preparation.closed(changes,ARRAY['addresses','latitude','longitude','coordinate_state'],
  ARRAY['addresses','latitude','longitude','coordinate_state']);
 IF jsonb_typeof(changes->'addresses') IS DISTINCT FROM 'array' OR jsonb_array_length(changes->'addresses')=0
   OR nullif(btrim(reason),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_correction_required';
 END IF;
 body:=editorial.revision_body(expected_work)-'selected_geocoding_result_id';
 -- Old coordinates' evidence cannot support a changed position.
 observation:=editorial.record_observation('location',changes,'other',reason);
 point_support:=jsonb_build_array(jsonb_build_object('assertion_id',observation->'latitude'),
                                  jsonb_build_object('assertion_id',observation->'longitude'));
 FOR address IN SELECT value FROM jsonb_array_elements(changes->'addresses') LOOP
  SELECT value INTO prior FROM jsonb_array_elements(body->'addresses') WHERE value->>'component_id'=address->>'component_id';
  IF prior IS NOT NULL AND prior-'evidence'=address-'evidence' THEN
   addresses:=addresses||jsonb_build_array(prior);
  ELSE
   address_support:=editorial.record_observation('location',jsonb_build_object('address',address-'evidence'),'other',reason);
   addresses:=addresses||jsonb_build_array(address||jsonb_build_object('evidence',
    jsonb_build_array(jsonb_build_object('assertion_id',address_support->'address'))));
  END IF;
 END LOOP;
 body:=body||changes||jsonb_build_object('addresses',addresses);
 body:=jsonb_set(body,'{evidence}',(body->'evidence')||jsonb_build_object(
  'latitude',point_support,'longitude',point_support,'coordinates',point_support,'coordinate_state',
  jsonb_build_array(jsonb_build_object('assertion_id',observation->'coordinate_state'))));
 revision:=governance.save_revision('location',site,expected_work,expected_public,body,reason);
 INSERT INTO editorial.shared_site_corrections VALUES(revision,expected_impact);
 RETURN revision;
END $$;
REVOKE EXECUTE ON FUNCTION editorial.verify_position(uuid,uuid,text,text,text),editorial.lookup_civic(text,text,text),
 editorial.site_impact(uuid),editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text) FROM egi_writer;
CREATE OR REPLACE FUNCTION editorial.library_authorize(pid uuid,cap text DEFAULT 'read',locking boolean DEFAULT false)
RETURNS editorial.preparation_library
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library;
BEGIN
 IF cap IS NULL OR cap NOT IN ('read','edit','merge','moderate','publish','restore') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_library_capability'; END IF;
 IF locking THEN SELECT * INTO entry FROM editorial.preparation_library WHERE preparation_id=pid FOR UPDATE;
 ELSE SELECT * INTO entry FROM editorial.preparation_library WHERE preparation_id=pid; END IF;
 IF entry.preparation_id IS NULL OR (entry.owner_actor_id<>actor AND NOT EXISTS(
  SELECT FROM editorial.preparation_library_grants WHERE preparation_id=pid AND actor_id=actor
   AND capability IN ('read',cap))) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_not_found'; END IF;
 IF cap<>'read' AND (entry.state<>'working' OR NOT EXISTS(
  SELECT FROM governance.actors WHERE actor_id=entry.owner_actor_id AND enabled)) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_read_only'; END IF;
 IF entry.owner_actor_id<>actor AND NOT EXISTS(SELECT FROM editorial.preparation_library_grants
  WHERE preparation_id=pid AND actor_id=actor AND capability=cap) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='preparation_permission_denied'; END IF;
 RETURN entry;
END $$;
DROP TRIGGER local_library_epoch ON editorial.preparation_library_grants;
DROP TRIGGER local_capability_epoch ON governance.actor_grants;
DROP TRIGGER local_actor_epoch ON governance.actors;
DROP FUNCTION editorial.local_geographic_actor(uuid,boolean),editorial.invalidate_local_epoch(),editorial.revoke_local_sessions(),
 editorial.verify_local_session(uuid,text,text,uuid,uuid,boolean),editorial.open_local_session(uuid,text),
 editorial.start_local_instance(uuid),editorial.local_operator_actor(),editorial.configure_local_operator(uuid);
DROP TABLE editorial.local_request_context,editorial.local_sessions,editorial.local_operator;
COMMIT;
