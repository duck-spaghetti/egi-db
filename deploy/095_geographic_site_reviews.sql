-- Explicit B115-owned site targets. Legacy evidence is never assigned a binding.
BEGIN;
ALTER TABLE editorial.geographic_reviews ADD COLUMN binding_id uuid,
 ADD COLUMN binding_version_id uuid, ADD COLUMN site_id uuid, ADD COLUMN site_version_id uuid,
 ADD CONSTRAINT geographic_site_target_complete CHECK(
  num_nonnulls(binding_id,binding_version_id,site_id,site_version_id) IN (0,4));
CREATE INDEX geographic_reviews_binding ON editorial.geographic_reviews(preparation_id,item_id,binding_id,activity_order)
 WHERE binding_id IS NOT NULL;
CREATE TABLE editorial.geographic_site_receipts (
 decision_id uuid PRIMARY KEY REFERENCES editorial.geographic_decisions,
 receipt jsonb NOT NULL CHECK(jsonb_typeof(receipt)='object' AND jsonb_typeof(receipt->'affected')='array'),
 expected_impact jsonb NOT NULL CHECK(jsonb_typeof(expected_impact)='object'),
 geography jsonb NOT NULL CHECK(jsonb_typeof(geography)='object'),
 actor_id uuid NOT NULL REFERENCES governance.actors,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE TRIGGER geographic_site_receipts_immutable BEFORE UPDATE OR DELETE ON editorial.geographic_site_receipts
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON editorial.geographic_site_receipts FROM PUBLIC,egi_writer,egi_editorial,egi_retention,egi_preparation_worker;

-- Receipt insertion and decision insertion are atomic. The existing A094 decision
-- trigger advances the MVCC token; no independently mutable projection is added.
CREATE FUNCTION editorial.geographic_site_heads(resolved jsonb) RETURNS jsonb
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object('item_version_id',resolved->'item_version_id',
  'binding_version_id',resolved->'binding_version_id','site_version_id',resolved->'site_version_id',
  'service_public',resolved->'canonical_public_revision_id','site_public',resolved->'location_public_revision_id',
  'site_work',CASE WHEN resolved->>'target_kind'='root' THEN
   to_jsonb((SELECT revision_id FROM governance.working_heads WHERE entity_id=(resolved->>'site_id')::uuid)) ELSE 'null'::jsonb END)
$$;
REVOKE ALL ON FUNCTION editorial.geographic_site_heads(jsonb) FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.start_geographic_site_review(context jsonb,expected_heads jsonb,question jsonb,plan jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE resolved jsonb; prior editorial.geographic_reviews; actor uuid; fingerprint text; id uuid; private boolean;
BEGIN
 IF to_regprocedure('editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text)') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_site_provider_unavailable'; END IF;
 PERFORM preparation.closed(context,
  ARRAY['preparation_id','item_id','item_version_id','binding_id','binding_version_id','site_version_id','mode','purpose'],
  ARRAY['preparation_id','item_id','item_version_id','binding_id','binding_version_id','site_version_id','mode','purpose']);
 IF EXISTS(SELECT FROM jsonb_each(context) p WHERE p.value='null'::jsonb) OR request_key IS NULL
  OR context->>'mode' NOT IN ('ordinary','reexamine','compare')
  OR context->>'purpose' NOT IN ('missing','doubt','comparison','address_changed') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_context'; END IF;
 PERFORM governance.lock_operation();
 -- Current edit authority is checked even when returning an old receipt.
 resolved:=editorial.resolve_preparation_item((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,NULL,'read');
 PERFORM editorial.resolve_preparation_item((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,
  (resolved->>'item_version_id')::uuid,'edit');
 actor:=governance.current_actor();
 fingerprint:=preparation.digest(jsonb_build_array(context,expected_heads,question,plan));
 SELECT * INTO prior FROM editorial.geographic_reviews g WHERE g.request_key=request_key;
 IF FOUND THEN
  IF prior.request_hash<>fingerprint OR prior.actor_id<>actor OR prior.binding_id IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  RETURN to_jsonb(prior);
 END IF;
 resolved:=editorial.resolve_preparation_site((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,
  (context->>'item_version_id')::uuid,(context->>'binding_id')::uuid,(context->>'binding_version_id')::uuid,
  (context->>'site_version_id')::uuid,'edit');
 IF resolved->>'target_kind'='root' AND resolved->>'location_id' IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_physical_site_required'; END IF;
 IF expected_heads IS DISTINCT FROM editorial.geographic_site_heads(resolved) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 PERFORM preparation.closed(question,ARRAY['literal','normalized','country','municipality'],ARRAY['literal','normalized']);
 IF nullif(btrim(question->>'literal'),'') IS NULL OR jsonb_typeof(question->'normalized') IS DISTINCT FROM 'object'
  OR octet_length(question::text)>16384 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_question'; END IF;
 PERFORM preparation.closed(plan,ARRAY['providers','policy_version'],ARRAY['providers','policy_version']);
 IF jsonb_typeof(plan->'providers') IS DISTINCT FROM 'array' OR jsonb_array_length(plan->'providers') NOT BETWEEN 1 AND 20
  OR nullif(btrim(plan->>'policy_version'),'') IS NULL OR octet_length(plan::text)>8192
  OR EXISTS(SELECT FROM jsonb_array_elements(plan->'providers') p WHERE jsonb_typeof(p)<>'string' OR length(p#>>'{}') NOT BETWEEN 1 AND 100) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_plan'; END IF;
 private:=resolved->>'target_kind'='derived';
 INSERT INTO editorial.geographic_reviews(preparation_id,item_id,item_version_id,source_key,service_id,location_id,
  binding_id,binding_version_id,site_id,site_version_id,expected_heads,context,question,plan,mode,purpose,request_key,request_hash,actor_id)
 VALUES((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,(context->>'item_version_id')::uuid,
  CASE WHEN NOT private THEN resolved->>'source_key' END,
  CASE WHEN NOT private THEN (resolved->>'canonical_service_id')::uuid END,
  CASE WHEN NOT private THEN (resolved->>'site_id')::uuid END,
  (resolved->>'binding_id')::uuid,(resolved->>'binding_version_id')::uuid,(resolved->>'site_id')::uuid,(resolved->>'site_version_id')::uuid,
  expected_heads,resolved,question,plan,context->>'mode',context->>'purpose',request_key,fingerprint,actor)
 RETURNING review_id INTO id;
 RETURN (SELECT to_jsonb(g) FROM editorial.geographic_reviews g WHERE review_id=id);
END $$;

-- A binding's evidence survives an unrelated item revision. Physical site/version,
-- point and address must still agree. Neither source snapshots nor B's cached
-- factual geography can manufacture an accepted editorial decision.
CREATE FUNCTION editorial.geographic_site_projection(preparation uuid,item uuid,binding uuid,site uuid,site_version uuid,body jsonb)
RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; d editorial.geographic_decisions; facts jsonb; doubt bigint; decision_order bigint:=0;
BEGIN
 result:=jsonb_build_object('schema_version',1,'state',CASE WHEN body->>'latitude' IS NULL THEN 'missing' ELSE 'to_verify' END,
  'valid',false,'latitude',body->'latitude','longitude',body->'longitude');
 SELECT choice.* INTO d FROM editorial.geographic_decisions choice
 JOIN editorial.geographic_site_receipts receipt USING(decision_id)
 JOIN editorial.geographic_reviews input USING(review_id)
 WHERE EXISTS(SELECT FROM jsonb_array_elements(receipt.receipt->'affected') member
   WHERE member->>'preparation_id'=preparation::text AND member->>'item_id'=item::text
    AND member->>'binding_id'=binding::text AND member->>'site_id'=site::text AND member->>'site_version_id'=site_version::text)
  AND receipt.geography->'latitude' IS NOT DISTINCT FROM body->'latitude'
  AND receipt.geography->'longitude' IS NOT DISTINCT FROM body->'longitude'
  AND input.context#>'{context,geographical_body,address_fingerprint}' IS NOT DISTINCT FROM body->'address_fingerprint'
 ORDER BY choice.activity_order DESC NULLS LAST,choice.created_at DESC,choice.decision_id DESC LIMIT 1;
 IF d.decision_id IS NOT NULL THEN
  SELECT geography INTO facts FROM editorial.geographic_site_receipts WHERE decision_id=d.decision_id;
  decision_order:=coalesce(d.activity_order,0);
  result:=facts||jsonb_build_object('valid',facts->>'state' IN ('accepted_exact','accepted_approximate'),
   'decision_id',d.decision_id,'review_id',d.review_id,'verification_id',d.verification_id,'actor_id',d.actor_id,'decided_at',d.created_at);
 END IF;
 SELECT max(activity_order) INTO doubt FROM editorial.geographic_reviews r WHERE r.preparation_id=preparation AND r.item_id=item
  AND r.binding_id=binding AND r.site_id=site AND r.site_version_id=site_version AND r.purpose='doubt'
  AND r.context#>'{context,geographical_body,address_fingerprint}' IS NOT DISTINCT FROM body->'address_fingerprint';
 IF coalesce(doubt,0)>decision_order AND body->>'latitude' IS NOT NULL THEN
  result:=result||jsonb_build_object('state','to_verify','valid',false);
 END IF;
 RETURN result||jsonb_build_object('declared_doubt_pending',coalesce(doubt,0)>decision_order,
  'geographic_activity_order',greatest(coalesce(doubt,0),decision_order));
END $$;
REVOKE ALL ON FUNCTION editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.read_geographic_site(preparation uuid,item uuid,binding uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE resolved jsonb; geography jsonb; verifications jsonb:='[]';
BEGIN
 resolved:=editorial.resolve_preparation_site(preparation,item,NULL,binding,NULL,NULL,'read');
 geography:=editorial.geographic_site_projection(preparation,item,binding,(resolved->>'site_id')::uuid,
   (resolved->>'site_version_id')::uuid,resolved#>'{context,geographical_body}');
 IF resolved->>'target_kind'='root' THEN
  SELECT coalesce(jsonb_agg(jsonb_build_object('address_id',address_id,'verification_id',verification_id,'precision',c.precision)
   ORDER BY address_id),'[]') INTO verifications FROM editorial.civic_positions c
   WHERE c.revision_id=(resolved->>'site_version_id')::uuid;
 END IF;
 RETURN jsonb_build_object('context',resolved,'expected_heads',editorial.geographic_site_heads(resolved),
  'geography',geography||jsonb_build_object('civic_verifications',verifications,'staged',resolved->>'target_kind'='derived'));
END $$;

CREATE FUNCTION editorial.read_geographic_site_review(review uuid,skip integer DEFAULT 0,lim integer DEFAULT 50) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; current jsonb; result jsonb;
BEGIN
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_page'; END IF;
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review AND binding_id IS NOT NULL;
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 BEGIN
  current:=editorial.resolve_preparation_site(r.preparation_id,r.item_id,NULL,r.binding_id,NULL,NULL,'read');
 EXCEPTION WHEN no_data_found THEN current:=NULL; END;
 SELECT jsonb_build_object('review',to_jsonb(r),'current_heads',CASE WHEN current IS NOT NULL THEN editorial.geographic_site_heads(current) END,
  'observations',coalesce((SELECT jsonb_agg(to_jsonb(o) ORDER BY o.created_at,o.observation_id) FROM
   (SELECT * FROM editorial.geographic_observations WHERE review_id=review ORDER BY created_at,observation_id OFFSET skip LIMIT lim) o),'[]'),
  'total',(SELECT count(*) FROM editorial.geographic_observations WHERE review_id=review),'offset',skip,'limit',lim,
  'decision',(SELECT to_jsonb(d) FROM editorial.geographic_decisions d WHERE review_id=review),
  'application',(SELECT a.receipt FROM editorial.geographic_site_receipts a JOIN editorial.geographic_decisions d USING(decision_id) WHERE d.review_id=review),
  'site_impact',(SELECT a.expected_impact FROM editorial.geographic_site_receipts a JOIN editorial.geographic_decisions d USING(decision_id) WHERE d.review_id=review)) INTO result;
 RETURN result;
END $$;

CREATE FUNCTION editorial.list_geographic_site_reviews(preparation uuid,item uuid,binding uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM editorial.resolve_preparation_item(preparation,item,NULL,'read');
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 OR binding IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_page'; END IF;
 RETURN jsonb_build_object('items',coalesce((SELECT jsonb_agg(jsonb_build_object('review_id',r.review_id,'created_at',r.created_at,
  'mode',r.mode,'purpose',r.purpose,'binding_id',r.binding_id,'site_id',r.site_id,'site_version_id',r.site_version_id,
  'item_version_id',r.item_version_id,'question',r.question,'decision',d.action,'decision_id',d.decision_id) ORDER BY r.created_at DESC,r.review_id)
  FROM (SELECT * FROM editorial.geographic_reviews WHERE preparation_id=preparation AND item_id=item AND binding_id=binding
   ORDER BY created_at DESC,review_id OFFSET skip LIMIT lim) r LEFT JOIN editorial.geographic_decisions d USING(review_id)),'[]'),
  'total',(SELECT count(*) FROM editorial.geographic_reviews WHERE preparation_id=preparation AND item_id=item AND binding_id=binding),
  'offset',skip,'limit',lim);
END $$;

CREATE FUNCTION editorial.decide_geographic_site_review(review uuid,expected_heads jsonb,impact jsonb,decision jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
#variable_conflict use_variable
DECLARE r editorial.geographic_reviews; previous editorial.geographic_decisions; actor uuid; fingerprint text;
 resolved jsonb; current_view jsonb; body jsonb; candidate jsonb; observation editorial.geographic_observations;
 action text; scope text; note text; changes jsonb; receipt jsonb; actual_impact jsonb; selected_address uuid;
 precision text; method text; directions text; useful boolean; state text; id uuid:=gen_random_uuid(); verification uuid;
 target record; private boolean; locrev uuid; servrev uuid;
BEGIN
 SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review AND binding_id IS NOT NULL;
 PERFORM governance.lock_operation();
 resolved:=editorial.resolve_preparation_item(r.preparation_id,r.item_id,NULL,'read');
 PERFORM editorial.resolve_preparation_item(r.preparation_id,r.item_id,(resolved->>'item_version_id')::uuid,'edit');
 actor:=governance.current_actor();
 fingerprint:=preparation.digest(jsonb_build_array(review,expected_heads,impact,decision));
 SELECT * INTO previous FROM editorial.geographic_decisions d WHERE d.request_key=request_key;
 IF FOUND THEN
  IF previous.request_hash<>fingerprint OR previous.actor_id<>actor OR previous.review_id<>review THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_request_key_reused'; END IF;
  SELECT s.receipt INTO STRICT receipt FROM editorial.geographic_site_receipts s WHERE s.decision_id=previous.decision_id;
  PERFORM editorial.authorize_site_receipt(r.preparation_id,r.item_id,receipt);
  RETURN to_jsonb(previous)||jsonb_build_object('application',receipt,'site_impact',
   (SELECT expected_impact FROM editorial.geographic_site_receipts WHERE decision_id=previous.decision_id));
 END IF;
 IF actor<>r.actor_id THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='geographic_actor_changed'; END IF;
 IF EXISTS(SELECT FROM editorial.geographic_decisions WHERE review_id=review) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_review_closed'; END IF;
 resolved:=editorial.resolve_preparation_site(r.preparation_id,r.item_id,r.item_version_id,r.binding_id,
  r.binding_version_id,r.site_version_id,'edit');
 IF expected_heads IS DISTINCT FROM r.expected_heads OR expected_heads IS DISTINCT FROM editorial.geographic_site_heads(resolved) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_heads_changed'; END IF;
 body:=resolved#>'{context,geographical_body}';
 private:=resolved->>'target_kind'='derived';
 current_view:=editorial.geographic_site_projection(r.preparation_id,r.item_id,r.binding_id,r.site_id,r.site_version_id,body);
 IF coalesce((current_view->>'geographic_activity_order')::bigint,0)>r.activity_order THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_review_state_changed'; END IF;
 PERFORM preparation.closed(decision,
  ARRAY['action','scope','note','observation_id','candidate_id','point','precision','method','directions','useful','verify','address_id','verification_precision','reason_code'],
  ARRAY['action','scope','note','verify']);
 action:=decision->>'action'; scope:=decision->>'scope'; note:=decision->>'note';
 IF action IS NULL OR action NOT IN ('adopt','manual','keep','defer','no_match')
  OR scope IS NULL OR scope NOT IN ('single','shared') OR nullif(btrim(note),'') IS NULL OR length(note)>1000
  OR request_key IS NULL OR jsonb_typeof(decision->'verify') IS DISTINCT FROM 'boolean' OR octet_length(decision::text)>16384
  OR (decision ? 'useful' AND jsonb_typeof(decision->'useful') IS DISTINCT FROM 'boolean')
  OR length(decision->>'directions')>2000 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_decision'; END IF;
 IF decision ? 'reason_code' AND (action NOT IN ('defer','no_match') OR decision->>'reason_code' IS NULL
  OR decision->>'reason_code' NOT IN ('discordant','needs_review','no_match')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_geographic_reason'; END IF;
 actual_impact:=editorial.read_preparation_site_impact(r.preparation_id,r.item_id,r.item_version_id,r.binding_id,
  r.binding_version_id,r.site_version_id,scope);
 IF impact IS DISTINCT FROM actual_impact THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed'; END IF;
 IF action='adopt' THEN
  SELECT * INTO STRICT observation FROM editorial.geographic_observations o
   WHERE o.observation_id=(decision->>'observation_id')::uuid AND o.review_id=review AND o.stage='complete' AND o.outcome='succeeded';
  SELECT value INTO STRICT candidate FROM jsonb_array_elements(observation.payload->'candidates')
   WHERE value->>'id'=decision->>'candidate_id';
  IF decision ?| ARRAY['point','precision','method'] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='candidate_override_forbidden'; END IF;
 ELSIF action='manual' THEN
  PERFORM preparation.closed(decision->'point',ARRAY['latitude','longitude'],ARRAY['latitude','longitude']);
  candidate:=decision->'point'||jsonb_build_object('precision',decision->>'precision','method',decision->>'method');
  IF decision ?| ARRAY['observation_id','candidate_id'] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_selection'; END IF;
 ELSIF action='keep' THEN
  IF body->>'latitude' IS NULL OR body->>'longitude' IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_reaffirmation_requires_point'; END IF;
  IF decision ?| ARRAY['point','observation_id','candidate_id'] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_selection'; END IF;
  IF decision ?| ARRAY['precision','method'] THEN
   IF nullif(btrim(decision->>'precision'),'') IS NULL OR nullif(btrim(decision->>'method'),'') IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_reaffirmation_evidence_required'; END IF;
   precision:=decision->>'precision'; method:=decision->>'method';
  ELSE
   precision:=current_view->>'precision'; method:=current_view->>'method';
  END IF;
  candidate:=jsonb_build_object('latitude',body->'latitude','longitude',body->'longitude','precision',precision,'method',method,
   'source_ref',jsonb_build_object('retained_from_decision_id',current_view->'decision_id',
    'classification_declared',decision ?| ARRAY['precision','method']));
  IF scope='shared' AND EXISTS(SELECT FROM jsonb_array_elements(actual_impact->'targets') t WHERE t->>'site_version_id'<>r.site_version_id::text) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='shared_reaffirmation_version_conflict'; END IF;
 ELSIF decision ?| ARRAY['point','observation_id','candidate_id','precision','method','directions','useful'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_selection';
 END IF;
 IF action IN ('adopt','manual','keep') THEN
  precision:=candidate->>'precision'; method:=candidate->>'method';
  IF precision IS NULL OR precision NOT IN ('entrance','civic','civic_estimate','street','square') OR nullif(btrim(method),'') IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='useful_geographic_point_required'; END IF;
  useful:=coalesce((decision->>'useful')::boolean,CASE WHEN action='keep' THEN (current_view->>'useful')::boolean END,false);
  directions:=coalesce(decision->>'directions',CASE WHEN action='keep' THEN current_view->>'directions' END);
  state:=CASE WHEN precision IN ('entrance','civic') THEN 'accepted_exact' ELSE 'accepted_approximate' END;
 ELSE
  candidate:=jsonb_build_object('latitude',body->'latitude','longitude',body->'longitude');
  state:=CASE WHEN action='defer' AND decision->>'reason_code'='discordant' THEN 'discordant'
   WHEN body->>'latitude' IS NULL THEN 'missing' ELSE 'to_verify' END;
 END IF;
 IF decision->'verify'='true'::jsonb THEN
  IF action NOT IN ('adopt','manual','keep') OR decision->>'verification_precision' IS NULL
   OR decision->>'verification_precision' NOT IN ('civic','approximate') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='geographic_verification_requires_point'; END IF;
  IF decision->>'verification_precision'='civic' AND precision NOT IN ('entrance','civic') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approximation_cannot_verify_civic'; END IF;
  IF NOT private THEN
   selected_address:=(decision->>'address_id')::uuid;
   IF selected_address IS NULL OR NOT EXISTS(SELECT FROM jsonb_array_elements(body->'addresses') a WHERE a->>'address_id'=selected_address::text) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='selected_site_address_required'; END IF;
  ELSIF decision ? 'address_id' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='derived_canonical_address_forbidden'; END IF;
 ELSIF decision ?| ARRAY['address_id','verification_precision'] THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unexpected_geographic_verification';
 END IF;
 changes:=jsonb_build_object('schema_version',1,'decision_id',id,'review_id',review,'state',state,
  'latitude',candidate->'latitude','longitude',candidate->'longitude','precision',precision,'method',method,
  'directions',directions,'useful',coalesce(useful,false),'verification_intent',decision->'verify','reason',note,
  'banner',CASE WHEN precision='civic_estimate' THEN 'approssimazione al civico' WHEN precision IN ('street','square') THEN 'app. sulla via' END);
 PERFORM editorial.validate_site_geography(changes);
 IF private OR action IN ('adopt','manual') THEN
  receipt:=editorial.write_preparation_site_geography(r.preparation_id,r.item_id,r.item_version_id,r.binding_id,
   r.binding_version_id,r.site_version_id,scope,actual_impact,changes,request_key);
  IF receipt->>'receipt' IS DISTINCT FROM request_key::text OR jsonb_typeof(receipt->'affected') IS DISTINCT FROM 'array'
   OR jsonb_array_length(receipt->'affected')=0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid_geographic_application_receipt'; END IF;
  -- Restore the selected item's explicit target after a shared writer visited siblings.
  resolved:=editorial.resolve_preparation_site(r.preparation_id,r.item_id,(receipt->>'item_version_id')::uuid,r.binding_id,
   (receipt->>'binding_version_id')::uuid,(receipt->>'site_version_id')::uuid,'edit');
  IF resolved#>'{context,geographical_body,latitude}' IS DISTINCT FROM changes->'latitude'
   OR resolved#>'{context,geographical_body,longitude}' IS DISTINCT FROM changes->'longitude'
   OR resolved#>'{context,geographical_body,address_fingerprint}' IS DISTINCT FROM body->'address_fingerprint'
   OR (private AND resolved#>>'{context,geographical_body,decision_id}' IS DISTINCT FROM id::text) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_application_mismatch'; END IF;
 ELSE
  receipt:=jsonb_build_object('schema_version',1,'receipt',request_key,'item_version_id',r.item_version_id,
   'binding_id',r.binding_id,'binding_version_id',r.binding_version_id,'site_id',r.site_id,'site_version_id',r.site_version_id,
   'affected',actual_impact->'targets','address_id_map','{}'::jsonb);
 END IF;
 IF NOT private THEN
  locrev:=(resolved->>'site_version_id')::uuid; servrev:=(resolved->>'item_version_id')::uuid;
  IF decision->'verify'='true'::jsonb THEN
   selected_address:=coalesce((receipt#>>ARRAY['address_id_map',selected_address::text])::uuid,selected_address);
   verification:=editorial.verify_position(locrev,selected_address,decision->>'verification_precision','other',note);
  END IF;
 END IF;
 INSERT INTO editorial.geographic_decisions(decision_id,review_id,action,scope,choice,impact,service_revision_id,
  location_revision_id,verification_id,request_key,request_hash,actor_id)
 VALUES(id,review,action,scope,decision||jsonb_build_object('selected',candidate,'directions',directions,'useful',coalesce(useful,false)),
  actual_impact->'targets',servrev,locrev,verification,request_key,fingerprint,actor);
 -- Preserve the historical decision-table impact array. The complete B115
 -- envelope belongs to this new receipt, including scope and detachment facts.
 INSERT INTO editorial.geographic_site_receipts(decision_id,receipt,expected_impact,geography,actor_id)
 VALUES(id,receipt,actual_impact,changes,actor);
 RETURN (SELECT to_jsonb(d)||jsonb_build_object('application',receipt,'site_impact',actual_impact)
  FROM editorial.geographic_decisions d WHERE d.decision_id=id);
END $$;

-- Old callers cannot route a new multisite choice through the historical
-- body.place writer. Existing legacy receipts retain their original semantics.
ALTER FUNCTION editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_start_before_sites;
ALTER FUNCTION editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO geographic_decide_before_sites;
REVOKE ALL ON FUNCTION editorial.geographic_start_before_sites,editorial.geographic_decide_before_sites FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.start_geographic_review(context jsonb,service uuid,location uuid,expected_heads jsonb,question jsonb,plan jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE sites jsonb;
BEGIN
 IF to_regprocedure('editorial.read_preparation_sites(uuid,uuid,uuid)') IS NOT NULL
  AND NOT EXISTS(SELECT FROM editorial.geographic_reviews WHERE geographic_reviews.request_key=start_geographic_review.request_key) THEN
  sites:=editorial.read_preparation_sites((context->>'preparation_id')::uuid,(context->>'item_id')::uuid,NULL);
  IF jsonb_array_length(sites->'sites')<>1 THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='explicit_site_selection_required'; END IF;
 END IF;
 RETURN editorial.geographic_start_before_sites(context,service,location,expected_heads,question,plan,request_key);
END $$;
CREATE FUNCTION editorial.decide_geographic_review(review uuid,expected_heads jsonb,impact jsonb,decision jsonb,request_key uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE r editorial.geographic_reviews; sites jsonb;
BEGIN
 IF EXISTS(SELECT FROM editorial.geographic_reviews WHERE review_id=review AND binding_id IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='explicit_site_decision_required'; END IF;
 IF to_regprocedure('editorial.read_preparation_sites(uuid,uuid,uuid)') IS NOT NULL
  AND NOT EXISTS(SELECT FROM editorial.geographic_decisions d WHERE d.request_key=decide_geographic_review.request_key) THEN
  SELECT * INTO STRICT r FROM editorial.geographic_reviews WHERE review_id=review;
  sites:=editorial.read_preparation_sites(r.preparation_id,r.item_id,NULL);
  IF jsonb_array_length(sites->'sites')<>1 THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='explicit_site_selection_required'; END IF;
 END IF;
 RETURN editorial.geographic_decide_before_sites(review,expected_heads,impact,decision,request_key);
END $$;

REVOKE ALL ON FUNCTION editorial.start_geographic_site_review(jsonb,jsonb,jsonb,jsonb,uuid),
 editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid),
 editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid),editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid),
 editorial.read_geographic_site(uuid,uuid,uuid),editorial.read_geographic_site_review(uuid,integer,integer),
 editorial.list_geographic_site_reviews(uuid,uuid,uuid,integer,integer) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_site_review(jsonb,jsonb,jsonb,jsonb,uuid),
 editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid),
 editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid),editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid),
 editorial.read_geographic_site(uuid,uuid,uuid),editorial.read_geographic_site_review(uuid,integer,integer),
 editorial.list_geographic_site_reviews(uuid,uuid,uuid,integer,integer) TO egi_writer;
COMMIT;
