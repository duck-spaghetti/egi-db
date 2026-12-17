-- Verified loopback sessions for the configured operator; no editorial impersonation.
-- requires: 100_preparation_library
BEGIN;
CREATE TABLE editorial.local_operator (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 actor_id uuid NOT NULL UNIQUE REFERENCES governance.actors,
 database_role name NOT NULL, epoch bigint NOT NULL DEFAULT 1 CHECK(epoch>0),
 instance_id uuid, configured_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TABLE editorial.local_sessions (
 token_hash text PRIMARY KEY CHECK(token_hash ~ '^[0-9a-f]{64}$'),
 instance_id uuid NOT NULL, epoch bigint NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '8 hours'
);
CREATE TABLE editorial.local_request_context (
 transaction_id xid8 PRIMARY KEY, token_hash text NOT NULL REFERENCES editorial.local_sessions,
 purpose text NOT NULL CHECK(purpose IN ('library','geography','catalogue')),
 preparation_id uuid REFERENCES editorial.preparation_library,
 item_id uuid, mutation boolean NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id)
);
CREATE INDEX local_request_context_age ON editorial.local_request_context(created_at);

CREATE FUNCTION editorial.configure_local_operator(expected_actor uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); configured editorial.local_operator;
BEGIN
 IF access.editorial_login() OR NOT pg_has_role(session_user,'egi_library_operator','MEMBER')
  OR expected_actor IS DISTINCT FROM actor OR NOT EXISTS(SELECT FROM governance.actors
    WHERE actor_id=actor AND database_role=session_user AND enabled) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_operator_required'; END IF;
 INSERT INTO editorial.local_operator(actor_id,database_role) VALUES(actor,session_user)
 ON CONFLICT(singleton) DO NOTHING;
 SELECT * INTO STRICT configured FROM editorial.local_operator;
 IF configured.actor_id<>actor OR configured.database_role<>session_user THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='different_local_operator_configured'; END IF;
 RETURN jsonb_build_object('actor_id',actor,'epoch',configured.epoch);
END $$;

CREATE FUNCTION editorial.local_operator_actor() RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE configured editorial.local_operator;
BEGIN
 SELECT * INTO configured FROM editorial.local_operator FOR SHARE;
 IF configured.actor_id IS NULL OR configured.database_role<>session_user OR access.editorial_login()
  OR NOT EXISTS(SELECT FROM governance.actors WHERE actor_id=configured.actor_id
    AND database_role=session_user AND enabled) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_session_invalid'; END IF;
 RETURN configured.actor_id;
END $$;

