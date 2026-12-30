-- Staged geography for private derived preparation items; no parent/canonical writes.
-- Runtime bridge: 102_preparation_derivation, composed after 100 then before 091.
BEGIN;
ALTER TABLE editorial.geographic_reviews ALTER COLUMN source_key DROP NOT NULL,
 ALTER COLUMN service_id DROP NOT NULL;
ALTER TABLE editorial.geographic_reviews ADD CONSTRAINT geographic_subject_kind CHECK(
 (service_id IS NOT NULL AND source_key IS NOT NULL) OR
 (service_id IS NULL AND source_key IS NULL AND location_id IS NULL AND
  (context->>'target_kind'='derived' AND context->'canonical_write_allowed'='false'::jsonb) IS TRUE));
ALTER TABLE editorial.geographic_decisions ALTER COLUMN service_revision_id DROP NOT NULL;
CREATE TABLE editorial.geographic_applications (
 application_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 decision_id uuid NOT NULL UNIQUE REFERENCES editorial.geographic_decisions,
 preparation_id uuid NOT NULL, item_id uuid NOT NULL, input_version_id uuid NOT NULL,
 output_version_id uuid NOT NULL UNIQUE, receipt jsonb NOT NULL, geography jsonb NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 CHECK(input_version_id<>output_version_id)
);
CREATE INDEX geographic_applications_item ON editorial.geographic_applications(preparation_id,item_id,output_version_id);
CREATE INDEX geographic_reviews_item ON editorial.geographic_reviews(preparation_id,item_id,created_at DESC,review_id);
CREATE TRIGGER geographic_applications_immutable BEFORE UPDATE OR DELETE ON editorial.geographic_applications
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.geographic_applications FROM PUBLIC,egi_writer,egi_editorial,egi_retention,egi_preparation_worker;
ALTER FUNCTION editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_root_start;
ALTER FUNCTION editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_root_decide;
ALTER FUNCTION editorial.read_geographic_review(uuid,integer,integer) RENAME TO geographic_root_read;
ALTER FUNCTION editorial.read_item_geography(uuid,uuid) RENAME TO geographic_root_item;
REVOKE ALL ON FUNCTION editorial.geographic_root_start,editorial.geographic_root_decide,
 editorial.geographic_root_read,editorial.geographic_root_item FROM PUBLIC,egi_writer,egi_editorial;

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
 IF resolved->>'target_kind'='derived' THEN
  IF resolved->'canonical_write_allowed' IS DISTINCT FROM 'false'::jsonb OR service IS NOT NULL OR location IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='derived_canonical_write_forbidden'; END IF;
  IF expected_heads IS DISTINCT FROM jsonb_build_object('item_version_id',resolved->'item_version_id') THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 ELSE
  IF (resolved->>'canonical_service_id')::uuid IS DISTINCT FROM service OR
     (resolved->>'location_id')::uuid IS DISTINCT FROM location THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_subject_changed'; END IF;
  IF expected_heads IS DISTINCT FROM editorial.geographic_heads(service,location) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 END IF;
 IF request_key IS NULL OR context->>'mode' IS NULL OR context->>'mode' NOT IN ('ordinary','reexamine','compare') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_context'; END IF;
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

