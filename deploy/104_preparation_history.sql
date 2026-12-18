-- Deploy egi_database:104_preparation_history
-- Approved advanced history: exact owned versions and explicit recoveries.
BEGIN;
CREATE TABLE editorial.preparation_recovery_previews (
 preview_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 preparation_id uuid NOT NULL,item_id uuid NOT NULL,current_version_id uuid NOT NULL,
 source_key text,current_cm_revision_id uuid,current_private_version_id uuid,
 actor_id uuid NOT NULL REFERENCES governance.actors,request_key uuid NOT NULL,
 selection jsonb NOT NULL CHECK(jsonb_typeof(selection)='object'),
 candidate jsonb NOT NULL CHECK(jsonb_typeof(candidate)='object' AND pg_column_size(candidate)<=524288),
 origins jsonb NOT NULL CHECK(jsonb_typeof(origins)='array'),
 dependencies jsonb NOT NULL CHECK(jsonb_typeof(dependencies)='array'),
 valid boolean NOT NULL,digest text NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 expires_at timestamptz NOT NULL DEFAULT clock_timestamp()+interval '300 seconds',
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(source_key,current_cm_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(current_private_version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK(current_version_id=coalesce(current_cm_revision_id,current_private_version_id)),
 CHECK((source_key IS NOT NULL AND current_cm_revision_id IS NOT NULL AND current_private_version_id IS NULL)
    OR(source_key IS NULL AND current_cm_revision_id IS NULL AND current_private_version_id IS NOT NULL)),
 UNIQUE(actor_id,request_key)
);
CREATE TABLE editorial.preparation_recovery_sources (
 preview_id uuid NOT NULL REFERENCES editorial.preparation_recovery_previews,
 field_key text NOT NULL,preparation_id uuid NOT NULL,item_id uuid NOT NULL,
 source_version_id uuid NOT NULL,source_key text,cm_revision_id uuid,private_version_id uuid,
 value_digest text NOT NULL,present boolean NOT NULL,
 PRIMARY KEY(preview_id,field_key),UNIQUE(preview_id,field_key,source_version_id,value_digest,present),
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(source_key,cm_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(private_version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK(source_version_id=coalesce(cm_revision_id,private_version_id)),
 CHECK((source_key IS NOT NULL AND cm_revision_id IS NOT NULL AND private_version_id IS NULL)
    OR(source_key IS NULL AND cm_revision_id IS NULL AND private_version_id IS NOT NULL))
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON editorial.preparation_recovery_sources
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON TABLE editorial.preparation_recovery_sources FROM PUBLIC,egi_writer,egi_editorial;
CREATE TABLE editorial.preparation_recovery_origins (
 output_version_id uuid NOT NULL,preparation_id uuid NOT NULL,item_id uuid NOT NULL,
 source_key text,cm_revision_id uuid,private_version_id uuid,
 preview_id uuid NOT NULL REFERENCES editorial.preparation_recovery_previews,
 field_key text NOT NULL,source_version_id uuid NOT NULL,value_digest text NOT NULL,present boolean NOT NULL,
 actor_id uuid NOT NULL REFERENCES governance.actors,receipt uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 PRIMARY KEY(output_version_id,field_key),
 FOREIGN KEY(preview_id,field_key,source_version_id,value_digest,present) REFERENCES editorial.preparation_recovery_sources(preview_id,field_key,source_version_id,value_digest,present),
 FOREIGN KEY(preparation_id,item_id) REFERENCES editorial.preparation_members(preparation_id,item_id),
 FOREIGN KEY(source_key,cm_revision_id) REFERENCES editorial.catalogue_versions(source_key,revision_id),
 FOREIGN KEY(private_version_id,item_id) REFERENCES editorial.preparation_work_versions(version_id,item_id),
 CHECK(output_version_id=coalesce(cm_revision_id,private_version_id)),
 CHECK((cm_revision_id IS NOT NULL AND source_key IS NOT NULL AND private_version_id IS NULL)
    OR(private_version_id IS NOT NULL AND source_key IS NULL AND cm_revision_id IS NULL))
);
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON editorial.preparation_recovery_previews
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON editorial.preparation_recovery_origins
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();
REVOKE ALL ON TABLE editorial.preparation_recovery_previews,editorial.preparation_recovery_origins FROM PUBLIC,egi_writer,egi_editorial;

-- Legacy place rows did not pin the location revision. Do not invent a historical head.
ALTER FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid) RENAME TO read_sites_before_history;
REVOKE ALL ON FUNCTION editorial.read_sites_before_history(uuid,uuid,uuid) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.read_preparation_sites(pid uuid,item uuid,version uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; current_item jsonb; historical jsonb; site jsonb; sites jsonb:='[]'; address text;
BEGIN
 value:=editorial.read_sites_before_history(pid,item,version);
 IF version IS NULL OR value->>'target_kind'<>'root' THEN RETURN value; END IF;
 current_item:=editorial.read_item_before_sites(pid,item,NULL);
 IF current_item->>'item_version_id'=version::text THEN RETURN value; END IF;
 historical:=editorial.read_item_before_sites(pid,item,version);
 address:=coalesce(historical#>>'{draft,edits,address}',historical#>>'{original,place,address}','');
 FOR site IN SELECT v FROM jsonb_array_elements(value->'sites') t(v) LOOP
  IF NOT EXISTS(SELECT FROM data.service_place_details WHERE revision_id=version AND component_id=(site->>'binding_id')::uuid) THEN
   site:=site||jsonb_build_object('site_version_id',NULL,'label',address,'address',address,'addresses','[]'::jsonb,
    'history_availability','historical_site_revision_unrecorded','geography',jsonb_build_object('state','missing','valid',false,
     'latitude',NULL,'longitude',NULL,'availability','historical_site_revision_unrecorded'));
  END IF;
  sites:=sites||jsonb_build_array(site);
 END LOOP;
 RETURN value||jsonb_build_object('sites',sites);
END $$;
REVOKE ALL ON FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid) TO egi_writer;


-- A canonical label is read from the pinned location, not an unpersisted binding override.
ALTER FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid) RENAME TO save_sites_before_history;
REVOKE ALL ON FUNCTION editorial.save_sites_before_history(uuid,uuid,uuid,jsonb,text,uuid) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.save_preparation_sites(pid uuid,item uuid,expected_item_version uuid,operations jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; operation jsonb; site jsonb;
BEGIN
 context:=editorial.read_preparation_sites(pid,item,NULL);
 IF context->>'target_kind'='root' AND jsonb_typeof(operations)='array' THEN
  FOR operation IN SELECT v FROM jsonb_array_elements(operations) t(v) LOOP
   IF operation->>'op'='update' AND operation ? 'label' THEN
    SELECT v INTO site FROM jsonb_array_elements(context->'sites') t(v) WHERE v->>'binding_id'=operation->>'binding_id';
    IF operation->>'label' IS DISTINCT FROM site->>'label' AND
     (NOT operation ? 'address' OR operation->>'address' IS NOT DISTINCT FROM site->>'address') THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_label_requires_new_site'; END IF;
   END IF;
  END LOOP;
 END IF;
 RETURN editorial.save_sites_before_history(pid,item,expected_item_version,operations,note,rkey);
END $$;
REVOKE ALL ON FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid) TO egi_writer;

CREATE FUNCTION editorial.list_preparation_item_versions(pid uuid,item uuid,skip integer DEFAULT 0,lim integer DEFAULT 50)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE current_item jsonb; rows jsonb; total bigint;
BEGIN
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_history_page'; END IF;
 current_item:=editorial.read_preparation_item(pid,item,NULL);
 IF current_item->>'source_key' IS NOT NULL THEN
  SELECT count(*) INTO total FROM editorial.catalogue_versions WHERE source_key=current_item->>'source_key';
  SELECT coalesce(jsonb_agg(to_jsonb(p) ORDER BY p.version DESC),'[]') INTO rows FROM (
   SELECT v.revision_id AS version_id,v.version,r.parent_revision_id AS parent_version_id,
    r.actor_id,a.display_name AS author,r.created_at,r.reason,'active'::text AS item_state,
    v.revision_id::text=current_item->>'item_version_id' AS current
   FROM editorial.catalogue_versions v JOIN governance.entity_revisions r USING(revision_id)
   JOIN governance.actors a USING(actor_id) WHERE v.source_key=current_item->>'source_key'
   ORDER BY v.version DESC LIMIT lim OFFSET skip) p;
 ELSE
  SELECT count(*) INTO total FROM editorial.preparation_work_versions WHERE item_id=item;
  SELECT coalesce(jsonb_agg(to_jsonb(p) ORDER BY p.version DESC),'[]') INTO rows FROM (
   SELECT v.version_id,v.version_number AS version,v.parent_id AS parent_version_id,v.actor_id,
    a.display_name AS author,v.created_at,v.reason,v.item_state,v.version_id::text=current_item->>'item_version_id' AS current
   FROM editorial.preparation_work_versions v JOIN governance.actors a USING(actor_id)
   WHERE v.item_id=item ORDER BY v.version_number DESC LIMIT lim OFFSET skip) p;
 END IF;
 IF pg_column_size(rows)>524288*greatest(1,ceil(lim/50.0)) THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='history_response_budget_exceeded'; END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,
  'current_version_id',current_item->'item_version_id','items',rows,'offset',skip,'limit',lim,'total',total);
END $$;

-- Resolve facts only from an exact, currently readable owned version. This is not
-- an as-of-time civic verification; verification_id remains a historical reference.
CREATE FUNCTION editorial.preparation_history_geography(pid uuid,item uuid,version uuid,binding uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; site jsonb; body jsonb; facts jsonb;
BEGIN
 snapshot:=editorial.read_preparation_item(pid,item,version);
 SELECT value INTO site FROM jsonb_array_elements(snapshot#>'{site_context,sites}') WHERE value->>'binding_id'=binding::text;
 IF site IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='historical_site_not_found'; END IF;
 IF site->>'site_version_id' IS NULL OR site->>'history_availability' IS NOT NULL THEN
  RETURN jsonb_build_object('availability','historical_site_revision_unrecorded','valid',false);
 END IF;
 IF to_regprocedure('editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)') IS NULL THEN
  RETURN jsonb_build_object('availability','geographic_history_provider_unavailable','valid',false);
 END IF;
 body:=coalesce(site->'geography','{}')||jsonb_build_object('address',site->'address',
  'address_fingerprint',preparation.digest(jsonb_build_object('address',site->'address')));
 facts:=editorial.geographic_site_projection(pid,item,binding,(site->>'site_id')::uuid,(site->>'site_version_id')::uuid,body);
 SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO facts FROM jsonb_each(facts) t(k,v)
 WHERE k=ANY(ARRAY['schema_version','state','valid','latitude','longitude','precision','method','directions','banner',
  'decision_id','review_id','verification_id','actor_id','decided_at','declared_doubt_pending','geographic_activity_order']);
 RETURN facts||jsonb_build_object('availability','available','applicability','current_for_exact_historical_fence',
  'verification_reference_only',true,'source_version_id',version,'binding_id',binding,'site_id',site->'site_id',
  'site_version_id',site->'site_version_id','address_fingerprint',body->'address_fingerprint');
END $$;
REVOKE ALL ON FUNCTION editorial.preparation_history_geography(uuid,uuid,uuid,uuid) FROM PUBLIC,egi_writer,egi_editorial;

-- Values include presence separately: absent, an empty collection and null differ.
CREATE FUNCTION editorial.preparation_version_fields(pid uuid,item uuid,version uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; envelope jsonb; fields jsonb:='{}'; common jsonb; key text; label text; site jsonb; prefix text;
BEGIN
 IF version IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='history_version_required'; END IF;
 snapshot:=editorial.read_preparation_item(pid,item,version);envelope:=snapshot->'site_context';
 -- Match the editable CM projection, including the derived phone list.
 SELECT coalesce(jsonb_object_agg(k,coalesce(snapshot#>ARRAY['original','r2_detail',k],'[]'::jsonb)),'{}') INTO common
  FROM unnest(ARRAY['contacts','schedules','conditions','costs','prestations']) k;
 common:=common||jsonb_build_object('name',snapshot#>'{original,name}',
  'description',coalesce(nullif(snapshot#>>'{original,r2_detail,description}',''),snapshot#>>'{original,description}',''),
  'operational_status',coalesce(snapshot#>'{original,operational_status}','"unknown"'::jsonb),
  'phones',coalesce((SELECT jsonb_agg(v ORDER BY first_seen) FROM (
    SELECT c->'value' v,min(n) first_seen FROM jsonb_array_elements(coalesce(snapshot#>'{original,r2_detail,contacts}','[]')) WITH ORDINALITY t(c,n)
    WHERE c->>'channel'='phone' GROUP BY c->'value') p),'[]'))||coalesce(snapshot#>'{draft,edits}','{}');
 FOREACH key IN ARRAY ARRAY['name','description','operational_status','phones','contacts','schedules','conditions','costs','prestations'] LOOP
  label:=CASE key WHEN 'name' THEN 'Nome' WHEN 'description' THEN 'Descrizione' WHEN 'operational_status' THEN 'Stato operativo'
   WHEN 'phones' THEN 'Telefoni' WHEN 'contacts' THEN 'Contatti' WHEN 'schedules' THEN 'Orari' WHEN 'conditions' THEN 'Accesso'
   WHEN 'costs' THEN 'Costi' ELSE 'Prestazioni' END;
  fields:=fields||jsonb_build_object('common/'||key,jsonb_build_object('key','common/'||key,'label',label,
   'present',common ? key,'value',common->key,'scope','common','dependencies','[]'::jsonb));
 END LOOP;
 FOR site IN SELECT value FROM jsonb_array_elements(envelope->'sites') LOOP
  site:=site||jsonb_build_object('label',coalesce(nullif(site->>'label',''),site->>'address','Sede'),
   'geography',editorial.preparation_history_geography(pid,item,version,(site->>'binding_id')::uuid));
  prefix:='site/'||(site->>'binding_id')||'/';
  fields:=fields||jsonb_build_object(prefix||'included',jsonb_build_object('key',prefix||'included','label','Sede inclusa: '||(site->>'label'),
   'present',true,'value',true,'scope','site','binding_id',site->'binding_id','dependencies','[]'::jsonb));
  FOREACH key IN ARRAY ARRAY['label','address','geography'] LOOP
   fields:=fields||jsonb_build_object(prefix||key,jsonb_build_object('key',prefix||key,'label',CASE key WHEN 'label' THEN 'Nome sede' WHEN 'address' THEN 'Indirizzo sede' ELSE 'Posizione e precisione' END,
    'present',site ? key,'value',site->key,'recoverable',NOT(key='label' AND snapshot->>'source_key' IS NOT NULL),'scope','site','binding_id',site->'binding_id',
    'dependencies',CASE WHEN key IN ('address','geography') THEN jsonb_build_array('geographic_compatibility') ELSE '[]'::jsonb END));
  END LOOP;
  FOREACH key IN ARRAY ARRAY['schedules','prestations','contacts','conditions','costs','directions'] LOOP
   fields:=fields||jsonb_build_object(prefix||key,jsonb_build_object('key',prefix||key,'label',(CASE key WHEN 'schedules' THEN 'Orari' WHEN 'prestations' THEN 'Prestazioni' WHEN 'contacts' THEN 'Contatti' WHEN 'conditions' THEN 'Accesso' WHEN 'costs' THEN 'Costi' ELSE 'Indicazioni' END)||' · '||(site->>'label'),
    'present',coalesce(site->'specific','{}') ? key,'value',site#>ARRAY['specific',key],
    'scope','site','binding_id',site->'binding_id','dependencies','[]'::jsonb));
  END LOOP;
 END LOOP;
 IF pg_column_size(fields)>524288 THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='history_response_budget_exceeded'; END IF;
 RETURN jsonb_build_object('schema_version',1,'item_version_id',version,'fields',fields);
END $$;

CREATE FUNCTION editorial.compare_preparation_item_versions(pid uuid,item uuid,left_version uuid,right_version uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE left_fields jsonb; right_fields jsonb; key text; before jsonb; after jsonb; changes jsonb:='[]';
BEGIN
 left_fields:=editorial.preparation_version_fields(pid,item,left_version)->'fields';
 right_fields:=editorial.preparation_version_fields(pid,item,right_version)->'fields';
 FOR key IN SELECT k FROM (SELECT jsonb_object_keys(left_fields) k UNION SELECT jsonb_object_keys(right_fields)) keys ORDER BY k LOOP
  before:=coalesce(left_fields->key,jsonb_build_object('key',key,'present',false));
  after:=coalesce(right_fields->key,jsonb_build_object('key',key,'present',false));
  IF before->'present' IS DISTINCT FROM after->'present' OR before->'present'='true'::jsonb AND before->'value' IS DISTINCT FROM after->'value' THEN
   changes:=changes||jsonb_build_array(jsonb_build_object('key',key,'label',coalesce(after->'label',before->'label'),
    'binding_id',coalesce(after->'binding_id',before->'binding_id'),'before',jsonb_build_object('present',before->'present','value',before->'value'),
    'after',jsonb_build_object('present',after->'present','value',after->'value'),
    'kind',CASE WHEN before->'present'='false'::jsonb THEN 'added' WHEN after->'present'='false'::jsonb THEN 'removed' ELSE 'changed' END));
  END IF;
 END LOOP;
 IF pg_column_size(changes)>524288 THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='history_response_budget_exceeded'; END IF;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'left_version_id',left_version,'right_version_id',right_version,'changes',changes);
END $$;



-- One serializer serves ordinary site edits and recovery; existing component proof is retained.
CREATE FUNCTION editorial.preparation_sites_body(body jsonb,sites jsonb,source_key text,note text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE site jsonb; previous jsonb; places jsonb:='[]'; historical jsonb; observation jsonb; service uuid;
BEGIN
 SELECT service_id INTO STRICT service FROM editorial.catalogue_cards c WHERE c.source_key=preparation_sites_body.source_key;
 FOR site IN SELECT v FROM jsonb_array_elements(sites) t(v) LOOP
  SELECT v INTO previous FROM jsonb_array_elements(coalesce(body->'places',jsonb_build_array(body->'place'))) t(v) WHERE v->>'component_id'=site->>'binding_id';
  IF previous IS NULL AND EXISTS(SELECT FROM governance.entity_revisions WHERE entity_id=service AND revision_id=(site->>'binding_version_id')::uuid) THEN
   historical:=editorial.revision_body((site->>'binding_version_id')::uuid);
   SELECT v INTO previous FROM jsonb_array_elements(coalesce(historical->'places',jsonb_build_array(historical->'place'))) t(v) WHERE v->>'component_id'=site->>'binding_id';
  END IF;
  IF previous IS NULL THEN
   observation:=editorial.record_observation('service',jsonb_build_object('place',jsonb_build_object('binding_id',site->'binding_id','location_id',site->'site_id')),'other',note);
   previous:=jsonb_build_object('evidence',jsonb_build_array(jsonb_build_object('assertion_id',observation->'place','role','supporting')));
  END IF;
  places:=places||jsonb_build_array(jsonb_strip_nulls(jsonb_build_object('component_id',site->'binding_id','location_id',site->'site_id',
   'location_revision_id',site->'site_version_id','specific',coalesce(site->'specific','{}'),'territory_id',previous->'territory_id',
   'area_description',previous->'area_description','evidence',previous->'evidence')));
 END LOOP;
 RETURN (body-'place')||jsonb_build_object('places',places);
END $$;
REVOKE ALL ON FUNCTION editorial.preparation_sites_body(jsonb,jsonb,text,text) FROM PUBLIC,egi_writer,egi_editorial;
CREATE OR REPLACE FUNCTION editorial.commit_preparation_sites(pid uuid,item uuid,expected uuid,sites jsonb,next_draft jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; member editorial.preparation_members; head editorial.preparation_work_versions;
 body jsonb; revision uuid:=gen_random_uuid(); places jsonb:='[]'; site jsonb; previous jsonb; n integer;
BEGIN
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 IF jsonb_typeof(sites)<>'array' OR jsonb_array_length(sites)>200 OR note IS NULL OR btrim(note)='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_owned_site_write'; END IF;
 IF context->>'target_kind'='derived' THEN
  sites:=editorial.normalise_private_sites(item,sites);
  SELECT v.* INTO STRICT head FROM editorial.preparation_work_heads h JOIN editorial.preparation_work_versions v USING(item_id,version_id)
   WHERE h.item_id=item FOR UPDATE OF h;
  IF head.version_id IS DISTINCT FROM expected THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_item_version_conflict'; END IF;
  INSERT INTO editorial.preparation_work_versions(version_id,item_id,version_number,parent_id,draft,actor_id,reason)
   VALUES(revision,item,head.version_number+1,expected,next_draft||jsonb_build_object('sites',sites),editorial.library_actor(),note);
  UPDATE editorial.preparation_work_heads SET version_id=revision WHERE item_id=item;
  RETURN jsonb_build_object('item_version_id',revision,'version',head.version_number+1);
 END IF;
 SELECT * INTO STRICT member FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF context->>'canonical_work_revision_id' IS DISTINCT FROM expected::text THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='canonical_item_head_conflict'; END IF;
 body:=editorial.revision_body(expected);
 body:=editorial.preparation_sites_body(body,sites,member.source_key,note);
 revision:=governance.save_revision('service',member.canonical_service_id,expected,(context->>'canonical_public_revision_id')::uuid,body,note);
 n:=editorial.catalogue_record(member.source_key,(context->>'item_version')::integer,revision,next_draft||jsonb_build_object('sites',sites),
  rkey,preparation.digest(jsonb_build_object('sites',sites,'draft',next_draft)), '{}'::jsonb);
 RETURN jsonb_build_object('item_version_id',revision,'version',n);
END $$;

CREATE FUNCTION editorial.preparation_recovery_geography_current(pid uuid,item uuid,dependencies jsonb)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE dependency jsonb; actual jsonb;
BEGIN
 FOR dependency IN SELECT value FROM jsonb_array_elements(dependencies) WHERE value->>'code'='geographic_origin' LOOP
  actual:=editorial.preparation_history_geography(pid,item,(dependency->>'source_version_id')::uuid,(dependency->>'binding_id')::uuid);
  IF actual IS DISTINCT FROM dependency->'facts' THEN RETURN false; END IF;
 END LOOP;
 RETURN true;
END $$;
REVOKE ALL ON FUNCTION editorial.preparation_recovery_geography_current(uuid,uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.read_preparation_recovery_preview(pid uuid,item uuid,id uuid)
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

CREATE FUNCTION editorial.prepare_preparation_recovery(pid uuid,item uuid,expected uuid,selection jsonb,rkey uuid)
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
REVOKE ALL ON FUNCTION editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid),editorial.read_preparation_recovery_preview(uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid),editorial.read_preparation_recovery_preview(uuid,uuid,uuid) TO egi_writer;


CREATE FUNCTION editorial.confirm_preparation_recovery(pid uuid,item uuid,expected uuid,id uuid,expected_digest text,note text,rkey uuid)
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
REVOKE ALL ON FUNCTION editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid) TO egi_writer;


CREATE FUNCTION editorial.read_preparation_recovery_origins(pid uuid,item uuid,version uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb;
BEGIN
 PERFORM editorial.read_preparation_item(pid,item,version);
 SELECT coalesce(jsonb_agg(jsonb_build_object('key',o.field_key,'version_id',o.source_version_id,'value_digest',o.value_digest,
   'present',o.present,'actor_id',o.actor_id,'author',a.display_name,'created_at',o.created_at,'receipt',o.receipt) ORDER BY o.field_key),'[]')
 INTO value FROM editorial.preparation_recovery_origins o JOIN governance.actors a USING(actor_id)
 WHERE o.preparation_id=pid AND o.item_id=item AND o.output_version_id=version;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'item_version_id',version,'origins',value);
END $$;

CREATE FUNCTION editorial.read_preparation_item_lineage(pid uuid,item uuid,version uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; current_item uuid:=item; origin editorial.preparation_item_origins; seen uuid[]:='{}';
 nodes jsonb:='[]'; available boolean; depth integer:=0; identity_rows jsonb;
BEGIN
 snapshot:=editorial.read_preparation_item(pid,item,version);
 LOOP
  SELECT * INTO origin FROM editorial.preparation_item_origins WHERE item_id=current_item;
  EXIT WHEN origin.item_id IS NULL;
  EXIT WHEN depth>=32 OR origin.parent_item_id=ANY(seen);
  seen:=array_append(seen,current_item);depth:=depth+1;available:=true;
  BEGIN
   PERFORM editorial.read_preparation_item(origin.parent_preparation_id,origin.parent_item_id,origin.parent_version_id);
  EXCEPTION WHEN no_data_found OR insufficient_privilege THEN available:=false; END;
  IF NOT available THEN
   nodes:=nodes||jsonb_build_array(jsonb_build_object('available',false,'label','Origine non accessibile','depth',depth));EXIT;
  END IF;
  nodes:=nodes||jsonb_build_array(jsonb_build_object('available',true,'preparation_id',origin.parent_preparation_id,
   'item_id',origin.parent_item_id,'version_id',origin.parent_version_id,'depth',depth,
   'href','/community/preparazioni/'||origin.parent_preparation_id::text||'?item='||origin.parent_item_id::text||'&version='||origin.parent_version_id::text));
  current_item:=origin.parent_item_id;
 END LOOP;
 SELECT coalesce(jsonb_agg(jsonb_build_object('decision_id',d.decision_id,'kept_item',d.kept_item,'retired_item',d.retired_item,
   'kept_version',d.kept_version,'retired_version',d.retired_version,'created_at',d.created_at,'reason',d.reason) ORDER BY d.created_at,d.decision_id),'[]')
 INTO identity_rows FROM editorial.preparation_identity_decisions d WHERE d.preparation_id=pid AND item IN(d.kept_item,d.retired_item);
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'item_version_id',snapshot->'item_version_id',
  'nodes',nodes,'truncated',depth>=32,'identity_decisions',identity_rows);
END $$;
REVOKE ALL ON FUNCTION editorial.read_preparation_recovery_origins(uuid,uuid,uuid),editorial.read_preparation_item_lineage(uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_recovery_origins(uuid,uuid,uuid),editorial.read_preparation_item_lineage(uuid,uuid,uuid) TO egi_writer;

REVOKE ALL ON FUNCTION editorial.list_preparation_item_versions(uuid,uuid,integer,integer),
 editorial.preparation_version_fields(uuid,uuid,uuid),editorial.compare_preparation_item_versions(uuid,uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.list_preparation_item_versions(uuid,uuid,integer,integer),
 editorial.preparation_version_fields(uuid,uuid,uuid),editorial.compare_preparation_item_versions(uuid,uuid,uuid,uuid) TO egi_writer;
COMMIT;
