-- Explicit point reaffirmation and declared doubt. No automatic verification or withdrawal.
BEGIN;
CREATE SEQUENCE editorial.geographic_activity_order;
REVOKE ALL ON SEQUENCE editorial.geographic_activity_order FROM PUBLIC,egi_writer,egi_editorial,egi_retention,egi_preparation_worker;
ALTER TABLE editorial.geographic_reviews ADD COLUMN purpose text NOT NULL DEFAULT 'legacy'
 CHECK(purpose IN ('legacy','missing','doubt','comparison','address_changed'));
-- Existing rows remain unsequenced: do not fabricate historical causal ordering.
ALTER TABLE editorial.geographic_reviews ADD COLUMN activity_order bigint UNIQUE;
ALTER TABLE editorial.geographic_decisions ADD COLUMN activity_order bigint UNIQUE;
ALTER TABLE editorial.geographic_reviews ALTER COLUMN activity_order SET DEFAULT nextval('editorial.geographic_activity_order');
ALTER TABLE editorial.geographic_decisions ALTER COLUMN activity_order SET DEFAULT nextval('editorial.geographic_activity_order');
CREATE INDEX geographic_doubt_root ON editorial.geographic_reviews(service_id,location_id,activity_order)
 WHERE purpose='doubt' AND service_id IS NOT NULL;
CREATE INDEX geographic_doubt_item ON editorial.geographic_reviews(preparation_id,item_id,activity_order)
 WHERE purpose='doubt' AND service_id IS NULL;
