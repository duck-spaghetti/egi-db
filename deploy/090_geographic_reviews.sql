-- Durable geographical evidence. Runtime authorization is supplied by the library
-- resolver (100_preparation_library); no alternate session or publisher is created.
BEGIN;
CREATE TABLE editorial.geographic_reviews (
 review_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 preparation_id uuid NOT NULL, item_id uuid NOT NULL, item_version_id uuid NOT NULL,
 source_key text NOT NULL REFERENCES editorial.catalogue_cards,
 service_id uuid NOT NULL REFERENCES data.services, location_id uuid REFERENCES data.locations,
 expected_heads jsonb NOT NULL, context jsonb NOT NULL, question jsonb NOT NULL, plan jsonb NOT NULL,
 mode text NOT NULL CHECK(mode IN ('ordinary','reexamine','compare')),
 request_key uuid UNIQUE NOT NULL, request_hash text NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX geographic_reviews_subject ON editorial.geographic_reviews(service_id,created_at DESC,review_id);
CREATE TABLE editorial.geographic_observations (
 observation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 review_id uuid NOT NULL REFERENCES editorial.geographic_reviews,
 generation integer NOT NULL CHECK(generation>=0),
 provider text NOT NULL CHECK(btrim(provider)<>''),
 stage text NOT NULL CHECK(stage IN ('attempt','complete','interrupted')),
 outcome text NOT NULL CHECK(outcome IN ('started','succeeded','no_match','failed','not_executed','interrupted')),
 payload jsonb NOT NULL, request_key uuid UNIQUE NOT NULL, request_hash text NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 UNIQUE(review_id,generation,provider,stage)
);
CREATE TABLE editorial.geographic_decisions (
 decision_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 review_id uuid NOT NULL UNIQUE REFERENCES editorial.geographic_reviews,
 action text NOT NULL CHECK(action IN ('adopt','manual','keep','defer','no_match')),
 scope text NOT NULL CHECK(scope IN ('single','shared')),
 choice jsonb NOT NULL, impact jsonb NOT NULL,
 service_revision_id uuid NOT NULL REFERENCES data.service_revisions,
 location_revision_id uuid REFERENCES data.location_revisions,
 verification_id uuid REFERENCES governance.verifications,
 request_key uuid UNIQUE NOT NULL, request_hash text NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX geographic_decisions_location ON editorial.geographic_decisions(location_revision_id,created_at DESC);
CREATE TRIGGER geographic_reviews_immutable BEFORE UPDATE OR DELETE ON editorial.geographic_reviews
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER geographic_observations_immutable BEFORE UPDATE OR DELETE ON editorial.geographic_observations
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER geographic_decisions_immutable BEFORE UPDATE OR DELETE ON editorial.geographic_decisions
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.geographic_reviews,editorial.geographic_observations,editorial.geographic_decisions
 FROM PUBLIC,egi_writer,egi_editorial,egi_retention,egi_preparation_worker;

-- Compare relevant immutable heads, independently of unrelated catalogue changes.
CREATE FUNCTION editorial.geographic_heads(service uuid,location uuid) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object(
  'service_work',(SELECT revision_id FROM governance.working_heads WHERE entity_id=service),
  'service_public',(SELECT revision_id FROM governance.published_heads WHERE entity_id=service),
  'location_work',(SELECT revision_id FROM governance.working_heads WHERE entity_id=location),
  'location_public',(SELECT revision_id FROM governance.published_heads WHERE entity_id=location))
$$;

CREATE FUNCTION editorial.start_geographic_review(context jsonb,service uuid,location uuid,
 expected_heads jsonb,question jsonb,plan jsonb,request_key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE resolved jsonb; prior editorial.geographic_reviews; fingerprint text; id uuid; actor uuid;
BEGIN
 PERFORM preparation.closed(context,ARRAY['preparation_id','item_id','item_version_id','mode'],
  ARRAY['preparation_id','item_id','item_version_id','mode']);
 resolved:=editorial.resolve_preparation_item((context->>'preparation_id')::uuid,
  (context->>'item_id')::uuid,NULL,'read');
 actor:=governance.current_actor();
 PERFORM governance.lock_operation();
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(context,service,location,expected_heads,question,plan)::text,'UTF8')),'hex');
 SELECT * INTO prior FROM editorial.geographic_reviews g WHERE g.request_key=request_key;
 IF FOUND THEN
  IF prior.request_hash<>fingerprint OR prior.actor_id<>actor THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  RETURN to_jsonb(prior);
 END IF;
 resolved:=editorial.resolve_preparation_item((context->>'preparation_id')::uuid,
  (context->>'item_id')::uuid,(context->>'item_version_id')::uuid,'edit');
 IF (resolved->>'canonical_service_id')::uuid IS DISTINCT FROM service OR
    (resolved->>'location_id')::uuid IS DISTINCT FROM location THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_subject_changed'; END IF;
 IF request_key IS NULL OR context->>'mode' IS NULL OR context->>'mode' NOT IN ('ordinary','reexamine','compare') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_context'; END IF;
 IF expected_heads IS DISTINCT FROM editorial.geographic_heads(service,location) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 PERFORM preparation.closed(question,ARRAY['literal','normalized','country','municipality'],ARRAY['literal','normalized']);
 IF nullif(btrim(question->>'literal'),'') IS NULL OR jsonb_typeof(question->'normalized') IS DISTINCT FROM 'object'
    OR octet_length(question::text)>16384 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_question'; END IF;
 PERFORM preparation.closed(plan,ARRAY['providers','policy_version'],ARRAY['providers','policy_version']);
 IF jsonb_typeof(plan->'providers') IS DISTINCT FROM 'array' OR jsonb_array_length(plan->'providers')>20
   OR jsonb_array_length(plan->'providers')=0 OR nullif(btrim(plan->>'policy_version'),'') IS NULL
   OR EXISTS(SELECT FROM jsonb_array_elements(plan->'providers') p WHERE jsonb_typeof(p)<>'string' OR length(p#>>'{}') NOT BETWEEN 1 AND 100)
   OR octet_length(plan::text)>8192 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_plan'; END IF;
 INSERT INTO editorial.geographic_reviews(preparation_id,item_id,item_version_id,source_key,service_id,location_id,
  expected_heads,context,question,plan,mode,request_key,request_hash,actor_id)
 VALUES((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,(context->>'item_version_id')::uuid,
  resolved->>'source_key',service,location,expected_heads,resolved,question,plan,context->>'mode',request_key,fingerprint,actor)
 RETURNING review_id INTO id;
 RETURN (SELECT to_jsonb(g) FROM editorial.geographic_reviews g WHERE review_id=id);
END $$;

-- The trusted provider adapter writes this envelope; browser input cannot invoke
-- it through a generic SQL/JSON endpoint. Original provider responses are optional.
CREATE FUNCTION editorial.record_geographic_observation(review uuid,generation integer,observation jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r editorial.geographic_reviews; prior editorial.geographic_observations; fingerprint text;
 actor uuid; key uuid; candidate jsonb; lat float8; lon float8; id uuid; resolved jsonb;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,(resolved->>'item_version_id')::uuid,'edit');
 actor:=governance.current_actor();
 IF actor<>r.actor_id THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='geographic_actor_changed'; END IF;
 -- Completion retains evidence even if subject heads have changed during HTTP.
 PERFORM governance.lock_operation();
 PERFORM preparation.closed(observation,
  ARRAY['request_key','provider','stage','outcome','candidates','diagnostic','cache','raw_ref','result_id'],
  ARRAY['request_key','provider','stage','outcome','candidates']);
 key:=(observation->>'request_key')::uuid;
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(review,generation,observation)::text,'UTF8')),'hex');
 SELECT * INTO prior FROM editorial.geographic_observations o WHERE o.request_key=key;
 IF FOUND THEN
  IF prior.request_hash<>fingerprint OR prior.actor_id<>actor THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  RETURN to_jsonb(prior);
 END IF;
 IF EXISTS(SELECT FROM editorial.geographic_decisions WHERE review_id=review) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_review_closed'; END IF;
 IF generation IS NULL OR generation<0 OR NOT (r.plan->'providers' ? (observation->>'provider')) OR
  jsonb_typeof(observation->'candidates') IS DISTINCT FROM 'array' OR jsonb_array_length(observation->'candidates')>50
  OR octet_length(observation::text)>262144 OR key IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_observation'; END IF;
 IF (observation->>'stage',observation->>'outcome') NOT IN
   (('attempt','started'),('complete','succeeded'),('complete','no_match'),('complete','failed'),
    ('complete','not_executed'),('interrupted','interrupted')) OR
   (observation->>'outcome'<>'succeeded' AND jsonb_array_length(observation->'candidates')<>0) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_outcome'; END IF;
 IF observation->>'stage'<>'attempt' AND NOT EXISTS(SELECT FROM editorial.geographic_observations o
  WHERE o.review_id=review AND o.generation=generation AND o.provider=observation->>'provider' AND o.stage='attempt') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_attempt_required'; END IF;
 FOR candidate IN SELECT value FROM jsonb_array_elements(observation->'candidates') LOOP
  PERFORM preparation.closed(candidate,ARRAY['id','latitude','longitude','precision','method','label','source_ref'],
   ARRAY['id','latitude','longitude','precision','method','label']);
  IF jsonb_typeof(candidate->'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(candidate->'longitude') IS DISTINCT FROM 'number' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_point'; END IF;
  lat:=(candidate->>'latitude')::float8; lon:=(candidate->>'longitude')::float8;
  IF NOT (lat BETWEEN -90 AND 90 AND lon BETWEEN -180 AND 180) OR
   jsonb_typeof(candidate->'precision') IS DISTINCT FROM 'string' OR
   candidate->>'precision' NOT IN ('entrance','civic','civic_estimate','street','square','centroid','unknown') OR
   nullif(btrim(candidate->>'id'),'') IS NULL OR nullif(btrim(candidate->>'method'),'') IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_candidate'; END IF;
 END LOOP;
 IF (SELECT count(*)<>count(DISTINCT value->>'id') FROM jsonb_array_elements(observation->'candidates')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='duplicate_geographic_candidate'; END IF;
 INSERT INTO editorial.geographic_observations(review_id,generation,provider,stage,outcome,payload,request_key,request_hash,actor_id)
 VALUES(review,generation,observation->>'provider',observation->>'stage',observation->>'outcome',observation-'request_key',key,fingerprint,actor)
 RETURNING observation_id INTO id;
 RETURN (SELECT to_jsonb(o) FROM editorial.geographic_observations o WHERE observation_id=id);
END $$;

-- Read capability is checked again. Evidence remains available after cache expiry;
-- pagination bounds the journal rather than silently truncating its history.
-- Rekey a detached aggregate's components and their internal references. Evidence
-- assertions, calendar identities, and text values retain their original identity.
CREATE FUNCTION editorial.geographic_rekey(value jsonb,keys jsonb,field text DEFAULT '') RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; entry record;
BEGIN
 IF jsonb_typeof(value)='object' THEN
  result:='{}';
  FOR entry IN SELECT * FROM jsonb_each(value) LOOP
   result:=result||jsonb_build_object(entry.key,editorial.geographic_rekey(entry.value,keys,entry.key));
  END LOOP;
 ELSIF jsonb_typeof(value)='array' THEN
  SELECT coalesce(jsonb_agg(editorial.geographic_rekey(item,keys) ORDER BY ordinal),'[]') INTO result
   FROM jsonb_array_elements(value) WITH ORDINALITY a(item,ordinal);
 ELSIF field IN ('component_id','contact_component_id','schedule_id','effect_id') AND keys ? (value#>>'{}') THEN
  result:=keys->(value#>>'{}');
 ELSE result:=value;
 END IF;
 RETURN result;
END $$;

CREATE FUNCTION editorial.decide_geographic_review(review uuid,expected_heads jsonb,impact jsonb,decision jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r editorial.geographic_reviews; prior editorial.geographic_decisions; resolved jsonb; actor uuid;
 fingerprint text; candidate jsonb; observation editorial.geographic_observations; body jsonb; proof jsonb;
 point_support jsonb; location uuid; locrev uuid; servrev uuid; verification uuid; id uuid; head editorial.catalogue_versions;
 action text; scope text; note text; precision text; component uuid; component_map jsonb;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 -- Read authorization precedes retry handling. Successful retries survive the
 -- operation's own new item revision; revoked membership never does.
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 actor:=governance.current_actor();
 PERFORM governance.lock_operation();
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(review,expected_heads,impact,decision)::text,'UTF8')),'hex');
 SELECT * INTO prior FROM editorial.geographic_decisions d WHERE d.request_key=request_key;
 IF FOUND THEN
  IF prior.request_hash<>fingerprint OR prior.actor_id<>actor THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  RETURN to_jsonb(prior);
 END IF;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,r.item_version_id,'edit');
 IF actor<>r.actor_id THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='geographic_actor_changed'; END IF;
 IF expected_heads IS DISTINCT FROM r.expected_heads OR expected_heads IS DISTINCT FROM editorial.geographic_heads(r.service_id,r.location_id) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 IF EXISTS(SELECT FROM editorial.geographic_decisions WHERE review_id=review) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_review_closed'; END IF;
 IF impact IS DISTINCT FROM (CASE WHEN r.location_id IS NULL THEN '[]'::jsonb ELSE editorial.site_impact(r.location_id) END) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed'; END IF;
 PERFORM preparation.closed(decision,
  ARRAY['action','scope','note','observation_id','candidate_id','point','precision','method','directions','useful','verify','address_id','verification_precision','reason_code'],
  ARRAY['action','scope','note','verify']);
 action:=decision->>'action'; scope:=decision->>'scope'; note:=decision->>'note';
 IF action IS NULL OR action NOT IN ('adopt','manual','keep','defer','no_match') OR scope IS NULL OR scope NOT IN ('single','shared')
  OR nullif(btrim(note),'') IS NULL OR length(note)>1000 OR request_key IS NULL
  OR jsonb_typeof(decision->'verify') IS DISTINCT FROM 'boolean' OR octet_length(decision::text)>16384 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_decision'; END IF;
 IF decision ? 'reason_code' AND (action NOT IN ('defer','no_match') OR
  decision->>'reason_code' IS NULL OR decision->>'reason_code' NOT IN ('discordant','needs_review','no_match')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_reason'; END IF;
 IF action='adopt' THEN
  SELECT * INTO STRICT observation FROM editorial.geographic_observations o
   WHERE o.observation_id=(decision->>'observation_id')::uuid AND o.review_id=review AND stage='complete' AND outcome='succeeded';
  SELECT value INTO STRICT candidate FROM jsonb_array_elements(observation.payload->'candidates')
   WHERE value->>'id'=decision->>'candidate_id';
  IF decision ?| ARRAY['point','precision','method'] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='candidate_override_forbidden'; END IF;
 ELSIF action='manual' THEN
  PERFORM preparation.closed(decision->'point',ARRAY['latitude','longitude'],ARRAY['latitude','longitude']);
  candidate:=decision->'point'||jsonb_build_object('precision',decision->>'precision','method',decision->>'method');
 END IF;
 location:=r.location_id; locrev:=(expected_heads->>'location_work')::uuid; servrev:=(expected_heads->>'service_work')::uuid;
 component:=(decision->>'address_id')::uuid;
 IF action IN ('adopt','manual') THEN
  IF location IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_address_required'; END IF;
  precision:=candidate->>'precision';
  IF jsonb_typeof(candidate->'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(candidate->'longitude') IS DISTINCT FROM 'number'
   OR NOT ((candidate->>'latitude')::float8 BETWEEN -90 AND 90 AND (candidate->>'longitude')::float8 BETWEEN -180 AND 180)
   OR precision IS NULL OR precision NOT IN ('entrance','civic','civic_estimate','street','square')
   OR nullif(btrim(candidate->>'method'),'') IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='useful_geographic_point_required'; END IF;
  IF precision IN ('civic_estimate','street','square') AND (decision->'useful' IS DISTINCT FROM 'true'::jsonb
    OR nullif(btrim(decision->>'directions'),'') IS NULL) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_consent_required'; END IF;
  body:=editorial.revision_body(locrev)-'selected_geocoding_result_id';
  IF scope='shared' OR jsonb_array_length(impact)<=1 THEN
   locrev:=editorial.correct_shared_site(location,locrev,(expected_heads->>'location_public')::uuid,impact,
    jsonb_build_object('addresses',body->'addresses','latitude',candidate->'latitude','longitude',candidate->'longitude','coordinate_state','known'),note);
  ELSE
   -- Detach only this service. The old shared site and its public head remain.
   proof:=editorial.record_observation('location',jsonb_build_object('latitude',candidate->'latitude',
    'longitude',candidate->'longitude','coordinate_state','known'),'other',note);
   point_support:=jsonb_build_array(jsonb_build_object('assertion_id',proof->'latitude'),jsonb_build_object('assertion_id',proof->'longitude'));
   body:=body||jsonb_build_object('latitude',candidate->'latitude','longitude',candidate->'longitude','coordinate_state','known');
   body:=jsonb_set(body,'{evidence}',(body->'evidence')||jsonb_build_object('latitude',point_support,'longitude',point_support,
    'coordinates',point_support,'coordinate_state',jsonb_build_array(jsonb_build_object('assertion_id',proof->'coordinate_state'))));
   SELECT coalesce(jsonb_object_agg(component_id::text,gen_random_uuid()),'{}') INTO component_map
    FROM data.components WHERE owner_entity_id=location;
   body:=editorial.geographic_rekey(body,component_map);
   component:=(component_map->>component::text)::uuid;
   locrev:=governance.save_revision('location',NULL,NULL,NULL,body,note);
   SELECT entity_id INTO STRICT location FROM data.location_revisions WHERE revision_id=locrev;
   body:=editorial.revision_body(servrev);
   proof:=editorial.record_observation('service',jsonb_build_object('place',jsonb_build_object('location_id',location)),'other',note);
   body:=jsonb_set(body,'{place}',(body->'place')||jsonb_build_object('location_id',location,
    'evidence',jsonb_build_array(jsonb_build_object('assertion_id',proof->'place'))));
   servrev:=governance.save_revision('service',r.service_id,servrev,(expected_heads->>'service_public')::uuid,body,note);
   SELECT * INTO STRICT head FROM editorial.catalogue_heads WHERE source_key=r.source_key;
   PERFORM editorial.catalogue_record(r.source_key,head.version,servrev,head.draft,request_key,fingerprint,'{}');
  END IF;
 ELSIF decision ?| ARRAY['observation_id','candidate_id','point','precision','method','directions','useful'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_selection';
 END IF;
 IF decision->'verify'='true'::jsonb THEN
  IF action NOT IN ('adopt','manual','keep') OR locrev IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_verification_requires_point'; END IF;
  -- Detached addresses use the explicit old-to-new component mapping above.
  IF decision->>'verification_precision' IS NULL OR decision->>'verification_precision' NOT IN ('civic','approximate') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_verification_precision_required'; END IF;
  IF decision->>'verification_precision'='civic' AND precision IS NOT NULL AND precision NOT IN ('entrance','civic') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_cannot_verify_civic'; END IF;
  verification:=editorial.verify_position(locrev,component,decision->>'verification_precision','other',note);
 ELSIF decision ?| ARRAY['address_id','verification_precision'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_verification';
 END IF;
 INSERT INTO editorial.geographic_decisions(review_id,action,scope,choice,impact,service_revision_id,
  location_revision_id,verification_id,request_key,request_hash,actor_id)
 VALUES(review,action,scope,decision||jsonb_build_object('selected',candidate),impact,servrev,locrev,verification,request_key,fingerprint,actor)
 RETURNING decision_id INTO id;
 RETURN (SELECT to_jsonb(d) FROM editorial.geographic_decisions d WHERE decision_id=id);
END $$;

-- Internal factual projection for B's sole publication policy and A's authorized
-- reader. A shared choice covers only the previewed exact service revisions.
CREATE FUNCTION editorial.geographic_projection(service uuid,service_revision uuid,location_revision uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.geographic_decisions; r editorial.geographic_reviews; point data.location_revisions;
 selected jsonb; precision text; state text; valid boolean:=false; banner text;
BEGIN
 IF NOT EXISTS(SELECT FROM data.service_revisions WHERE revision_id=service_revision AND entity_id=service) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_service_revision_mismatch'; END IF;
 SELECT l.* INTO point FROM data.location_revisions l JOIN data.service_places p ON p.location_id=l.entity_id
  WHERE p.revision_id=service_revision AND l.revision_id=location_revision;
 IF location_revision IS NOT NULL AND point.revision_id IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_location_revision_mismatch'; END IF;
 SELECT choice.* INTO d FROM editorial.geographic_decisions choice
 JOIN editorial.geographic_reviews review USING(review_id)
 WHERE choice.location_revision_id IS NOT DISTINCT FROM location_revision AND (
  (review.service_id=service AND choice.service_revision_id=service_revision) OR
  (choice.scope='shared' AND EXISTS(SELECT FROM jsonb_array_elements(choice.impact) member
   WHERE member->>'service_id'=service::text AND service_revision::text IN
    (member->>'working_revision',member->>'public_revision'))))
 ORDER BY choice.created_at DESC,choice.decision_id DESC LIMIT 1;
 state:=CASE WHEN point.latitude IS NULL THEN 'missing' ELSE 'to_verify' END;
 IF d.decision_id IS NOT NULL THEN
  SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=d.review_id;
  selected:=d.choice->'selected'; precision:=selected->>'precision';
  IF d.action IN ('adopt','manual') THEN
   valid:=(selected->>'latitude')::float8=point.latitude AND (selected->>'longitude')::float8=point.longitude;
   IF valid THEN
    state:=CASE WHEN precision IN ('entrance','civic') THEN 'accepted_exact' ELSE 'accepted_approximate' END;
   END IF;
  ELSIF d.action='keep' AND d.verification_id IS NOT NULL THEN
   precision:=CASE d.choice->>'verification_precision' WHEN 'civic' THEN 'civic' ELSE 'civic_estimate' END;
   -- An approximate verification is uncertainty, not useful-point consent.
   valid:=precision='civic';
   IF valid THEN state:='accepted_exact'; END IF;
  ELSIF d.action='defer' AND d.choice->>'reason_code'='discordant' THEN
   state:='discordant';
  END IF;
 END IF;
 IF state='accepted_approximate' THEN banner:=CASE precision WHEN 'civic_estimate' THEN 'approssimazione al civico' ELSE 'app. sulla via' END; END IF;
 RETURN jsonb_build_object('schema_version',1,'service_id',service,'service_revision_id',service_revision,
  'location_id',point.entity_id,'location_revision_id',location_revision,'state',state,
  'latitude',point.latitude,'longitude',point.longitude,'precision',precision,'method',selected->>'method',
  'directions',d.choice->>'directions','banner',banner,'useful',d.choice->'useful',
  'decision_id',d.decision_id,'review_id',d.review_id,'verification_id',d.verification_id,
  'actor_id',d.actor_id,'decided_at',d.created_at,'valid',coalesce(valid,false));
END $$;

CREATE FUNCTION editorial.read_item_geography(preparation uuid,item uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE resolved jsonb;
BEGIN
 resolved:=editorial.resolve_preparation_item(preparation,item,NULL,'read');
 RETURN jsonb_build_object('context',resolved,'geography',editorial.geographic_projection(
  (resolved->>'canonical_service_id')::uuid,(resolved->>'canonical_work_revision_id')::uuid,
  (resolved->>'location_work_revision_id')::uuid));
END $$;

CREATE FUNCTION editorial.read_geographic_review(review uuid,after_sequence integer DEFAULT 0,page_size integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; rows jsonb; decision jsonb;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 IF after_sequence IS NULL OR after_sequence<0 OR page_size IS NULL OR page_size NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_page'; END IF;
 SELECT coalesce(jsonb_agg(to_jsonb(o) ORDER BY o.created_at,o.observation_id),'[]') INTO rows FROM (
  SELECT * FROM editorial.geographic_observations WHERE review_id=review ORDER BY created_at,observation_id
  OFFSET after_sequence LIMIT page_size) o;
 SELECT to_jsonb(d) INTO decision FROM editorial.geographic_decisions d WHERE review_id=review;
 RETURN jsonb_build_object('schema_version',1,'review',to_jsonb(r),'observations',rows,'decision',decision,
  'offset',after_sequence,'total',(SELECT count(*) FROM editorial.geographic_observations WHERE review_id=review),
  'current_heads',editorial.geographic_heads(r.service_id,r.location_id));
END $$;
REVOKE ALL ON FUNCTION editorial.geographic_heads,editorial.start_geographic_review,
 editorial.record_geographic_observation,editorial.decide_geographic_review,editorial.read_geographic_review,
 editorial.geographic_projection,editorial.read_item_geography,editorial.geographic_rekey FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review,editorial.record_geographic_observation,
 editorial.decide_geographic_review,editorial.read_geographic_review,editorial.read_item_geography TO egi_writer;
COMMIT;
