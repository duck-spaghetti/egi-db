BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.preparation_recovery_previews p,
  LATERAL jsonb_array_elements(p.dependencies) d WHERE d->>'code'='root_geographic_detachment') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='recovery_detachment_history_retained'; END IF;
END $$;
CREATE OR REPLACE FUNCTION editorial.read_preparation_recovery_preview(pid uuid,item uuid,id uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); preview editorial.preparation_recovery_previews; current_item jsonb; valid boolean; message text; geography_current boolean;
BEGIN
 PERFORM editorial.library_authorize(pid);
 SELECT * INTO preview FROM editorial.preparation_recovery_previews WHERE preview_id=id AND preparation_id=pid AND item_id=item AND actor_id=actor;
 IF preview.preview_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='recovery_preview_not_found'; END IF;
 current_item:=editorial.read_preparation_item(pid,item,NULL);
 geography_current:=editorial.preparation_recovery_geography_current(pid,item,preview.dependencies);
 valid:=preview.valid AND preview.expires_at>clock_timestamp() AND current_item->>'item_version_id'=preview.current_version_id::text
  AND coalesce(current_item->>'item_state','active')='active'
  AND geography_current;
 BEGIN PERFORM editorial.library_authorize(pid,'edit'); PERFORM editorial.library_authorize(pid,'restore');
 EXCEPTION WHEN insufficient_privilege OR object_not_in_prerequisite_state THEN valid:=false; END;
 message:=CASE WHEN current_item->>'item_version_id'<>preview.current_version_id::text THEN 'La scheda è cambiata. Prepara una nuova anteprima.'
  WHEN preview.expires_at<=clock_timestamp() THEN 'Anteprima scaduta. Preparane una nuova.'
  WHEN NOT geography_current THEN 'Le prove geografiche sono cambiate. Prepara una nuova anteprima.'
  WHEN NOT preview.valid THEN 'Completa le dipendenze indicate prima della conferma.'
  WHEN NOT valid THEN 'La conferma non è disponibile con i permessi o lo stato attuali.' ELSE '' END;
 RETURN jsonb_build_object('schema_version',1,'preview_id',id,'digest',preview.digest,'current_version_id',preview.current_version_id,
  'valid',valid,'expires_at',preview.expires_at,'changes',preview.candidate->'changes','origins',preview.origins,
  'dependencies',preview.dependencies,'message',message);
END $$;
CREATE OR REPLACE FUNCTION editorial.prepare_preparation_recovery(pid uuid,item uuid,expected uuid,selection jsonb,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); context jsonb; snapshot jsonb; current_fields jsonb; source_fields jsonb;
 requests jsonb; request jsonb; key text; field text; binding text; source_version uuid; source_item jsonb;
 before jsonb; after jsonb; sites jsonb; target jsonb; source_site jsonb; next_draft jsonb; candidate jsonb; facts jsonb;
 changes jsonb:='[]'; origins jsonb:='[]'; dependencies jsonb:='[]'; valid boolean:=true;
 source_cache jsonb:='{}'; phones jsonb; contact_origin jsonb; old editorial.preparation_recovery_previews; preview uuid:=gen_random_uuid(); digest text; seen text[]:='{}';