CREATE FUNCTION editorial.start_local_instance(instance uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; next_epoch bigint;
BEGIN
 IF NOT pg_has_role(session_user,'egi_library_operator','MEMBER') OR instance IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_operator_required'; END IF;
 -- Take the exclusive epoch lock before the shared authorization check.
 PERFORM 1 FROM editorial.local_operator FOR UPDATE;
 actor:=editorial.local_operator_actor();
 UPDATE editorial.local_operator SET epoch=epoch+1,instance_id=instance RETURNING epoch INTO next_epoch;
 RETURN jsonb_build_object('actor_id',actor,'epoch',next_epoch,'instance_id',instance);
END $$;

CREATE FUNCTION editorial.open_local_session(instance uuid,hash text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.local_operator_actor(); configured editorial.local_operator;
BEGIN
 IF NOT pg_has_role(session_user,'egi_library_operator','MEMBER') OR hash IS NULL OR hash !~ '^[0-9a-f]{64}$' THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_operator_required'; END IF;
 SELECT * INTO STRICT configured FROM editorial.local_operator;
 IF instance IS NULL OR configured.instance_id IS DISTINCT FROM instance THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_session_invalid'; END IF;
 INSERT INTO editorial.local_sessions(token_hash,instance_id,epoch,actor_id)
 VALUES(hash,instance,configured.epoch,actor);
 RETURN jsonb_build_object('actor_id',actor,'epoch',configured.epoch,'instance_id',instance);
END $$;

CREATE FUNCTION editorial.verify_local_session(instance uuid,hash text,purpose text,
 pid uuid DEFAULT NULL,item uuid DEFAULT NULL,mutation boolean DEFAULT false) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; configured editorial.local_operator;
 session editorial.local_sessions; prior editorial.local_request_context;
BEGIN
 IF mutation THEN PERFORM governance.lock_operation(); END IF;
 actor:=editorial.local_operator_actor();
 SELECT * INTO STRICT configured FROM editorial.local_operator;
 SELECT * INTO session FROM editorial.local_sessions WHERE token_hash=hash;
 IF session.token_hash IS NULL OR session.actor_id<>actor OR session.instance_id IS DISTINCT FROM instance
  OR configured.instance_id IS DISTINCT FROM instance OR session.epoch<>configured.epoch
  OR session.expires_at<=clock_timestamp() THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_session_invalid'; END IF;
 IF purpose IS NULL OR purpose NOT IN ('library','geography','catalogue') OR mutation IS NULL
  OR (item IS NOT NULL AND pid IS NULL) OR (purpose='geography' AND (pid IS NULL OR item IS NULL)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_local_scope'; END IF;
 IF pid IS NOT NULL THEN
  PERFORM editorial.library_authorize(pid,CASE WHEN mutation THEN 'edit' ELSE 'read' END,mutation);
  IF item IS NOT NULL AND NOT EXISTS(SELECT FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item) THEN
   RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 END IF;
 SELECT * INTO prior FROM editorial.local_request_context WHERE transaction_id=pg_current_xact_id();
 IF prior.transaction_id IS NOT NULL AND (prior.token_hash,prior.purpose,prior.preparation_id,prior.item_id,prior.mutation)
  IS DISTINCT FROM (hash,purpose,pid,item,mutation) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_scope_already_bound'; END IF;
 INSERT INTO editorial.local_request_context(transaction_id,token_hash,purpose,preparation_id,item_id,mutation)
 VALUES(pg_current_xact_id(),hash,purpose,pid,item,mutation) ON CONFLICT DO NOTHING;
 RETURN jsonb_build_object('actor_id',actor,'epoch',configured.epoch,'instance_id',instance);
END $$;

CREATE FUNCTION editorial.invalidate_local_epoch() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid;
BEGIN
 IF TG_TABLE_NAME='actors' THEN
  IF (NEW.enabled,NEW.database_role) IS NOT DISTINCT FROM (OLD.enabled,OLD.database_role) THEN RETURN NEW; END IF;
  actor:=OLD.actor_id;
 ELSE actor:=CASE WHEN TG_OP='DELETE' THEN OLD.actor_id ELSE NEW.actor_id END;
 END IF;
 UPDATE editorial.local_operator SET epoch=epoch+1 WHERE actor_id=actor;
 RETURN CASE WHEN TG_OP='DELETE' THEN OLD ELSE NEW END;
END $$;
CREATE TRIGGER local_actor_epoch AFTER UPDATE ON governance.actors
 FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch();
CREATE TRIGGER local_capability_epoch AFTER INSERT OR UPDATE OR DELETE ON governance.actor_grants
 FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch();
CREATE TRIGGER local_library_epoch AFTER INSERT OR UPDATE OR DELETE ON editorial.preparation_library_grants
 FOR EACH ROW EXECUTE FUNCTION editorial.invalidate_local_epoch();

CREATE FUNCTION editorial.revoke_local_sessions() RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NOT pg_has_role(session_user,'egi_library_operator','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_operator_required'; END IF;
 PERFORM 1 FROM editorial.local_operator FOR UPDATE;
 PERFORM editorial.local_operator_actor();
 UPDATE editorial.local_operator SET epoch=epoch+1;
END $$;

CREATE OR REPLACE FUNCTION editorial.library_authorize(pid uuid,cap text DEFAULT 'read',locking boolean DEFAULT false)
RETURNS editorial.preparation_library
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library;
BEGIN
 IF cap IS DISTINCT FROM 'read' AND EXISTS(SELECT FROM editorial.local_operator o
  JOIN editorial.local_request_context c ON c.transaction_id=pg_current_xact_id_if_assigned()
  WHERE o.database_role=session_user AND NOT c.mutation) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_mutation_scope_required'; END IF;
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

-- Only the civic/site helpers may accept this local binding. Private preparations,
-- access accounts and preparation.actor() retain their original editorial guard.
CREATE FUNCTION editorial.local_geographic_actor(location uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; bound editorial.local_request_context; context jsonb; session editorial.local_sessions;
BEGIN
 IF access.editorial_login() THEN RETURN preparation.actor(); END IF;
 actor:=editorial.local_operator_actor();
 SELECT * INTO bound FROM editorial.local_request_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 SELECT * INTO session FROM editorial.local_sessions WHERE token_hash=bound.token_hash;
 IF bound.transaction_id IS NULL OR bound.purpose<>'geography' OR (writing AND NOT bound.mutation)
  OR session.epoch IS DISTINCT FROM (SELECT epoch FROM editorial.local_operator)
  OR session.instance_id IS DISTINCT FROM (SELECT instance_id FROM editorial.local_operator)
  OR session.expires_at<=clock_timestamp() THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_scope_required'; END IF;
 PERFORM editorial.library_authorize(bound.preparation_id,CASE WHEN writing THEN 'edit' ELSE 'read' END,writing);
 context:=editorial.resolve_preparation_item(bound.preparation_id,bound.item_id,NULL,'read');
 IF ((writing OR location IS NOT NULL) AND (context->>'canonical_write_allowed'='false' OR context->>'source_key' IS NULL))
  OR (location IS NOT NULL AND (context->>'location_id')::uuid IS DISTINCT FROM location) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_target_denied'; END IF;
 RETURN actor;
END $$;
CREATE OR REPLACE FUNCTION editorial.verify_position(revision uuid, address uuid, pin_precision text, method text, evidence text)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE key text[]; v uuid; point_state text;
BEGIN
 PERFORM editorial.local_geographic_actor((SELECT entity_id FROM data.location_revisions WHERE revision_id=revision),true);
 IF NOT EXISTS(SELECT FROM data.location_revisions WHERE revision_id=revision) THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='location_not_found'; END IF;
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
 PERFORM editorial.local_geographic_actor(NULL,false);
 RETURN editorial.lookup_civic_points(country,municipality,line1);
END $$;

CREATE OR REPLACE FUNCTION editorial.site_impact(site uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM editorial.local_geographic_actor(site,false);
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
 PERFORM editorial.local_geographic_actor(site,true);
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
REVOKE ALL ON TABLE editorial.local_operator,editorial.local_sessions,editorial.local_request_context FROM PUBLIC,egi_writer,egi_editorial;
REVOKE ALL ON FUNCTION editorial.configure_local_operator(uuid),editorial.start_local_instance(uuid),
 editorial.open_local_session(uuid,text),editorial.verify_local_session(uuid,text,text,uuid,uuid,boolean),
 editorial.revoke_local_sessions(),editorial.local_operator_actor(),editorial.local_geographic_actor(uuid,boolean),
 editorial.invalidate_local_epoch() FROM PUBLIC,egi_writer,egi_editorial;
GRANT EXECUTE ON FUNCTION editorial.configure_local_operator(uuid),editorial.start_local_instance(uuid),
 editorial.open_local_session(uuid,text),editorial.revoke_local_sessions() TO egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.verify_local_session(uuid,text,text,uuid,uuid,boolean),
 editorial.verify_position(uuid,uuid,text,text,text),editorial.lookup_civic(text,text,text),
 editorial.site_impact(uuid),editorial.correct_shared_site(uuid,uuid,uuid,jsonb,jsonb,text) TO egi_writer;
COMMIT;
