-- Deploy egi_database:115_preparation_sites
-- Approved multisite owned bindings; no publication or source-record migration.
BEGIN;
ALTER TABLE data.service_places DROP CONSTRAINT service_places_pkey;
ALTER TABLE data.service_places ADD PRIMARY KEY(revision_id,component_id);
CREATE TABLE data.service_place_details (
 revision_id uuid NOT NULL, component_id uuid NOT NULL, entity_id uuid NOT NULL,
 location_revision_id uuid REFERENCES data.location_revisions,
 specific jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(specific)='object'),
 PRIMARY KEY(revision_id,component_id),
 FOREIGN KEY(revision_id,component_id) REFERENCES data.service_places(revision_id,component_id),
 FOREIGN KEY(revision_id,entity_id) REFERENCES governance.entity_revisions(revision_id,entity_id)
);
CREATE TRIGGER open_revision BEFORE INSERT ON data.service_place_details
 FOR EACH ROW EXECUTE FUNCTION governance.check_open_revision();
CREATE TRIGGER immutable BEFORE UPDATE OR DELETE ON data.service_place_details
 FOR EACH ROW EXECUTE FUNCTION governance.reject_mutation();

-- Shared CM grammar: absence inherits; a present empty array explicitly clears.
CREATE FUNCTION editorial.validate_site_fields(fields jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE pair record; row_value jsonb; allowed text[];
BEGIN
 IF jsonb_typeof(fields) IS DISTINCT FROM 'object' OR pg_column_size(fields)>131072 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_fields'; END IF;
 FOR pair IN SELECT * FROM jsonb_each(fields) LOOP
  IF pair.key='directions' THEN
   IF jsonb_typeof(pair.value)<>'string' OR length(pair.value#>>'{}')>4000 THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_directions'; END IF;
  ELSIF pair.key IN ('contacts','conditions','costs','prestations','schedules') THEN
   IF jsonb_typeof(pair.value)<>'array' OR jsonb_array_length(pair.value)>250 THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_collection'; END IF;
   allowed:=CASE pair.key
    WHEN 'contacts' THEN ARRAY['channel','display','literal','owner','purpose','scope_ref','value']
    WHEN 'conditions' THEN ARRAY['combination','scope','scope_ref','scope_uncertain','text','type']
    WHEN 'costs' THEN ARRAY['amount','currency','scope','scope_ref','state','text']
    WHEN 'prestations' THEN ARRAY['branch','category','code','label','prestation_id','scope_ref','search_terms','source_labels']
    WHEN 'schedules' THEN ARRAY['access_location','all_day','appointment_required','appointment_scope','audience','calendar_state',
     'constraints','contact_refs','intervals','mode_label','notes','partial_time','prestation_refs','review_state','scope',
     'scope_ref','shift','text','timezone','valid_from','valid_to'] END;
   FOR row_value IN SELECT value FROM jsonb_array_elements(pair.value) LOOP
    IF jsonb_typeof(row_value)<>'object' OR EXISTS(SELECT FROM jsonb_object_keys(row_value) k WHERE NOT k=ANY(allowed)) THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_component'; END IF;
   END LOOP;
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unknown_site_field'; END IF;
 END LOOP;
END $$;

CREATE FUNCTION governance.save_service_sites(rev uuid,owner uuid,kind text,body jsonb,evidence jsonb,note text)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE item jsonb; component uuid; decision uuid; site_revision uuid; site uuid;
BEGIN
 IF NOT body ? 'places' THEN RETURN; END IF;
 IF body->'place' IS NOT NULL AND body->'place'<>'null'::jsonb OR jsonb_typeof(body->'places')<>'array'
  OR jsonb_array_length(body->'places')>200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_owned_sites'; END IF;
 FOR item IN SELECT value FROM jsonb_array_elements(body->'places') LOOP
  IF jsonb_typeof(item)<>'object' OR EXISTS(SELECT FROM jsonb_object_keys(item) k
   WHERE k NOT IN ('component_id','location_id','location_revision_id','territory_id','area_description','evidence','specific')) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unknown_owned_site_field'; END IF;
  PERFORM editorial.validate_site_fields(coalesce(item->'specific','{}'));
  component:=governance.owned_component(owner,'place',(item->>'component_id')::uuid);
  site:=(item->>'location_id')::uuid;
  site_revision:=(item->>'location_revision_id')::uuid;
  IF site IS NOT NULL THEN
   IF site_revision IS NULL THEN SELECT revision_id INTO site_revision FROM governance.working_heads WHERE entity_id=site; END IF;
   IF NOT EXISTS(SELECT FROM data.location_revisions WHERE entity_id=site AND revision_id=site_revision) THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='site_revision_mismatch'; END IF;
  ELSIF site_revision IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='site_revision_without_site'; END IF;
  decision:=governance.select_value(rev,owner,'place',component,coalesce(item->'evidence',evidence),note);
  INSERT INTO data.service_places(revision_id,entity_id,component_id,location_id,territory_id,area_description_content_id,value_decision_id)
   VALUES(rev,owner,component,site,(item->>'territory_id')::uuid,
    governance.bind_original(rev,owner,'area_description',item->>'area_description',body->>'original_language',component),decision);
  INSERT INTO data.service_place_details VALUES(rev,component,owner,site_revision,coalesce(item->'specific','{}'));
 END LOOP;
END $$;
INSERT INTO governance.revision_extensions VALUES('95_service_sites',ARRAY['service'],ARRAY['places'],
 'governance.save_service_sites(uuid,uuid,text,jsonb,jsonb,text)'::regprocedure,ARRAY['data.service_place_details']);

-- Read back the complete owned aggregate, never the first site of a multisite service.
ALTER FUNCTION editorial.revision_body(uuid) RENAME TO revision_body_before_sites;
REVOKE ALL ON FUNCTION editorial.revision_body_before_sites(uuid) FROM PUBLIC,egi_editorial,egi_writer;
CREATE FUNCTION editorial.revision_body(revision uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE body jsonb; sites jsonb;
BEGIN
 body:=editorial.revision_body_before_sites(revision);
 IF EXISTS(SELECT FROM data.service_revisions WHERE revision_id=revision) AND
  ((SELECT count(*) FROM data.service_places WHERE revision_id=revision)<>1 OR EXISTS(SELECT FROM data.service_place_details WHERE revision_id=revision)) THEN
  SELECT coalesce(jsonb_agg(editorial.present(jsonb_build_object('component_id',p.component_id,'location_id',p.location_id,
    'location_revision_id',d.location_revision_id,'territory_id',p.territory_id,'area_description',c.original_text,
    'specific',coalesce(d.specific,'{}'),'evidence',coalesce((SELECT jsonb_agg(jsonb_build_object('assertion_id',e.assertion_id,'role',e.evidence_role))
     FROM governance.value_evidence e WHERE e.value_decision_id=p.value_decision_id),'[]'))) ORDER BY p.component_id),'[]')
   INTO sites FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
   LEFT JOIN i18n.content_units c ON c.content_id=p.area_description_content_id WHERE p.revision_id=revision;
  body:=(body-'place')||jsonb_build_object('places',sites);
 END IF;
 RETURN body;
END $$;

-- Previous resolver is retained privately, with ambiguity rejected rather than LIMIT 1.
ALTER FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text) RENAME TO resolve_item_before_sites;
REVOKE ALL ON FUNCTION editorial.resolve_item_before_sites(uuid,uuid,uuid,text) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.resolve_preparation_item(pid uuid,item uuid,expected_version uuid,cap text DEFAULT 'read')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 result:=editorial.resolve_item_before_sites(pid,item,expected_version,cap);
 IF result->>'target_kind'='root' AND (SELECT count(*) FROM data.service_places WHERE revision_id=(result->>'item_version_id')::uuid)>1 THEN
  result:=(result-ARRAY['location_id','location_work_revision_id','location_public_revision_id'])||
   jsonb_build_object('location_id',NULL,'location_work_revision_id',NULL,'location_public_revision_id',NULL,'selection_required',true);
 END IF;
 RETURN result;
END $$;

ALTER FUNCTION editorial.read_preparation_item(uuid,uuid,uuid) RENAME TO read_item_before_sites;
REVOKE ALL ON FUNCTION editorial.read_item_before_sites(uuid,uuid,uuid) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.read_preparation_sites(pid uuid,item uuid,version uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; common jsonb; sites jsonb; row_value jsonb; output jsonb:='[]'; private boolean;
 key text; inherited jsonb; target_version uuid; original_binding uuid; original_site uuid;
BEGIN
 snapshot:=editorial.read_item_before_sites(pid,item,version);
 private:=snapshot->>'source_key' IS NULL;
 target_version:=(snapshot->>'item_version_id')::uuid;
 SELECT coalesce(jsonb_object_agg(k,coalesce(snapshot#>ARRAY['draft','edits',k],snapshot#>ARRAY['original','r2_detail',k],
  CASE WHEN k='directions' THEN '""'::jsonb ELSE '[]'::jsonb END)),'{}') INTO common
  FROM unnest(ARRAY['schedules','prestations','contacts','conditions','costs','directions']) k;
 IF private THEN
  sites:=coalesce(snapshot#>'{draft,sites}','[]');
 ELSE
  SELECT coalesce(jsonb_agg(jsonb_build_object('binding_id',p.component_id,'binding_version_id',p.revision_id,
    'site_id',coalesce(p.location_id,p.component_id),'site_version_id',coalesce(l.revision_id,p.revision_id),'target_kind','root','location_id',p.location_id,'site_kind',CASE WHEN p.location_id IS NULL THEN 'area' ELSE 'physical' END,
    'addresses',coalesce((SELECT jsonb_agg(jsonb_build_object('address_id',x.component_id,'formatted',x.formatted,'line1',x.line1,
      'locality',x.locality,'country_code',x.country_code,'postal_code',x.postal_code,'administrative_area',x.administrative_area) ORDER BY x.component_id) FROM data.addresses x WHERE x.revision_id=l.revision_id),'[]'),
    'label',coalesce(n.original_text,a.formatted,area.original_text,''),'address',coalesce(a.formatted,area.original_text,''),
    'specific',coalesce(d.specific,'{}'),'geography',jsonb_build_object('state',CASE WHEN l.latitude IS NULL THEN 'missing' ELSE 'to_verify' END,
     'latitude',l.latitude,'longitude',l.longitude,'valid',false),'source_only',false) ORDER BY p.component_id),'[]')
   INTO sites FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
   LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
   LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
   LEFT JOIN i18n.content_units n ON n.content_id=l.name_content_id
   LEFT JOIN i18n.content_units area ON area.content_id=p.area_description_content_id
   LEFT JOIN LATERAL(SELECT formatted FROM data.addresses WHERE revision_id=l.revision_id ORDER BY component_id LIMIT 1) a ON true
   WHERE p.revision_id=target_version;
 END IF;
 IF jsonb_typeof(sites)<>'array' OR jsonb_array_length(sites)>200 THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid_owned_site_snapshot'; END IF;
 FOR row_value IN SELECT value FROM jsonb_array_elements(sites) LOOP
  IF private AND (row_value->>'target_kind' IS DISTINCT FROM 'derived' OR row_value->>'owner_item_id' IS DISTINCT FROM item::text) THEN
   original_binding:=(row_value->>'binding_id')::uuid; original_site:=(row_value->>'site_id')::uuid;
   row_value:=(row_value-ARRAY['binding_id','site_id','binding_version_id','site_version_id'])||jsonb_build_object(
    'binding_id',md5(item::text||':binding:'||original_binding::text)::uuid,
    'site_id',md5(item::text||':site:'||coalesce(original_site::text,original_binding::text))::uuid,
    'binding_version_id',md5(item::text||':binding-version:'||coalesce(row_value->>'binding_version_id',target_version::text)||original_binding::text)::uuid,
    'site_version_id',md5(item::text||':site-version:'||coalesce(row_value->>'site_version_id',target_version::text)||coalesce(original_site::text,original_binding::text))::uuid,
    'target_kind','derived','owner_item_id',item,'location_id',NULL,'addresses',coalesce((SELECT jsonb_agg((a-'address_id')||jsonb_build_object('address_id',md5(item::text||':address:'||(a->>'address_id'))::uuid)) FROM jsonb_array_elements(coalesce(row_value->'addresses','[]')) a),'[]'),'origin',jsonb_build_object('binding_id',original_binding,'site_id',original_site),
    'geography',(coalesce(row_value->'geography','{}')-ARRAY['decision_id','review_id','actor_id'])||jsonb_build_object(
     'state',CASE WHEN row_value#>>'{geography,latitude}' IS NULL THEN 'missing' ELSE 'to_verify' END,'valid',false));
  END IF;
  SELECT coalesce(jsonb_agg(k ORDER BY k),'[]') INTO inherited FROM jsonb_object_keys(common) k WHERE NOT coalesce(row_value->'specific','{}') ? k;
  output:=output||jsonb_build_array(row_value||jsonb_build_object('effective',common||coalesce(row_value->'specific','{}'),'inherited_keys',inherited));
 END LOOP;
 RETURN jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'item_version_id',target_version,
  'target_kind',CASE WHEN private THEN 'derived' ELSE 'root' END,'common',common,'sites',output,'selection_required',jsonb_array_length(output)>0);
END $$;
CREATE FUNCTION editorial.read_preparation_item(pid uuid,item uuid,version_id uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; sites jsonb;
BEGIN
 snapshot:=editorial.read_item_before_sites(pid,item,version_id);
 sites:=editorial.read_preparation_sites(pid,item,(snapshot->>'item_version_id')::uuid);
 RETURN snapshot||jsonb_build_object('site_context',sites,'draft',coalesce(snapshot->'draft','{}')||jsonb_build_object('sites',sites->'sites'));
END $$;
CREATE FUNCTION editorial.resolve_preparation_site(pid uuid,item uuid,expected_item_version uuid,binding uuid,
 expected_binding_version uuid,expected_site_version uuid,cap text DEFAULT 'read') RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE item_context jsonb; sites jsonb; site jsonb;
BEGIN
 item_context:=editorial.resolve_preparation_item(pid,item,expected_item_version,cap);
 IF binding IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_selection_required'; END IF;
 sites:=editorial.read_preparation_sites(pid,item,(item_context->>'item_version_id')::uuid);
 SELECT value INTO site FROM jsonb_array_elements(sites->'sites') WHERE value->>'binding_id'=binding::text;
 IF site IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_site_not_found'; END IF;
 IF cap<>'read' AND (expected_binding_version IS NULL OR expected_site_version IS NULL)
  OR expected_binding_version IS NOT NULL AND (site->>'binding_version_id')::uuid IS DISTINCT FROM expected_binding_version
  OR expected_site_version IS NOT NULL AND (site->>'site_version_id')::uuid IS DISTINCT FROM expected_site_version THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_site_version_conflict'; END IF;
 PERFORM set_config('egi.selected_site_binding',binding::text,true);
 RETURN (item_context-ARRAY['location_id','location_work_revision_id','location_public_revision_id','geographical_body'])||
  jsonb_build_object('binding_id',binding,'binding_version_id',site->'binding_version_id','site_id',site->'site_id',
   'site_version_id',site->'site_version_id','site',site,
   'location_id',CASE WHEN site->>'target_kind'='root' THEN site->'location_id' ELSE 'null'::jsonb END,
   'location_work_revision_id',CASE WHEN site->>'target_kind'='root' THEN site->'site_version_id' ELSE 'null'::jsonb END,
   'location_public_revision_id',CASE WHEN site->>'target_kind'='root' THEN to_jsonb((SELECT revision_id FROM governance.published_heads WHERE entity_id=(site->>'site_id')::uuid)) ELSE 'null'::jsonb END,
   'context',jsonb_build_object('geographical_body',coalesce(site->'geography','{}')||jsonb_build_object('address',site->'address','addresses',coalesce(site->'addresses','[]'),
    'address_fingerprint',preparation.digest(jsonb_build_object('address',site->'address')))));
END $$;


-- The service snapshot is the atomic writer boundary for original and derived work.
CREATE FUNCTION editorial.commit_preparation_sites(pid uuid,item uuid,expected uuid,sites jsonb,next_draft jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; member editorial.preparation_members; head editorial.preparation_work_versions;
 body jsonb; revision uuid:=gen_random_uuid(); places jsonb:='[]'; site jsonb; previous jsonb; n integer;
BEGIN
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 IF jsonb_typeof(sites)<>'array' OR jsonb_array_length(sites)>200 OR note IS NULL OR btrim(note)='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_owned_site_write'; END IF;
 IF context->>'target_kind'='derived' THEN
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
 FOR site IN SELECT value FROM jsonb_array_elements(sites) LOOP
  SELECT value INTO previous FROM jsonb_array_elements(coalesce(body->'places',jsonb_build_array(body->'place')))
   WHERE value->>'component_id'=site->>'binding_id';
  places:=places||jsonb_build_array(jsonb_strip_nulls(jsonb_build_object('component_id',site->'binding_id',
   'location_id',site->'site_id','location_revision_id',site->'site_version_id','specific',coalesce(site->'specific','{}'),
   'territory_id',previous->'territory_id','area_description',previous->'area_description',
   'evidence',coalesce(previous->'evidence',jsonb_build_array(jsonb_build_object('assertion_id',
     (SELECT assertion_id FROM editorial.catalogue_cards WHERE source_key=member.source_key),'role','supporting'))))));
 END LOOP;
 body:=(body-'place')||jsonb_build_object('places',places);
 revision:=governance.save_revision('service',member.canonical_service_id,expected,(context->>'canonical_public_revision_id')::uuid,body,note);
 n:=editorial.catalogue_record(member.source_key,(context->>'item_version')::integer,revision,next_draft||jsonb_build_object('sites',sites),
  rkey,preparation.digest(jsonb_build_object('sites',sites,'draft',next_draft)), '{}'::jsonb);
 RETURN jsonb_build_object('item_version_id',revision,'version',n);
END $$;
REVOKE ALL ON FUNCTION editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid) FROM PUBLIC,egi_writer,egi_editorial;

-- Receipts retain old heads, but never retain revoked capabilities.
CREATE FUNCTION editorial.authorize_site_receipt(pid uuid,item uuid,value jsonb) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE target jsonb; current_item jsonb;
BEGIN
 FOR target IN SELECT v FROM jsonb_array_elements(coalesce(value->'affected',jsonb_build_array(jsonb_build_object('preparation_id',pid,'item_id',item)))) t(v) LOOP
  PERFORM editorial.library_authorize((target->>'preparation_id')::uuid,'edit',true);
  current_item:=editorial.read_item_before_sites((target->>'preparation_id')::uuid,(target->>'item_id')::uuid,NULL);
  IF coalesce(current_item->>'item_state','active')<>'active' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='preparation_item_read_only'; END IF;
 END LOOP;
END $$;
REVOKE ALL ON FUNCTION editorial.authorize_site_receipt(uuid,uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.save_preparation_sites(pid uuid,item uuid,expected_item_version uuid,operations jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; snapshot jsonb; envelope jsonb; sites jsonb; operation jsonb; selected jsonb; changed jsonb;
 body jsonb; replay jsonb; result jsonb; binding uuid; version uuid; site uuid; draft jsonb; seen uuid[]:='{}'; private boolean; observed jsonb;
BEGIN
 PERFORM editorial.library_actor(); PERFORM governance.lock_operation(); PERFORM editorial.library_authorize(pid,'edit',true);
 body:=jsonb_build_object('item_id',item,'expected_item_version',expected_item_version,'operations',operations,'reason',note);
 replay:=editorial.library_replay(pid,'sites_save',body,rkey); IF replay IS NOT NULL THEN
  PERFORM editorial.authorize_site_receipt(pid,item,replay); RETURN replay; END IF;
 context:=editorial.resolve_preparation_item(pid,item,expected_item_version,'edit');
 private:=context->>'target_kind'='derived';
 snapshot:=editorial.read_item_before_sites(pid,item,expected_item_version);
 envelope:=editorial.read_preparation_sites(pid,item,expected_item_version); sites:=envelope->'sites';draft:=snapshot->'draft';
 IF jsonb_typeof(operations) IS DISTINCT FROM 'array' OR jsonb_array_length(operations) NOT BETWEEN 1 AND 200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_operations'; END IF;
 FOR operation IN SELECT value FROM jsonb_array_elements(operations) LOOP
  IF jsonb_typeof(operation)<>'object' OR operation->>'op' IS NULL OR operation->>'op' NOT IN ('add','update','remove')
   OR EXISTS(SELECT FROM jsonb_object_keys(operation) k WHERE k NOT IN ('op','binding_id','binding_version_id','site_version_id','label','address','specific')) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_operation'; END IF;
  binding:=(operation->>'binding_id')::uuid;
  IF binding IS NULL OR binding=ANY(seen) THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_operation_identity_required'; END IF;
  seen:=array_append(seen,binding);
  SELECT value INTO selected FROM jsonb_array_elements(sites) WHERE value->>'binding_id'=binding::text;
  IF operation->>'op'='add' THEN
   IF selected IS NOT NULL OR EXISTS(SELECT FROM data.components WHERE component_id=binding) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='site_binding_already_exists'; END IF;
   selected:=jsonb_build_object('binding_id',binding,'specific','{}'::jsonb,'target_kind',context->>'target_kind','source_only',false);
  ELSE
   IF selected IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_site_not_found'; END IF;
   IF operation->>'binding_version_id' IS NULL OR operation->>'site_version_id' IS NULL
    OR operation->>'binding_version_id' IS DISTINCT FROM selected->>'binding_version_id'
    OR operation->>'site_version_id' IS DISTINCT FROM selected->>'site_version_id' THEN
    RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='preparation_site_version_conflict'; END IF;
  END IF;
  IF operation->>'op'<>'remove' THEN
   IF operation ? 'specific' THEN PERFORM editorial.validate_site_fields(operation->'specific'); END IF;
   IF operation ? 'label' AND (jsonb_typeof(operation->'label')<>'string' OR length(operation->>'label')>1000)
    OR operation ? 'address' AND (jsonb_typeof(operation->'address')<>'string' OR length(operation->>'address')>4000) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_text'; END IF;
   changed:=selected||(operation-ARRAY['op','binding_version_id','site_version_id']);
   changed:=changed||jsonb_build_object('binding_version_id',gen_random_uuid());
   IF operation->>'op'='add' OR operation ? 'address' AND operation->>'address' IS DISTINCT FROM selected->>'address' THEN
    IF nullif(btrim(operation->>'address'),'') IS NULL THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='new_site_address_required'; END IF;
    IF private THEN site:=gen_random_uuid();version:=gen_random_uuid();
    ELSE
     observed:=editorial.record_observation('location',jsonb_build_object('address',operation->>'address','coordinate_state','unknown'),'other',note);
     version:=governance.save_revision('location',NULL,NULL,NULL,jsonb_build_object('location_kind','address','coordinate_state','unknown',
      'name',coalesce(operation->>'label',operation->>'address'),'original_language','it',
      'addresses',jsonb_build_array(jsonb_build_object('formatted',operation->>'address','line1',operation->>'address')),
      'evidence',jsonb_build_object('record',jsonb_build_array(jsonb_build_object('assertion_id',observed->'address','role','supporting')))),note);
     SELECT entity_id INTO site FROM data.location_revisions WHERE revision_id=version;
    END IF;
    changed:=(changed-ARRAY['effective','inherited_keys'])||jsonb_build_object('site_id',site,'site_version_id',version,
     'addresses',jsonb_build_array(jsonb_build_object('address_id',CASE WHEN private THEN gen_random_uuid() ELSE (SELECT component_id FROM data.addresses WHERE revision_id=version ORDER BY component_id LIMIT 1) END,'formatted',operation->>'address','line1',operation->>'address')),'location_id',CASE WHEN private THEN NULL ELSE site END,
     'geography',jsonb_build_object('state','missing','latitude',NULL,'longitude',NULL,'valid',false));
   END IF;
  END IF;
  SELECT coalesce(jsonb_agg(value ORDER BY value->>'binding_id'),'[]') INTO sites FROM jsonb_array_elements(sites) WHERE value->>'binding_id'<>binding::text;
  IF operation->>'op'<>'remove' THEN sites:=sites||jsonb_build_array(changed); END IF;
 END LOOP;
 result:=editorial.commit_preparation_sites(pid,item,expected_item_version,sites,draft,note,rkey);
 RETURN editorial.library_receipt(pid,'sites_save',body,rkey,result||jsonb_build_object('schema_version',1,'preparation_id',pid,'item_id',item,'receipt',rkey));
END $$;

CREATE FUNCTION editorial.read_preparation_site_impact(pid uuid,item uuid,expected_item_version uuid,binding uuid,
 expected_binding_version uuid,expected_site_version uuid,scope text DEFAULT 'single') RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; row_value record; targets jsonb:='[]'; current jsonb; target jsonb;
BEGIN
 IF scope IS NULL OR scope NOT IN ('single','shared') THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_scope'; END IF;
 context:=editorial.resolve_preparation_site(pid,item,expected_item_version,binding,expected_binding_version,expected_site_version,'edit');
 IF context->>'target_kind'='derived' OR scope='single' THEN
  targets:=jsonb_build_array(jsonb_build_object('preparation_id',pid,'item_id',item,'service_id',context->'canonical_service_id',
   'item_version_id',context->'item_version_id','binding_id',binding,'binding_version_id',context->'binding_version_id',
   'site_id',context->'site_id','site_version_id',context->'site_version_id','service_work_revision_id',context->'canonical_work_revision_id',
   'service_public_revision_id',context->'canonical_public_revision_id','site_public_revision_id',context->'location_public_revision_id','site_work_revision_id',
    (SELECT revision_id FROM governance.working_heads WHERE entity_id=(context->>'site_id')::uuid)));
 ELSE
  FOR row_value IN SELECT p.*,m.preparation_id,m.item_id,h.revision_id AS work_revision,
    published.revision_id AS public_revision FROM governance.working_heads h
    JOIN data.service_places p ON p.revision_id=h.revision_id
    LEFT JOIN editorial.preparation_members m ON m.canonical_service_id=p.entity_id AND m.source_key IS NOT NULL
    LEFT JOIN governance.published_heads published ON published.entity_id=p.entity_id
    WHERE p.location_id=(context->>'site_id')::uuid ORDER BY p.entity_id,p.component_id LOOP
   IF row_value.preparation_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='shared_site_scope_unavailable'; END IF;
   PERFORM editorial.library_authorize(row_value.preparation_id,'edit');
   current:=editorial.read_preparation_sites(row_value.preparation_id,row_value.item_id);
   IF current->>'item_version_id'<>row_value.work_revision::text THEN
    RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='shared_site_head_conflict'; END IF;
   SELECT value INTO target FROM jsonb_array_elements(current->'sites') WHERE value->>'binding_id'=row_value.component_id::text;
   targets:=targets||jsonb_build_array(jsonb_build_object('preparation_id',row_value.preparation_id,'item_id',row_value.item_id,
    'service_id',row_value.entity_id,'item_version_id',current->'item_version_id','binding_id',row_value.component_id,
    'binding_version_id',target->'binding_version_id','site_id',target->'site_id','site_version_id',target->'site_version_id',
    'service_work_revision_id',row_value.work_revision,'service_public_revision_id',row_value.public_revision,
    'site_public_revision_id',context->'location_public_revision_id','site_work_revision_id',
    (SELECT revision_id FROM governance.working_heads WHERE entity_id=(context->>'site_id')::uuid)));
  END LOOP;
 END IF;
 RETURN jsonb_build_object('schema_version',1,'scope',scope,'selected_binding_id',binding,'targets',targets,
  'requires_detachment',context->>'target_kind'='root' AND scope='single' AND (SELECT count(*) FROM data.service_places p JOIN governance.working_heads h USING(entity_id,revision_id) WHERE p.location_id=(context->>'site_id')::uuid)>1);
END $$;

REVOKE ALL ON FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid),
 editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid),
 editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text) TO egi_writer;


-- Rekey all component references when detaching an owned location aggregate.
CREATE FUNCTION editorial.remap_site_components(value jsonb,mapping jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb;
BEGIN
 CASE jsonb_typeof(value)
 WHEN 'object' THEN SELECT coalesce(jsonb_object_agg(key,editorial.remap_site_components(v,mapping)),'{}') INTO result FROM jsonb_each(value) t(key,v);
 WHEN 'array' THEN SELECT coalesce(jsonb_agg(editorial.remap_site_components(v,mapping) ORDER BY n),'[]') INTO result FROM jsonb_array_elements(value) WITH ORDINALITY t(v,n);
 WHEN 'string' THEN result:=coalesce(mapping->(value#>>'{}'),value);
 ELSE result:=value; END CASE;
 RETURN result;
END $$;
CREATE FUNCTION editorial.validate_site_geography(changes jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE allowed text[]:=ARRAY['schema_version','decision_id','review_id','state','latitude','longitude','precision','method','directions','banner','useful','verification_intent','reason'];
BEGIN
 IF jsonb_typeof(changes) IS DISTINCT FROM 'object'
  OR changes->'schema_version' IS DISTINCT FROM '1'::jsonb OR NOT changes ?& ARRAY['decision_id','review_id','state','verification_intent','reason']
  OR EXISTS(SELECT FROM jsonb_object_keys(changes) k WHERE NOT k=ANY(allowed))
  OR nullif(btrim(changes->>'reason'),'') IS NULL OR jsonb_typeof(changes->'verification_intent')<>'boolean'
  OR changes->>'state' IS NULL OR changes->>'state' NOT IN ('missing','to_verify','discordant','accepted_exact','accepted_approximate') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_staged_geography'; END IF;
 PERFORM (changes->>'decision_id')::uuid,(changes->>'review_id')::uuid;
 IF nullif(changes->>'decision_id','') IS NULL OR nullif(changes->>'review_id','') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_geography_reference_required'; END IF;
 IF (changes->>'latitude' IS NULL) IS DISTINCT FROM (changes->>'longitude' IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_coordinate_pair_required'; END IF;
 IF changes->>'latitude' IS NOT NULL AND (jsonb_typeof(changes->'latitude')<>'number'
  OR jsonb_typeof(changes->'longitude')<>'number' OR NOT ((changes->>'latitude')::float8 BETWEEN -90 AND 90
  AND (changes->>'longitude')::float8 BETWEEN -180 AND 180)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_staged_coordinate'; END IF;
 IF changes->>'state' IN ('accepted_exact','accepted_approximate') AND
  (changes->>'latitude' IS NULL OR nullif(btrim(changes->>'method'),'') IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_point_method_required'; END IF;
 IF changes->>'state'='accepted_exact' AND (changes->>'precision' IS NULL OR changes->>'precision' NOT IN ('entrance','civic')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_exact_precision_required'; END IF;
 IF changes->>'state'='accepted_approximate' AND (changes->'useful' IS DISTINCT FROM 'true'::jsonb
  OR nullif(btrim(changes->>'directions'),'') IS NULL OR changes->>'precision' IS NULL OR changes->>'precision' NOT IN ('civic_estimate','street','square')
  OR changes->>'banner' IS DISTINCT FROM (CASE WHEN changes->>'precision'='civic_estimate' THEN 'approssimazione al civico' ELSE 'app. sulla via' END)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='staged_approximation_consent_required'; END IF;

END $$;
CREATE FUNCTION editorial.write_preparation_site_geography(pid uuid,item uuid,expected_item_version uuid,binding uuid,
 expected_binding_version uuid,expected_site_version uuid,scope text,expected_impact jsonb,changes jsonb,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb; impact jsonb; body jsonb; replay jsonb; result jsonb; target jsonb; selected jsonb;
 sites jsonb; patched jsonb; draft jsonb; geography jsonb; site_body jsonb; mapping jsonb:='{}'; address_map jsonb:='{}';
 site uuid; site_version uuid; work uuid; public_head uuid; affected jsonb:='[]'; saved jsonb; group_value record; observed jsonb; point_support jsonb;
BEGIN
 PERFORM editorial.library_actor(); PERFORM governance.lock_operation(); PERFORM editorial.library_authorize(pid,'edit',true);
 body:=jsonb_build_object('item_id',item,'expected_item_version',expected_item_version,'binding_id',binding,
  'binding_version_id',expected_binding_version,'site_version_id',expected_site_version,'scope',scope,'expected_impact',expected_impact,'changes',changes);
 replay:=editorial.library_replay(pid,'site_geography',body,rkey); IF replay IS NOT NULL THEN
  PERFORM editorial.authorize_site_receipt(pid,item,replay); RETURN replay; END IF;
 context:=editorial.resolve_preparation_site(pid,item,expected_item_version,binding,expected_binding_version,expected_site_version,'edit');
 impact:=editorial.read_preparation_site_impact(pid,item,expected_item_version,binding,expected_binding_version,expected_site_version,scope);
 IF expected_impact IS DISTINCT FROM impact THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_impact_changed'; END IF;
 PERFORM editorial.validate_site_geography(changes);
 geography:=(changes-'reason')||jsonb_build_object('actor_id',editorial.library_actor(),'applied_from_version',expected_item_version,
   'address_fingerprint',context#>'{context,geographical_body,address_fingerprint}');
 IF context->>'target_kind'='derived' THEN
  site:=(context->>'site_id')::uuid;site_version:=gen_random_uuid();
 ELSE
  work:=(impact#>>'{targets,0,site_work_revision_id}')::uuid;
  public_head:=(context->>'location_public_revision_id')::uuid;
  IF work IS DISTINCT FROM expected_site_version THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='site_head_changed'; END IF;
  site_body:=editorial.revision_body(expected_site_version)-'selected_geocoding_result_id';
  IF (impact->>'requires_detachment')::boolean THEN
   SELECT coalesce(jsonb_object_agg(component_id::text,gen_random_uuid()),'{}') INTO mapping FROM data.components WHERE owner_entity_id=(context->>'site_id')::uuid;
   SELECT coalesce(jsonb_object_agg(component_id::text,mapping->(component_id::text)),'{}') INTO address_map FROM data.addresses WHERE revision_id=expected_site_version;
   site_body:=editorial.remap_site_components(site_body,mapping);site:=NULL;work:=NULL;public_head:=NULL;
  ELSE site:=(context->>'site_id')::uuid; END IF;
  site_body:=site_body||jsonb_build_object('latitude',changes->'latitude','longitude',changes->'longitude',
    'coordinate_state',CASE WHEN changes->>'latitude' IS NULL THEN 'unknown' ELSE 'known' END);
  -- Adoption is a new editorial assertion, never evidence inherited from an old point.
  -- Journal references describe the act; no provider request or civic verification occurs here.
  observed:=editorial.record_observation('location',jsonb_build_object('latitude',changes->'latitude','longitude',changes->'longitude',
   'coordinate_state',site_body->'coordinate_state','geographic_decision_id',changes->'decision_id','geographic_review_id',changes->'review_id'),'other',changes->>'reason');
  point_support:=jsonb_build_array(jsonb_build_object('assertion_id',observed->'latitude','role','supporting'),jsonb_build_object('assertion_id',observed->'longitude','role','supporting'));
  site_body:=jsonb_set(site_body,'{evidence}',coalesce(site_body->'evidence','{}')||jsonb_build_object('coordinates',point_support,
   'latitude',point_support,'longitude',point_support,'coordinate_state',jsonb_build_array(jsonb_build_object('assertion_id',observed->'coordinate_state','role','supporting'))));
  site_version:=governance.save_revision('location',site,work,public_head,site_body,changes->>'reason');
  SELECT entity_id INTO site FROM data.location_revisions WHERE revision_id=site_version;
 END IF;
 -- Group all selected links of the same item into one new work version.
 FOR group_value IN SELECT (value->>'preparation_id')::uuid AS pid,(value->>'item_id')::uuid AS item,
   (value->>'item_version_id')::uuid AS version,jsonb_agg(value) AS targets
   FROM jsonb_array_elements(impact->'targets') GROUP BY 1,2,3 ORDER BY 1,2 LOOP
  sites:=editorial.read_preparation_sites(group_value.pid,group_value.item,group_value.version)->'sites';
  patched:='[]';
  FOR selected IN SELECT value FROM jsonb_array_elements(sites) LOOP
   IF EXISTS(SELECT FROM jsonb_array_elements(group_value.targets) t WHERE t->>'binding_id'=selected->>'binding_id') THEN
    selected:=(selected-ARRAY['effective','inherited_keys'])||jsonb_build_object('site_id',site,'site_version_id',site_version,
     'binding_version_id',gen_random_uuid(),'geography',geography);
   END IF;
   patched:=patched||jsonb_build_array(selected);
  END LOOP;
  draft:=editorial.read_item_before_sites(group_value.pid,group_value.item,group_value.version)->'draft';
  saved:=editorial.commit_preparation_sites(group_value.pid,group_value.item,group_value.version,patched,draft,changes->>'reason',
   CASE WHEN group_value.item=item THEN rkey ELSE gen_random_uuid() END);
  FOR target IN SELECT value FROM jsonb_array_elements(group_value.targets) LOOP
   SELECT value INTO selected FROM jsonb_array_elements(editorial.read_preparation_sites(group_value.pid,group_value.item,(saved->>'item_version_id')::uuid)->'sites')
    WHERE value->>'binding_id'=target->>'binding_id';
   affected:=affected||jsonb_build_array(jsonb_build_object('preparation_id',group_value.pid,'item_id',group_value.item,
    'service_id',target->'service_id','item_version_id',saved->'item_version_id','binding_id',selected->'binding_id',
    'binding_version_id',selected->'binding_version_id','site_id',site,'site_version_id',site_version,
    'service_work_revision_id',CASE WHEN context->>'target_kind'='root' THEN saved->'item_version_id' ELSE 'null'::jsonb END,
    'service_public_revision_id',target->'service_public_revision_id','site_work_revision_id',CASE WHEN context->>'target_kind'='root' THEN to_jsonb(site_version) ELSE 'null'::jsonb END,
    'site_public_revision_id',to_jsonb(public_head)));
   IF group_value.item=item AND selected->>'binding_id'=binding::text THEN result:=saved||selected; END IF;
  END LOOP;
 END LOOP;
 RETURN editorial.library_receipt(pid,'site_geography',body,rkey,
  (result-ARRAY['effective','specific','inherited_keys'])||jsonb_build_object('schema_version',1,'receipt',rkey,'affected',affected,'address_id_map',address_map));
END $$;
REVOKE ALL ON FUNCTION editorial.remap_site_components(jsonb,jsonb),editorial.validate_site_geography(jsonb),
 editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid) FROM PUBLIC,egi_writer,egi_editorial;

CREATE OR REPLACE FUNCTION editorial.local_geographic_actor(location uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; bound editorial.local_request_context; context jsonb; session editorial.local_sessions; selected text; selected_site jsonb;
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
 selected:=nullif(current_setting('egi.selected_site_binding',true),'');
 IF selected IS NOT NULL THEN
  SELECT value INTO selected_site FROM jsonb_array_elements(editorial.read_preparation_sites(bound.preparation_id,bound.item_id)->'sites')
   WHERE value->>'binding_id'=selected;
  IF selected_site IS NULL THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_target_denied'; END IF;
  context:=context||jsonb_build_object('location_id',selected_site->'location_id');
 END IF;
 IF ((writing OR location IS NOT NULL) AND (context->>'canonical_write_allowed'='false' OR context->>'source_key' IS NULL))
  OR (location IS NOT NULL AND (context->>'location_id')::uuid IS DISTINCT FROM location) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_target_denied'; END IF;
 RETURN actor;
END $$;

REVOKE ALL ON TABLE data.service_place_details FROM PUBLIC,egi_writer,egi_editorial;
REVOKE ALL ON FUNCTION editorial.validate_site_fields(jsonb),governance.save_service_sites(uuid,uuid,text,jsonb,jsonb,text),
 editorial.read_preparation_sites(uuid,uuid,uuid),editorial.read_preparation_item(uuid,uuid,uuid),
 editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text),editorial.resolve_preparation_item(uuid,uuid,uuid,text),
 editorial.revision_body(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid),editorial.read_preparation_item(uuid,uuid,uuid),
 editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text),editorial.resolve_preparation_item(uuid,uuid,uuid,text) TO egi_writer;
GRANT EXECUTE ON FUNCTION editorial.revision_body(uuid) TO egi_editorial;
COMMIT;