BEGIN
 PERFORM governance.lock_operation();PERFORM editorial.library_authorize(pid,'edit',true);PERFORM editorial.library_authorize(pid,'restore',true);
 IF rkey IS NULL OR jsonb_typeof(selection) IS DISTINCT FROM 'object' OR selection->>'mode' IS NULL
  OR selection->>'mode' NOT IN ('fields','complete') OR pg_column_size(selection)>262144 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_recovery_selection'; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(actor::text||':recovery-preview:'||rkey::text,0));
 SELECT * INTO old FROM editorial.preparation_recovery_previews WHERE actor_id=actor AND request_key=rkey;
 IF old.preview_id IS NOT NULL THEN
  IF old.preparation_id IS DISTINCT FROM pid OR old.item_id IS DISTINCT FROM item OR old.current_version_id IS DISTINCT FROM expected OR old.selection<>selection THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='recovery_request_conflict'; END IF;
  RETURN editorial.read_preparation_recovery_preview(pid,item,old.preview_id);
 END IF;
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');snapshot:=editorial.read_preparation_item(pid,item,expected);
 current_fields:=editorial.preparation_version_fields(pid,item,expected)->'fields';
 next_draft:=snapshot->'draft';sites:=snapshot#>'{site_context,sites}';
 source_cache:=jsonb_build_object(expected::text,jsonb_build_object('fields',current_fields,'sites',sites));
 IF selection->>'mode'='complete' THEN
  IF (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(selection) k) IS DISTINCT FROM ARRAY['mode','version_id']::text[] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_complete_recovery'; END IF;
  source_version:=(selection->>'version_id')::uuid;
  source_fields:=editorial.preparation_version_fields(pid,item,source_version)->'fields';
  SELECT coalesce(jsonb_agg(jsonb_build_object('key',k,'version_id',source_version) ORDER BY k),'[]') INTO requests
   FROM (SELECT jsonb_object_keys(current_fields) k UNION SELECT jsonb_object_keys(source_fields)) keys
   WHERE coalesce(source_fields#>ARRAY[k,'recoverable'],current_fields#>ARRAY[k,'recoverable'],'true'::jsonb)='true'::jsonb;
 ELSE
  IF (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(selection) k) IS DISTINCT FROM ARRAY['fields','mode']::text[] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_field_recovery'; END IF;
  requests:=selection->'fields';
 END IF;
 IF jsonb_typeof(requests) IS DISTINCT FROM 'array' OR jsonb_array_length(requests) NOT BETWEEN 1 AND 2500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_recovery_fields'; END IF;
 -- Included bindings must be handled before their individual values, independent of client ordering.
 FOR request IN SELECT v FROM jsonb_array_elements(requests) t(v) ORDER BY CASE WHEN v->>'key' LIKE 'site/%/included' THEN 0 ELSE 1 END,v->>'key' LOOP
  IF jsonb_typeof(request)<>'object' OR (SELECT array_agg(k ORDER BY k) FROM jsonb_object_keys(request) k) IS DISTINCT FROM ARRAY['key','version_id']::text[] THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_recovery_field'; END IF;
  key:=request->>'key';source_version:=(request->>'version_id')::uuid;
  IF key IS NULL OR key=ANY(seen) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='duplicate_recovery_field'; END IF;
  seen:=array_append(seen,key);
  IF NOT source_cache ? source_version::text THEN
   IF (SELECT count(*) FROM jsonb_object_keys(source_cache))>=32 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='recovery_source_budget_exceeded'; END IF;
   source_item:=editorial.read_preparation_item(pid,item,source_version);
   source_fields:=editorial.preparation_version_fields(pid,item,source_version)->'fields';
   source_cache:=source_cache||jsonb_build_object(source_version::text,jsonb_build_object('fields',source_fields,'sites',source_item#>'{site_context,sites}'));
  END IF;
  source_fields:=source_cache#>ARRAY[source_version::text,'fields'];
  source_item:=jsonb_build_object('site_context',jsonb_build_object('sites',source_cache#>ARRAY[source_version::text,'sites']));
  IF NOT current_fields ? key AND NOT source_fields ? key THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unknown_recovery_field'; END IF;
  before:=coalesce(current_fields->key,jsonb_build_object('present',false));
  after:=coalesce(source_fields->key,jsonb_build_object('present',false));
  IF coalesce(after->'recoverable',before->'recoverable','true'::jsonb)='false'::jsonb THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='field_not_independently_recoverable'; END IF;
  origins:=origins||jsonb_build_array(jsonb_build_object('key',key,'version_id',source_version,'present',after->'present',
   'value_digest',preparation.digest(jsonb_build_object('present',after->'present','value',after->'value'))));
  IF before->'present' IS DISTINCT FROM after->'present' OR before->'present'='true'::jsonb AND before->'value' IS DISTINCT FROM after->'value' THEN
   changes:=changes||jsonb_build_array(jsonb_build_object('key',key,'label',coalesce(after->'label',before->'label'),
    'before',jsonb_build_object('present',before->'present','value',before->'value'),'after',jsonb_build_object('present',after->'present','value',after->'value')));
  END IF;
  IF left(key,7)='common/' THEN
   field:=substr(key,8);
   IF after->'present'='true'::jsonb THEN
    next_draft:=jsonb_set(next_draft,'{edits}',coalesce(next_draft->'edits','{}')||jsonb_build_object(field,after->'value'));
   ELSE next_draft:=next_draft#-ARRAY['edits',field]; END IF;
  ELSE
   binding:=split_part(key,'/',2);field:=split_part(key,'/',3);
   SELECT v INTO target FROM jsonb_array_elements(sites) t(v) WHERE v->>'binding_id'=binding;
   SELECT v INTO source_site FROM jsonb_array_elements(source_item#>'{site_context,sites}') t(v) WHERE v->>'binding_id'=binding;
   IF field='included' THEN
    IF after->'present'='false'::jsonb THEN target:=NULL;
    ELSIF target IS NULL THEN
     target:=source_site;
     IF target->>'site_version_id' IS NULL THEN
      valid:=false;dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','historical_site_revision_unrecorded','binding_id',binding,
       'message','La revisione geografica di origine non è registrata.'));
     ELSE
      target:=target||jsonb_build_object('needs_new_site',true,'site_id',gen_random_uuid(),'site_version_id',gen_random_uuid(),
       'addresses','[]'::jsonb,'geography',jsonb_build_object('state','to_verify','valid',false,'latitude',NULL,'longitude',NULL,
       'verification_intent',jsonb_build_object('requested',false)));
     END IF;
    END IF;
   ELSIF target IS NULL THEN
    -- Absent-to-absent has no value to apply; otherwise inclusion is an explicit dependency.
    IF after->'present'='true'::jsonb THEN valid:=false;dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','include_site_required','binding_id',binding,'message','Seleziona anche l’inclusione della sede.')); END IF;
   ELSIF field='geography' THEN
    facts:=after->'value';
    IF after->'present' IS DISTINCT FROM 'true'::jsonb OR facts->>'availability' IS DISTINCT FROM 'available' THEN
     valid:=false;dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','geographic_history_unavailable','binding_id',binding,
      'message','Le dipendenze geografiche esatte della versione non sono disponibili.'));
    ELSIF facts->'address_fingerprint' IS DISTINCT FROM to_jsonb(preparation.digest(jsonb_build_object('address',target->'address'))) THEN
     valid:=false;dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','geographic_address_incompatible','binding_id',binding,
      'message','Indirizzo e posizione selezionati provengono da contesti incompatibili.'));
    ELSE
     dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','geographic_origin','binding_id',binding,
      'source_version_id',source_version,'facts',facts,'message','Origine storica da riesaminare; nessuna verifica copiata.'));
     target:=target||jsonb_build_object('needs_new_site',true,'site_id',gen_random_uuid(),'site_version_id',gen_random_uuid(),
      'addresses','[]'::jsonb,'recovery_geography_origin',facts,
      'geography',jsonb_build_object('state','to_verify','valid',false,'latitude',facts->'latitude','longitude',facts->'longitude',
       'precision',facts->'precision','directions',facts->'directions','verification_intent',jsonb_build_object('requested',false)));
     IF before->'value' IS NOT DISTINCT FROM after->'value' THEN
      changes:=changes||jsonb_build_array(jsonb_build_object('key',key,'label',after->'label','before',before,'after',after,
       'geographic_reassessment_required',true));
     END IF;
    END IF;
   ELSIF field IN ('label','address') THEN
    IF after->'present'='true'::jsonb THEN
     IF field='address' THEN
      target:=target||jsonb_build_object('needs_new_site',true,'site_id',gen_random_uuid(),'site_version_id',gen_random_uuid(),
       'addresses','[]'::jsonb,'geography',jsonb_build_object('state','to_verify','latitude',NULL,'longitude',NULL,'valid',false,
        'verification_intent',jsonb_build_object('requested',false)));
     END IF;
     target:=target||jsonb_build_object(field,after->'value');
    END IF;
   ELSE
    IF after->'present'='true'::jsonb THEN target:=target||jsonb_build_object('specific',coalesce(target->'specific','{}')||jsonb_build_object(field,after->'value'));
    ELSE target:=jsonb_set(target,'{specific}',coalesce(target->'specific','{}')-field); END IF;
   END IF;
   SELECT coalesce(jsonb_agg(v ORDER BY v->>'binding_id'),'[]') INTO sites FROM jsonb_array_elements(sites) t(v) WHERE v->>'binding_id'<>binding;
   IF target IS NOT NULL THEN sites:=sites||jsonb_build_array(target-ARRAY['effective','inherited_keys']); END IF;
  END IF;
 END LOOP;

 IF seen @> ARRAY['common/contacts'] THEN
  SELECT coalesce(jsonb_agg(v ORDER BY first_seen),'[]') INTO phones FROM (
   SELECT c->'value' v,min(n) first_seen FROM jsonb_array_elements(coalesce(next_draft#>'{edits,contacts}','[]')) WITH ORDINALITY t(c,n)
   WHERE c->>'channel'='phone' GROUP BY c->'value') phone_rows;
  IF seen @> ARRAY['common/phones'] THEN
   IF next_draft#>'{edits,phones}' IS DISTINCT FROM phones THEN valid:=false;dependencies:=dependencies||jsonb_build_array(
    jsonb_build_object('code','inconsistent_phone_projection','message','I telefoni devono corrispondere ai contatti selezionati.')); END IF;
  ELSE
   next_draft:=jsonb_set(next_draft,'{edits}',coalesce(next_draft->'edits','{}')||jsonb_build_object('phones',phones));
   SELECT v INTO contact_origin FROM jsonb_array_elements(origins) t(v) WHERE v->>'key'='common/contacts';
   origins:=origins||jsonb_build_array(jsonb_build_object('key','common/phones','version_id',contact_origin->'version_id','present',true,
    'derived',true,'value_digest',preparation.digest(jsonb_build_object('present',true,'value',phones))));
   IF current_fields#>'{common/phones,value}' IS DISTINCT FROM phones THEN
    changes:=changes||jsonb_build_array(jsonb_build_object('key','common/phones','label','Telefoni derivati dai contatti',
     'before',jsonb_build_object('present',true,'value',current_fields#>'{common/phones,value}'),'after',jsonb_build_object('present',true,'value',phones)));
   END IF;
  END IF;
 END IF;
 IF seen @> ARRAY['common/phones'] AND NOT seen @> ARRAY['common/contacts'] THEN
  valid:=false;dependencies:=dependencies||jsonb_build_array(jsonb_build_object('code','contacts_required_for_phones','message','Recupera i contatti insieme alla loro proiezione telefonica.'));
 END IF;
 candidate:=jsonb_build_object('draft',next_draft,'sites',sites,'changes',changes);
 digest:=preparation.digest(jsonb_build_object('preparation_id',pid,'item_id',item,'current_version_id',expected,'selection',selection,'candidate',candidate,'origins',origins));
 INSERT INTO editorial.preparation_recovery_previews(preview_id,preparation_id,item_id,current_version_id,actor_id,request_key,selection,candidate,origins,dependencies,valid,digest,source_key,current_cm_revision_id,current_private_version_id)
 VALUES(preview,pid,item,expected,actor,rkey,selection,candidate,origins,dependencies,valid,digest,context->>'source_key',
 CASE WHEN context->>'target_kind'='root' THEN expected END,CASE WHEN context->>'target_kind'='derived' THEN expected END);
 FOR request IN SELECT v FROM jsonb_array_elements(origins) t(v) LOOP
  INSERT INTO editorial.preparation_recovery_sources(preview_id,field_key,preparation_id,item_id,source_version_id,source_key,cm_revision_id,private_version_id,value_digest,present)
  VALUES(preview,request->>'key',pid,item,(request->>'version_id')::uuid,context->>'source_key',
   CASE WHEN context->>'target_kind'='root' THEN (request->>'version_id')::uuid END,CASE WHEN context->>'target_kind'='derived' THEN (request->>'version_id')::uuid END,
   request->>'value_digest',(request->>'present')::boolean);
 END LOOP;
 RETURN editorial.read_preparation_recovery_preview(pid,item,preview);
END $$;
CREATE OR REPLACE FUNCTION editorial.confirm_preparation_recovery(pid uuid,item uuid,expected uuid,id uuid,expected_digest text,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE preview editorial.preparation_recovery_previews; context jsonb; current_item jsonb; result jsonb; replay jsonb; request jsonb;
 sites jsonb:='[]'; site jsonb; observation jsonb; revision uuid; location uuid; draft jsonb; body jsonb; projected jsonb;
 origin jsonb; previous_site jsonb; n integer; key text; member editorial.preparation_members;
BEGIN
 PERFORM editorial.library_actor(); PERFORM governance.lock_operation();
 PERFORM editorial.library_authorize(pid,'edit',true);PERFORM editorial.library_authorize(pid,'restore',true);
 current_item:=editorial.read_preparation_item(pid,item,NULL);
 IF coalesce(current_item->>'item_state','active')<>'active' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_item_read_only'; END IF;
 IF note IS NULL OR length(btrim(note)) NOT BETWEEN 1 AND 1000 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='recovery_reason_required'; END IF;
 request:=jsonb_build_object('item_id',item,'expected_version',expected,'preview_id',id,'digest',expected_digest,'reason',note);
 replay:=editorial.library_replay(pid,'work_recovery',request,rkey);IF replay IS NOT NULL THEN RETURN replay; END IF;
 SELECT * INTO preview FROM editorial.preparation_recovery_previews WHERE preview_id=id AND preparation_id=pid AND item_id=item AND actor_id=editorial.library_actor();
 IF preview.preview_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='recovery_preview_not_found'; END IF;
 IF preview.current_version_id IS DISTINCT FROM expected OR preview.digest IS DISTINCT FROM expected_digest
  OR NOT preview.valid OR preview.expires_at<=clock_timestamp() THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='recovery_preview_changed'; END IF;
 IF NOT editorial.preparation_recovery_geography_current(pid,item,preview.dependencies) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='recovery_geographic_dependencies_changed'; END IF;
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 draft:=preview.candidate->'draft';
 FOR site IN SELECT v FROM jsonb_array_elements(preview.candidate->'sites') t(v) LOOP
  IF site->'needs_new_site'='true'::jsonb AND context->>'target_kind'='root' THEN
   observation:=editorial.record_observation('location',jsonb_build_object('address',site->'address',
    'latitude',site#>'{geography,latitude}','longitude',site#>'{geography,longitude}',
    'coordinate_state',CASE WHEN site#>>'{geography,latitude}' IS NULL THEN 'unknown' ELSE 'known' END,
    'recovery_preview_id',id,'historical_origin',site->'recovery_geography_origin'),'other',note);
   revision:=governance.save_revision('location',NULL,NULL,NULL,jsonb_build_object('location_kind','address',
    'coordinate_state',CASE WHEN site#>>'{geography,latitude}' IS NULL THEN 'unknown' ELSE 'known' END,
    'latitude',site#>'{geography,latitude}','longitude',site#>'{geography,longitude}',
    'name',coalesce(site->>'label',site->>'address'),'original_language','it','addresses',jsonb_build_array(jsonb_build_object('formatted',site->'address','line1',site->'address')),
    'evidence',jsonb_build_object('record',jsonb_build_array(jsonb_build_object('assertion_id',observation->'address','role','supporting')),
     'coordinates',jsonb_build_array(jsonb_build_object('assertion_id',observation->'latitude','role','supporting'),jsonb_build_object('assertion_id',observation->'longitude','role','supporting')),
     'latitude',jsonb_build_array(jsonb_build_object('assertion_id',observation->'latitude','role','supporting')),
     'longitude',jsonb_build_array(jsonb_build_object('assertion_id',observation->'longitude','role','supporting')),
     'coordinate_state',jsonb_build_array(jsonb_build_object('assertion_id',observation->'coordinate_state','role','supporting')))),note);
   SELECT entity_id INTO STRICT location FROM data.location_revisions WHERE revision_id=revision;
   site:=site||jsonb_build_object('site_id',location,'site_version_id',revision);
  END IF;
  SELECT v INTO previous_site FROM jsonb_array_elements(current_item#>'{site_context,sites}') t(v) WHERE v->>'binding_id'=site->>'binding_id';
  sites:=sites||jsonb_build_array((site-ARRAY['needs_new_site','effective','inherited_keys'])||jsonb_build_object(
   'binding_version_id',CASE WHEN (site-ARRAY['needs_new_site','effective','inherited_keys']) IS DISTINCT FROM (previous_site-ARRAY['effective','inherited_keys']) THEN to_jsonb(gen_random_uuid()) ELSE site->'binding_version_id' END));
 END LOOP;
 IF context->>'target_kind'='derived' THEN
  result:=editorial.commit_preparation_sites(pid,item,expected,sites,draft,note,rkey);
 ELSE
  SELECT * INTO STRICT member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
  IF context->>'canonical_work_revision_id' IS DISTINCT FROM expected::text THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='canonical_item_head_conflict'; END IF;
  body:=editorial.revision_body(expected);
  FOREACH key IN ARRAY ARRAY['name','description','operational_status'] LOOP
   IF draft->'edits' ? key THEN body:=body||jsonb_build_object(key,draft#>ARRAY['edits',key]); END IF;
  END LOOP;
  projected:=editorial.catalogue_fields(coalesce(draft->'edits','{}'));
  FOREACH key IN ARRAY ARRAY['contacts','schedules','costs'] LOOP
   IF EXISTS(SELECT FROM jsonb_array_elements(preview.origins) o WHERE o->>'key'='common/'||key) THEN
    IF key='costs' THEN body:=body||jsonb_build_object('cost_state',projected->'cost_state');
    ELSE body:=body||jsonb_build_object(key,projected->key); END IF;
   END IF;
  END LOOP;
  body:=editorial.preparation_sites_body(body,sites,member.source_key,note);
  revision:=governance.save_revision('service',member.canonical_service_id,expected,(context->>'canonical_public_revision_id')::uuid,body,note);
  n:=editorial.catalogue_record(member.source_key,(context->>'item_version')::integer,revision,draft||jsonb_build_object('sites',sites),rkey,preparation.digest(request),'{}');
  result:=jsonb_build_object('item_version_id',revision,'version',n);
 END IF;
 FOR origin IN SELECT v FROM jsonb_array_elements(preview.origins) t(v) LOOP
  INSERT INTO editorial.preparation_recovery_origins(output_version_id,preparation_id,item_id,source_key,cm_revision_id,private_version_id,
   preview_id,field_key,source_version_id,value_digest,present,actor_id,receipt)
  VALUES((result->>'item_version_id')::uuid,pid,item,context->>'source_key',
   CASE WHEN context->>'target_kind'='root' THEN (result->>'item_version_id')::uuid END,
   CASE WHEN context->>'target_kind'='derived' THEN (result->>'item_version_id')::uuid END,
   id,origin->>'key',(origin->>'version_id')::uuid,origin->>'value_digest',(origin->>'present')::boolean,editorial.library_actor(),rkey);
 END LOOP;
 RETURN editorial.library_receipt(pid,'work_recovery',request,rkey,result||jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,
  'preview_id',id,'receipt',rkey,'committed',true,'origins',preview.origins));
END $$;
DROP FUNCTION editorial.recovery_detachment_current(uuid,uuid,uuid,jsonb,jsonb,jsonb);
DROP FUNCTION editorial.recovery_detachment_display(jsonb);
DROP FUNCTION editorial.root_recovery_detachment(uuid,uuid,uuid,jsonb,jsonb);
COMMIT;