ALTER FUNCTION editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_start_before_reaffirmation;
ALTER FUNCTION editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_decide_before_reaffirmation;
ALTER FUNCTION editorial.geographic_projection(uuid,uuid,uuid) RENAME TO geographic_projection_before_reaffirmation;
ALTER FUNCTION editorial.read_item_geography(uuid,uuid) RENAME TO geographic_item_before_reaffirmation;
ALTER FUNCTION editorial.list_geographic_reviews(uuid,uuid,integer,integer) RENAME TO geographic_list_before_reaffirmation;
REVOKE ALL ON FUNCTION editorial.geographic_start_before_reaffirmation,editorial.geographic_decide_before_reaffirmation,
 editorial.geographic_projection_before_reaffirmation,editorial.geographic_item_before_reaffirmation,
 editorial.geographic_list_before_reaffirmation FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.start_geographic_review(context jsonb,service uuid,location uuid,
 expected_heads jsonb,question jsonb,plan jsonb,request_key uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE resolved jsonb; prior editorial.geographic_reviews; fingerprint text; id uuid; actor uuid;
BEGIN
 PERFORM preparation.closed(context,ARRAY['preparation_id','item_id','item_version_id','mode','purpose'],
  ARRAY['preparation_id','item_id','item_version_id','mode']);
 IF context ? 'purpose' AND (context->>'purpose' IS NULL OR context->>'purpose' NOT IN ('missing','doubt','comparison','address_changed')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_purpose'; END IF;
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
  IF resolved->'canonical_revision_id' IS DISTINCT FROM resolved->'canonical_work_revision_id' THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_canonical_binding_changed'; END IF;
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
  expected_heads,context,question,plan,mode,request_key,request_hash,actor_id,purpose)
 VALUES((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,(context->>'item_version_id')::uuid,
  resolved->>'source_key',service,location,expected_heads,resolved,question,plan,context->>'mode',request_key,fingerprint,actor,coalesce(context->>'purpose','legacy'))
 RETURNING review_id INTO id;
 RETURN (SELECT to_jsonb(g) FROM editorial.geographic_reviews g WHERE review_id=id);
END $$;

-- Acceptance facts without the temporary declared-doubt gate. This is also the
-- source of compatible evidence for an explicit keep; no actor is re-verified.
CREATE FUNCTION editorial.geographic_choice_projection(service uuid,service_revision uuid,location_revision uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE d editorial.geographic_decisions; point data.location_revisions; selected jsonb;
 precision text; state text; valid boolean:=false; banner text; verifications jsonb;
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
 ORDER BY choice.activity_order DESC NULLS LAST,choice.created_at DESC,choice.decision_id DESC LIMIT 1;
 state:=CASE WHEN point.latitude IS NULL THEN 'missing' ELSE 'to_verify' END;
 selected:=nullif(d.choice->'selected','null'::jsonb); precision:=selected->>'precision';
 IF d.action IN ('adopt','manual','keep') AND selected IS NOT NULL THEN
  valid:=(selected->>'latitude')::float8=point.latitude AND (selected->>'longitude')::float8=point.longitude
   AND precision IN ('entrance','civic','civic_estimate','street','square');
  IF valid THEN state:=CASE WHEN precision IN ('entrance','civic') THEN 'accepted_exact' ELSE 'accepted_approximate' END; END IF;
 ELSIF d.action='keep' AND d.verification_id IS NOT NULL AND d.choice->>'verification_precision'='civic' THEN
  precision:='civic'; valid:=true; state:='accepted_exact';
 ELSIF d.action='defer' AND d.choice->>'reason_code'='discordant' THEN state:='discordant';
 END IF;
 IF state='accepted_approximate' THEN banner:=CASE precision WHEN 'civic_estimate' THEN 'approssimazione al civico' ELSE 'app. sulla via' END; END IF;
 SELECT coalesce(jsonb_agg(jsonb_build_object('address_id',address_id,'verification_id',verification_id,'precision',c.precision)
  ORDER BY address_id),'[]') INTO verifications FROM editorial.civic_positions c WHERE c.revision_id=location_revision;
 RETURN jsonb_build_object('schema_version',1,'service_id',service,'service_revision_id',service_revision,
  'location_id',point.entity_id,'location_revision_id',location_revision,'state',state,
  'latitude',point.latitude,'longitude',point.longitude,'precision',precision,'method',selected->>'method',
  'directions',d.choice->>'directions','banner',banner,'useful',d.choice->'useful',
  'decision_id',d.decision_id,'review_id',d.review_id,'verification_id',d.verification_id,
  'civic_verifications',verifications,'retained_from_decision_id',d.choice->'retained_from_decision_id',
  'actor_id',d.actor_id,'decided_at',d.created_at,'decision_order',d.activity_order,'valid',coalesce(valid,false));
END $$;

CREATE FUNCTION editorial.geographic_projection(service uuid,service_revision uuid,location_revision uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; pending boolean; doubt_order bigint; accepted_order bigint;
BEGIN
 result:=editorial.geographic_choice_projection(service,service_revision,location_revision);
 SELECT max(r.activity_order) FROM editorial.geographic_reviews r WHERE r.service_id=service
  AND r.purpose='doubt' AND r.location_id=(result->>'location_id')::uuid
  AND r.expected_heads->>'service_work'=service_revision::text
  AND r.expected_heads->>'location_work'=location_revision::text INTO doubt_order;
 SELECT max(d.activity_order) INTO accepted_order FROM editorial.geographic_decisions d
  JOIN editorial.geographic_reviews input USING(review_id)
  WHERE d.location_revision_id=location_revision AND d.action IN ('adopt','manual','keep') AND
   ((input.service_id=service AND d.service_revision_id=service_revision) OR
    (d.scope='shared' AND EXISTS(SELECT FROM jsonb_array_elements(d.impact) member
     WHERE member->>'service_id'=service::text AND service_revision::text IN
      (member->>'working_revision',member->>'public_revision'))))
   AND ((d.choice#>>'{selected,precision}' IN ('entrance','civic','civic_estimate','street','square')
    AND d.choice#>'{selected,latitude}'=result->'latitude' AND d.choice#>'{selected,longitude}'=result->'longitude')
    OR (d.action='keep' AND d.verification_id IS NOT NULL AND d.choice->>'verification_precision'='civic'));
 pending:=coalesce(doubt_order,0)>coalesce(accepted_order,0);
 IF pending AND result->>'latitude' IS NOT NULL THEN
  result:=result||jsonb_build_object('state','to_verify','valid',false);
 END IF;
 -- This projection is for current readiness. Already public manifests keep their
 -- captured facts: this function performs no publication or withdrawal.
 RETURN result||jsonb_build_object('declared_doubt_pending',pending,
  'geographic_activity_order',greatest(coalesce(doubt_order,0),coalesce((result->>'decision_order')::bigint,0)));
END $$;

-- A newer declaration or decision is a relevant geographical revision even if
-- coordinates were kept and the canonical location head did not advance.
CREATE FUNCTION editorial.geographic_review_conflict(review uuid) RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; conflict boolean;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 IF r.service_id IS NULL THEN
  SELECT EXISTS(SELECT FROM editorial.geographic_reviews newer WHERE newer.preparation_id=r.preparation_id
   AND newer.item_id=r.item_id AND newer.item_version_id=r.item_version_id AND newer.purpose='doubt'
   AND newer.activity_order>coalesce(r.activity_order,0)) INTO conflict;
 ELSE
  SELECT EXISTS(SELECT FROM editorial.geographic_reviews newer WHERE newer.service_id=r.service_id
   AND newer.location_id=r.location_id AND newer.purpose='doubt'
   AND newer.expected_heads->'service_work'=r.expected_heads->'service_work'
   AND newer.expected_heads->'location_work'=r.expected_heads->'location_work'
   AND newer.activity_order>coalesce(r.activity_order,0)) OR EXISTS(
   SELECT FROM editorial.geographic_decisions d JOIN editorial.geographic_reviews input USING(review_id)
   WHERE d.location_revision_id=(r.expected_heads->>'location_work')::uuid
    AND d.activity_order>coalesce(r.activity_order,0) AND
    ((input.service_id=r.service_id AND d.service_revision_id=(r.expected_heads->>'service_work')::uuid) OR
     (d.scope='shared' AND EXISTS(SELECT FROM jsonb_array_elements(d.impact) member
      WHERE member->>'service_id'=r.service_id::text AND r.expected_heads->>'service_work' IN
       (member->>'working_revision',member->>'public_revision'))))) INTO conflict;
 END IF;
 RETURN conflict;
END $$;

CREATE FUNCTION editorial.geographic_reaffirmation_source(review uuid,resolved jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; d editorial.geographic_decisions; selected jsonb;
 point jsonb; previous uuid; valid boolean;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 IF r.service_id IS NULL THEN
  SELECT choice.* INTO d FROM editorial.geographic_decisions choice
   JOIN editorial.geographic_applications a USING(decision_id)
   JOIN editorial.geographic_reviews input ON input.review_id=choice.review_id
   WHERE a.preparation_id=r.preparation_id AND a.item_id=r.item_id
    AND a.decision_id=(resolved#>>'{geographical_body,decision_id}')::uuid
    AND a.geography->>'state' IN ('accepted_exact','accepted_approximate')
    AND a.geography->'latitude'=resolved#>'{geographical_body,latitude}'
    AND a.geography->'longitude'=resolved#>'{geographical_body,longitude}'
    AND input.context#>'{geographical_body,address_fingerprint}'=resolved#>'{geographical_body,address_fingerprint}';
 ELSE
  SELECT choice.* INTO d FROM editorial.geographic_decisions choice
   JOIN editorial.geographic_reviews input USING(review_id)
   WHERE choice.location_revision_id=(r.expected_heads->>'location_work')::uuid AND
    (input.service_id=r.service_id OR (choice.scope='shared' AND EXISTS(
     SELECT FROM jsonb_array_elements(choice.impact) member WHERE member->>'service_id'=r.service_id::text)))
   ORDER BY choice.activity_order DESC NULLS LAST,choice.created_at DESC,choice.decision_id DESC LIMIT 1;
 END IF;
 IF d.action NOT IN ('adopt','manual','keep') OR d.decision_id IS NULL THEN RETURN '{}'; END IF;
 selected:=nullif(d.choice->'selected','null'::jsonb);
 IF selected IS NULL AND r.service_id IS NOT NULL AND d.verification_id IS NOT NULL THEN
  SELECT jsonb_build_object('latitude',l.latitude,'longitude',l.longitude,'precision','civic',
   'method','documented_current_civic_verification') INTO selected
   FROM editorial.civic_positions c JOIN data.location_revisions l USING(revision_id)
   WHERE c.revision_id=(r.expected_heads->>'location_work')::uuid AND c.verification_id=d.verification_id AND c.precision='civic';
 END IF;
 IF selected->>'precision' IS NULL OR selected->>'precision' NOT IN ('entrance','civic','civic_estimate','street','square')
  OR nullif(btrim(selected->>'method'),'') IS NULL THEN RETURN '{}'; END IF;
 IF r.service_id IS NULL THEN
  point:=jsonb_build_object('latitude',resolved#>'{geographical_body,latitude}','longitude',resolved#>'{geographical_body,longitude}');
 ELSE
  SELECT jsonb_build_object('latitude',latitude,'longitude',longitude) INTO point FROM data.location_revisions
   WHERE revision_id=(r.expected_heads->>'location_work')::uuid;
 END IF;
 IF selected->'latitude' IS DISTINCT FROM point->'latitude' OR selected->'longitude' IS DISTINCT FROM point->'longitude' THEN RETURN '{}'; END IF;
 RETURN jsonb_build_object('decision_id',d.decision_id,'selected',selected,'directions',d.choice->'directions','useful',d.choice->'useful');
END $$;
CREATE FUNCTION editorial.decide_geographic_review(review uuid,expected_heads jsonb,impact jsonb,decision jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r editorial.geographic_reviews; resolved jsonb; actor uuid; fingerprint text;
 previous editorial.geographic_decisions; source jsonb; selected jsonb; point jsonb; precision text; method text;
 directions text; useful boolean; scope text; note text; verification uuid; locrev uuid; servrev uuid; id uuid;
 changes jsonb; result jsonb; application editorial.geographic_applications; declared boolean;
BEGIN
 IF decision->>'action' IS DISTINCT FROM 'keep' THEN
  -- A current canonical binding is required for every new root write. A committed
  -- receipt retry is still handled by its original immutable operation.
  IF NOT EXISTS(SELECT FROM editorial.geographic_decisions d WHERE d.request_key=request_key) THEN
   SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
   PERFORM governance.lock_operation();
   resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
   IF editorial.geographic_review_conflict(review) THEN
    RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_review_state_changed'; END IF;
   IF r.service_id IS NOT NULL AND resolved->'canonical_revision_id' IS DISTINCT FROM resolved->'canonical_work_revision_id' THEN
    RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_canonical_binding_changed'; END IF;
  END IF;
  RETURN editorial.geographic_decide_before_reaffirmation(review,expected_heads,impact,decision,request_key);
 END IF;
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 actor:=governance.current_actor();
 PERFORM governance.lock_operation();
 fingerprint:=encode(sha256(convert_to(jsonb_build_array(review,expected_heads,impact,decision)::text,'UTF8')),'hex');
 SELECT * INTO previous FROM editorial.geographic_decisions d WHERE d.request_key=request_key;
 IF FOUND THEN
  IF previous.request_hash<>fingerprint OR previous.actor_id<>actor THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  IF r.service_id IS NULL THEN
   SELECT * INTO STRICT application FROM editorial.geographic_applications a WHERE a.decision_id=previous.decision_id;
   RETURN to_jsonb(previous)||jsonb_build_object('application',to_jsonb(application));
  END IF;
  RETURN to_jsonb(previous);
 END IF;
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,r.item_version_id,'edit');
 IF editorial.geographic_review_conflict(review) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_review_state_changed'; END IF;
 IF actor<>r.actor_id THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='geographic_actor_changed'; END IF;
 IF EXISTS(SELECT FROM editorial.geographic_decisions WHERE review_id=review) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_review_closed'; END IF;
 IF expected_heads IS DISTINCT FROM r.expected_heads THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 IF r.service_id IS NULL THEN
  IF resolved->>'target_kind' IS DISTINCT FROM 'derived' OR resolved->'canonical_write_allowed' IS DISTINCT FROM 'false'::jsonb THEN
   RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='invalid_derived_geographic_subject'; END IF;
  IF expected_heads IS DISTINCT FROM jsonb_build_object('item_version_id',resolved->'item_version_id') THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
  IF impact IS DISTINCT FROM '[]'::jsonb THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='derived_canonical_impact_forbidden'; END IF;
  point:=jsonb_build_object('latitude',resolved#>'{geographical_body,latitude}','longitude',resolved#>'{geographical_body,longitude}');
 ELSE
  IF resolved->'canonical_revision_id' IS DISTINCT FROM resolved->'canonical_work_revision_id' THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_canonical_binding_changed'; END IF;
  IF expected_heads IS DISTINCT FROM editorial.geographic_heads(r.service_id,r.location_id) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
  IF impact IS DISTINCT FROM editorial.site_impact(r.location_id) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed'; END IF;
  locrev:=(expected_heads->>'location_work')::uuid; servrev:=(expected_heads->>'service_work')::uuid;
  SELECT jsonb_build_object('latitude',latitude,'longitude',longitude) INTO point FROM data.location_revisions WHERE revision_id=locrev;
 END IF;
 PERFORM preparation.closed(decision,ARRAY['action','scope','note','precision','method','directions','useful','verify','address_id','verification_precision'],
  ARRAY['action','scope','note','verify']);
 scope:=decision->>'scope'; note:=decision->>'note';
 IF scope IS NULL OR scope NOT IN ('single','shared') OR nullif(btrim(note),'') IS NULL OR length(note)>1000
  OR jsonb_typeof(decision->'verify') IS DISTINCT FROM 'boolean' OR request_key IS NULL OR octet_length(decision::text)>16384 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_decision'; END IF;
 IF jsonb_typeof(point->'latitude') IS DISTINCT FROM 'number' OR jsonb_typeof(point->'longitude') IS DISTINCT FROM 'number' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_reaffirmation_requires_point'; END IF;
 source:=editorial.geographic_reaffirmation_source(review,resolved);
 declared:=decision ?| ARRAY['precision','method'];
 IF declared THEN
  IF jsonb_typeof(decision->'precision') IS DISTINCT FROM 'string' OR jsonb_typeof(decision->'method') IS DISTINCT FROM 'string' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_reaffirmation_evidence_required'; END IF;
  precision:=decision->>'precision'; method:=decision->>'method';
 ELSE
  precision:=source#>>'{selected,precision}'; method:=source#>>'{selected,method}';
  -- Backward compatible explicit civic verification remains a real verification,
  -- not an inferred provider/coordinate claim.
  IF precision IS NULL AND decision->'verify'='true'::jsonb AND decision->>'verification_precision'='civic' AND r.service_id IS NOT NULL THEN
   precision:='civic'; method:='explicit_civic_verification';
  END IF;
 END IF;
 IF precision IS NULL OR precision NOT IN ('entrance','civic','civic_estimate','street','square') OR nullif(btrim(method),'') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_reaffirmation_evidence_required'; END IF;
 IF decision ? 'useful' AND jsonb_typeof(decision->'useful') IS DISTINCT FROM 'boolean' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_decision'; END IF;
 useful:=coalesce((decision->>'useful')::boolean,(source->>'useful')::boolean,false);
 directions:=coalesce(decision->>'directions',source->>'directions');
 IF precision IN ('civic_estimate','street','square') AND (NOT useful OR nullif(btrim(directions),'') IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_consent_required'; END IF;
 IF decision->'verify'='true'::jsonb THEN
  IF decision->>'verification_precision' IS NULL OR decision->>'verification_precision' NOT IN ('civic','approximate') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_verification_precision_required'; END IF;
  IF decision->>'verification_precision'='civic' AND precision NOT IN ('entrance','civic') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_cannot_verify_civic'; END IF;
  IF r.service_id IS NOT NULL THEN
   verification:=editorial.verify_position(locrev,(decision->>'address_id')::uuid,decision->>'verification_precision','other',note);
  END IF;
 ELSIF decision ?| ARRAY['address_id','verification_precision'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_verification';
 END IF;
 selected:=point||jsonb_build_object('precision',precision,'method',method,'source_ref',jsonb_build_object(
  'retained_from_decision_id',source->'decision_id','location_revision_id',locrev,
  'input_item_version_id',r.item_version_id,'classification_declared',declared));
 INSERT INTO editorial.geographic_decisions(review_id,action,scope,choice,impact,service_revision_id,
  location_revision_id,verification_id,request_key,request_hash,actor_id)
 VALUES(review,'keep',scope,decision||jsonb_build_object('selected',selected,'directions',directions,'useful',useful,
  'retained_from_decision_id',source->'decision_id'),impact,servrev,locrev,verification,request_key,fingerprint,actor)
 RETURNING decision_id INTO id;
 IF r.service_id IS NULL THEN
  changes:=jsonb_build_object('schema_version',1,'decision_id',id,'review_id',review,
   'state',CASE WHEN precision IN ('entrance','civic') THEN 'accepted_exact' ELSE 'accepted_approximate' END,
   'latitude',point->'latitude','longitude',point->'longitude','precision',precision,'method',method,'directions',directions,
   'banner',CASE WHEN precision='civic_estimate' THEN 'approssimazione al civico' WHEN precision IN ('street','square') THEN 'app. sulla via' END,
   'useful',useful,'verification_intent',decision->'verify','reason',note);
  result:=editorial.write_preparation_geography(r.preparation_id,r.item_id,r.item_version_id,changes,request_key);
  IF (result->>'item_version_id')::uuid IS NULL OR (result->>'item_version_id')::uuid=r.item_version_id OR
   (result->>'preparation_id')::uuid IS DISTINCT FROM r.preparation_id OR (result->>'item_id')::uuid IS DISTINCT FROM r.item_id OR
   (result->>'receipt')::uuid IS DISTINCT FROM request_key THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid_geographic_application_receipt'; END IF;
  resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,(result->>'item_version_id')::uuid,'read');
  IF resolved#>>'{geographical_body,decision_id}' IS DISTINCT FROM id::text OR
   resolved#>'{geographical_body,latitude}' IS DISTINCT FROM point->'latitude' OR
   resolved#>'{geographical_body,longitude}' IS DISTINCT FROM point->'longitude' OR
   resolved#>'{geographical_body,state}' IS DISTINCT FROM changes->'state' OR
   resolved#>>'{geographical_body,actor_id}' IS DISTINCT FROM actor::text OR
   resolved#>'{geographical_body,address_fingerprint}' IS DISTINCT FROM r.context#>'{geographical_body,address_fingerprint}' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_application_mismatch'; END IF;
  INSERT INTO editorial.geographic_applications(decision_id,preparation_id,item_id,input_version_id,output_version_id,receipt,geography,actor_id)
  VALUES(id,r.preparation_id,r.item_id,r.item_version_id,(result->>'item_version_id')::uuid,result,changes,actor) RETURNING * INTO application;
  RETURN (SELECT to_jsonb(d)||jsonb_build_object('application',to_jsonb(application)) FROM editorial.geographic_decisions d WHERE decision_id=id);
 END IF;
 RETURN (SELECT to_jsonb(d) FROM editorial.geographic_decisions d WHERE decision_id=id);
END $$;
CREATE FUNCTION editorial.read_item_geography(preparation uuid,item uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; resolved jsonb; geography jsonb; last_order bigint; doubt_order bigint; pending boolean;
BEGIN
 result:=editorial.geographic_item_before_reaffirmation(preparation,item);
 resolved:=result->'context';
 IF resolved->>'target_kind' IS DISTINCT FROM 'derived' THEN RETURN result; END IF;
 geography:=result->'geography';
 SELECT activity_order INTO last_order FROM editorial.geographic_decisions
  WHERE decision_id=(geography->>'decision_id')::uuid;
 SELECT max(r.activity_order) INTO doubt_order FROM editorial.geographic_reviews r WHERE r.preparation_id=preparation AND r.item_id=item
  AND r.service_id IS NULL AND r.purpose='doubt' AND r.item_version_id=(resolved->>'item_version_id')::uuid
  AND r.activity_order>coalesce(last_order,0);
 pending:=coalesce(doubt_order,0)>coalesce(last_order,0);
 IF pending AND geography->>'latitude' IS NOT NULL THEN
  geography:=geography||jsonb_build_object('state','to_verify','valid',false);
 END IF;
 RETURN result||jsonb_build_object('geography',geography||jsonb_build_object('declared_doubt_pending',pending,
  'geographic_activity_order',greatest(coalesce(doubt_order,0),coalesce(last_order,0))));
END $$;

CREATE FUNCTION editorial.match_geographic_candidates(preparation uuid,item uuid,country text,municipality text,line1 text,candidates jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE result jsonb;
BEGIN
 PERFORM editorial.resolve_preparation_item(preparation,item,NULL,'read');
 IF jsonb_typeof(candidates) IS DISTINCT FROM 'array' OR jsonb_array_length(candidates)>50 OR octet_length(candidates::text)>262144 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_candidates'; END IF;
 SELECT coalesce(jsonb_agg(c.id ORDER BY c.id),'[]') INTO result FROM jsonb_to_recordset(candidates)
  AS c(id text,country text,municipality text,line1 text)
  WHERE upper(c.country)=upper(country) AND editorial.civic_key(c.municipality,c.line1)=editorial.civic_key(municipality,line1);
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
  'items',coalesce(jsonb_agg(value ORDER BY activity_order DESC NULLS LAST,created_at DESC,review_id),'[]')) INTO result FROM (
   SELECT r.activity_order,r.created_at,r.review_id,jsonb_build_object('review_id',r.review_id,'created_at',r.created_at,'actor_id',r.actor_id,
    'mode',r.mode,'purpose',r.purpose,'activity_order',r.activity_order,'question_preview',left(r.question->>'literal',512),'question_truncated',length(r.question->>'literal')>512,
    'providers',r.plan->'providers','decision_id',d.decision_id,'action',d.action,'output_item_version_id',a.output_version_id,
    'observations',(SELECT count(*) FROM editorial.geographic_observations o WHERE o.review_id=r.review_id)) value
   FROM editorial.geographic_reviews r LEFT JOIN editorial.geographic_decisions d USING(review_id)
   LEFT JOIN editorial.geographic_applications a USING(decision_id)
   WHERE r.preparation_id=preparation AND r.item_id=item ORDER BY r.activity_order DESC NULLS LAST,r.created_at DESC,r.review_id LIMIT lim OFFSET skip) page;
 IF octet_length(result::text)>524288 THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='geographic_page_too_large'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.geographic_choice_projection,editorial.geographic_projection,editorial.geographic_reaffirmation_source,editorial.geographic_review_conflict,
 editorial.read_item_geography,editorial.match_geographic_candidates,editorial.list_geographic_reviews FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.read_item_geography,editorial.match_geographic_candidates,editorial.list_geographic_reviews TO egi_writer;
COMMIT;