-- Root keeps the verified 090 writer. Derived records one immutable choice and
-- applies only B's private work version, with the receipt in the same transaction.
CREATE FUNCTION editorial.decide_geographic_review(review uuid,expected_heads jsonb,impact jsonb,decision jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r editorial.geographic_reviews; prior editorial.geographic_decisions; resolved jsonb;
 actor uuid; fingerprint text; candidate jsonb; observation editorial.geographic_observations;
 action text; scope text; note text; precision text; state text; banner text; id uuid; result jsonb;
 changes jsonb; point jsonb; application editorial.geographic_applications;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 IF r.service_id IS NOT NULL THEN
  RETURN editorial.geographic_root_decide(review,expected_heads,impact,decision,request_key);
 END IF;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 actor:=governance.current_actor();
 PERFORM governance.lock_operation();
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(review,expected_heads,impact,decision)::text,'UTF8')),'hex');
 SELECT * INTO prior FROM editorial.geographic_decisions d WHERE d.request_key=request_key;
 IF FOUND THEN
  IF prior.request_hash<>fingerprint OR prior.actor_id<>actor THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  SELECT * INTO STRICT application FROM editorial.geographic_applications a WHERE a.decision_id=prior.decision_id;
  RETURN to_jsonb(prior)||jsonb_build_object('application',to_jsonb(application));
 END IF;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,r.item_version_id,'edit');
 IF resolved->>'target_kind' IS DISTINCT FROM 'derived' OR resolved->'canonical_write_allowed' IS DISTINCT FROM 'false'::jsonb
  OR actor<>r.actor_id THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='invalid_derived_geographic_subject'; END IF;
 IF expected_heads IS DISTINCT FROM r.expected_heads OR expected_heads IS DISTINCT FROM
  jsonb_build_object('item_version_id',resolved->'item_version_id') THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 IF impact IS DISTINCT FROM '[]'::jsonb THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='derived_canonical_impact_forbidden'; END IF;
 IF EXISTS(SELECT FROM editorial.geographic_decisions WHERE review_id=review) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_review_closed'; END IF;
 PERFORM preparation.closed(decision,
  ARRAY['action','scope','note','observation_id','candidate_id','point','precision','method','directions','useful','verify','address_id','verification_precision','reason_code'],
  ARRAY['action','scope','note','verify']);
 action:=decision->>'action'; scope:=decision->>'scope'; note:=decision->>'note';
 IF action IS NULL OR action NOT IN ('adopt','manual','keep','defer','no_match') OR
  scope IS NULL OR scope NOT IN ('single','shared') OR nullif(btrim(note),'') IS NULL OR length(note)>1000
  OR request_key IS NULL OR jsonb_typeof(decision->'verify') IS DISTINCT FROM 'boolean'
  OR octet_length(decision::text)>16384 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_decision'; END IF;
 IF decision ? 'reason_code' AND (action NOT IN ('defer','no_match') OR decision->>'reason_code' IS NULL
  OR decision->>'reason_code' NOT IN ('discordant','needs_review','no_match')) THEN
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
 ELSIF decision ?| ARRAY['observation_id','candidate_id','point','precision','method','directions','useful'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_selection';
 END IF;
 point:=CASE WHEN resolved#>>'{geographical_body,latitude}' IS NOT NULL AND resolved#>>'{geographical_body,longitude}' IS NOT NULL
  THEN jsonb_build_object('latitude',resolved#>'{geographical_body,latitude}','longitude',resolved#>'{geographical_body,longitude}') END;
 state:=CASE WHEN point IS NULL OR point='null'::jsonb THEN 'missing' ELSE 'to_verify' END;
 IF action IN ('adopt','manual') THEN
  precision:=candidate->>'precision';
  IF jsonb_typeof(candidate->'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(candidate->'longitude') IS DISTINCT FROM 'number'
   OR NOT ((candidate->>'latitude')::float8 BETWEEN -90 AND 90 AND (candidate->>'longitude')::float8 BETWEEN -180 AND 180)
   OR precision IS NULL OR precision NOT IN ('entrance','civic','civic_estimate','street','square')
   OR nullif(btrim(candidate->>'method'),'') IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='useful_geographic_point_required'; END IF;
  IF precision IN ('civic_estimate','street','square') AND (decision->'useful' IS DISTINCT FROM 'true'::jsonb
   OR nullif(btrim(decision->>'directions'),'') IS NULL) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_consent_required'; END IF;
  state:=CASE WHEN precision IN ('entrance','civic') THEN 'accepted_exact' ELSE 'accepted_approximate' END;
  point:=jsonb_build_object('latitude',candidate->'latitude','longitude',candidate->'longitude');
 ELSIF action='defer' AND decision->>'reason_code'='discordant' THEN state:='discordant';
 END IF;
 IF decision->'verify'='true'::jsonb THEN
  IF point IS NULL OR point='null'::jsonb OR action NOT IN ('adopt','manual','keep') OR
    decision->>'verification_precision' IS NULL OR decision->>'verification_precision' NOT IN ('civic','approximate') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_verification_requires_point'; END IF;
  IF decision->>'verification_precision'='civic' AND precision IS NOT NULL AND precision NOT IN ('entrance','civic') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_cannot_verify_civic'; END IF;
 ELSIF decision ?| ARRAY['address_id','verification_precision'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_verification';
 END IF;
 -- A verification request is staged evidence only, never verify_position here.
 INSERT INTO editorial.geographic_decisions(review_id,action,scope,choice,impact,service_revision_id,
  location_revision_id,verification_id,request_key,request_hash,actor_id)
 VALUES(review,action,scope,decision||jsonb_build_object('selected',candidate),impact,NULL,NULL,NULL,request_key,fingerprint,actor)
 RETURNING decision_id INTO id;
 IF state='accepted_approximate' THEN banner:=CASE precision WHEN 'civic_estimate' THEN 'approssimazione al civico' ELSE 'app. sulla via' END; END IF;
 changes:=jsonb_build_object('schema_version',1,'decision_id',id,'review_id',review,'state',state,
  'latitude',point->'latitude','longitude',point->'longitude','precision',precision,'method',candidate->>'method',
  'directions',decision->>'directions','banner',banner,'useful',coalesce(decision->'useful','false'::jsonb),
  'verification_intent',decision->'verify','reason',note);
 result:=editorial.write_preparation_geography(r.preparation_id,r.item_id,r.item_version_id,changes,request_key);
 IF (result->>'item_version_id')::uuid IS NULL OR (result->>'item_version_id')::uuid=r.item_version_id OR
  (result->>'preparation_id')::uuid IS DISTINCT FROM r.preparation_id OR
  (result->>'item_id')::uuid IS DISTINCT FROM r.item_id OR (result->>'receipt')::uuid IS DISTINCT FROM request_key THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid_geographic_application_receipt'; END IF;
 -- Bind the receipt to the actual new private head, not merely a returned UUID.
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,(result->>'item_version_id')::uuid,'read');
 IF resolved#>>'{geographical_body,decision_id}' IS DISTINCT FROM id::text OR
  resolved#>'{geographical_body,latitude}' IS DISTINCT FROM changes->'latitude' OR
  resolved#>'{geographical_body,longitude}' IS DISTINCT FROM changes->'longitude' OR
  resolved#>'{geographical_body,state}' IS DISTINCT FROM changes->'state' OR
  resolved#>>'{geographical_body,actor_id}' IS DISTINCT FROM actor::text OR
  resolved#>'{geographical_body,address_fingerprint}' IS DISTINCT FROM r.context#>'{geographical_body,address_fingerprint}' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_application_mismatch'; END IF;
 INSERT INTO editorial.geographic_applications(decision_id,preparation_id,item_id,input_version_id,output_version_id,receipt,geography,actor_id)
 VALUES(id,r.preparation_id,r.item_id,r.item_version_id,(result->>'item_version_id')::uuid,result,changes,actor)
 RETURNING * INTO application;
 RETURN (SELECT to_jsonb(d)||jsonb_build_object('application',to_jsonb(application))
  FROM editorial.geographic_decisions d WHERE decision_id=id);
END $$;

CREATE FUNCTION editorial.read_geographic_review(review uuid,after_sequence integer DEFAULT 0,page_size integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; resolved jsonb; result jsonb; application jsonb;
BEGIN
 result:=editorial.geographic_root_read(review,after_sequence,page_size);
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 IF r.service_id IS NOT NULL THEN RETURN result; END IF;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 SELECT to_jsonb(a) INTO application FROM editorial.geographic_applications a
  JOIN editorial.geographic_decisions d USING(decision_id) WHERE d.review_id=review;
 RETURN result||jsonb_build_object('current_heads',jsonb_build_object('item_version_id',resolved->'item_version_id'),
  'application',application);
END $$;

CREATE FUNCTION editorial.read_item_geography(preparation uuid,item uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE resolved jsonb; application editorial.geographic_applications; geography jsonb; point jsonb;
BEGIN
 resolved:=editorial.resolve_preparation_item(preparation,item,NULL,'read');
 IF resolved->>'target_kind' IS DISTINCT FROM 'derived' THEN RETURN editorial.geographic_root_item(preparation,item); END IF;
 SELECT * INTO application FROM editorial.geographic_applications a WHERE a.preparation_id=preparation
  AND a.item_id=item AND a.output_version_id=(resolved->>'item_version_id')::uuid;
 IF FOUND THEN
  geography:=application.geography||jsonb_build_object('item_version_id',application.output_version_id,
   'actor_id',application.actor_id,'decided_at',application.created_at,'application_id',application.application_id,
   'valid',application.geography->>'state' IN ('accepted_exact','accepted_approximate'),'staged',true);
 ELSE
  point:=CASE WHEN resolved#>>'{geographical_body,latitude}' IS NOT NULL AND resolved#>>'{geographical_body,longitude}' IS NOT NULL
  THEN jsonb_build_object('latitude',resolved#>'{geographical_body,latitude}','longitude',resolved#>'{geographical_body,longitude}') END;
  geography:=jsonb_build_object('schema_version',1,'item_version_id',resolved->'item_version_id','staged',true,
   'latitude',point->'latitude','longitude',point->'longitude','state',
   CASE WHEN point IS NULL OR point='null'::jsonb THEN 'missing' ELSE 'to_verify' END,'valid',false);
 END IF;
 RETURN jsonb_build_object('context',resolved,'geography',geography);
END $$;
-- Preserve the actual verification references observed during a registry lookup;
-- a coordinate-only reply cannot later identify which proof authorized reuse.
CREATE FUNCTION editorial.geographic_civic_evidence(preparation uuid,item uuid,country text,municipality text,line1 text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM editorial.resolve_preparation_item(preparation,item,NULL,'read');
 -- One SQL snapshot for the existing eligibility rule and its proof references.
 SELECT editorial.lookup_civic_points(country,municipality,line1)||jsonb_build_object('evidence',
  (SELECT coalesce(jsonb_agg(jsonb_build_object('location_revision_id',c.revision_id,'address_id',c.address_id,
   'verification_id',c.verification_id,'precision',c.precision,'latitude',l.latitude,'longitude',l.longitude)
   ORDER BY c.revision_id,c.address_id),'[]') FROM editorial.civic_positions c
   JOIN governance.working_heads h USING(revision_id) JOIN data.location_revisions l USING(revision_id)
   WHERE upper(country)='IT' AND c.precision='civic' AND c.address_key=editorial.civic_key(municipality,line1))) INTO result;
 RETURN result;
END $$;
CREATE FUNCTION editorial.list_geographic_reviews(preparation uuid,item uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 PERFORM editorial.resolve_preparation_item(preparation,item,NULL,'read');
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_page'; END IF;
 SELECT jsonb_build_object('schema_version',1,'offset',skip,'limit',lim,
  'total',(SELECT count(*) FROM editorial.geographic_reviews WHERE preparation_id=preparation AND item_id=item),
  'items',coalesce(jsonb_agg(value ORDER BY created_at DESC,review_id),'[]')) INTO result FROM (
   SELECT r.created_at,r.review_id,jsonb_build_object('review_id',r.review_id,'created_at',r.created_at,'actor_id',r.actor_id,
    'mode',r.mode,'question_preview',left(r.question->>'literal',512),'question_truncated',length(r.question->>'literal')>512,
    'providers',r.plan->'providers','decision_id',d.decision_id,'action',d.action,'output_item_version_id',a.output_version_id,
    'observations',(SELECT count(*) FROM editorial.geographic_observations o WHERE o.review_id=r.review_id)) value
   FROM editorial.geographic_reviews r LEFT JOIN editorial.geographic_decisions d USING(review_id)
   LEFT JOIN editorial.geographic_applications a USING(decision_id)
   WHERE r.preparation_id=preparation AND r.item_id=item ORDER BY r.created_at DESC,r.review_id LIMIT lim OFFSET skip) page;
 IF octet_length(result::text)>524288 THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='geographic_page_too_large'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.geographic_civic_evidence,editorial.list_geographic_reviews,
 editorial.read_geographic_review,editorial.read_item_geography FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.geographic_civic_evidence,editorial.list_geographic_reviews,
 editorial.read_geographic_review,editorial.read_item_geography TO egi_writer;
COMMIT;
