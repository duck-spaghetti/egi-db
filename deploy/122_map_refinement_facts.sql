-- Typed Map refinement facts; no editorial/source mutation.
BEGIN;
CREATE FUNCTION editorial.catalogue_map_refinement(value jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE axis text; allowed text[]; result jsonb:='{}'; projected jsonb; entry jsonb; values_out jsonb;
BEGIN
 IF jsonb_typeof(value) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_map_refinement'; END IF;
 FOREACH axis IN ARRAY ARRAY['conditions','costs','schedules'] LOOP
  IF NOT value ? axis THEN CONTINUE; END IF;
  IF jsonb_typeof(value->axis) IS DISTINCT FROM 'array' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_map_refinement'; END IF;
  allowed:=CASE axis WHEN 'conditions' THEN ARRAY['type','text','code','scope','scope_ref','scope_uncertain']
   WHEN 'costs' THEN ARRAY['state','amount','currency','scope','scope_ref']
   ELSE ARRAY['scope','scope_ref','prestation_refs','calendar_state','timezone','intervals','appointment_required','all_day','valid_from','valid_to','review_state'] END;
  values_out:='[]';
  FOR entry IN SELECT v FROM jsonb_array_elements(value->axis) t(v) LOOP
   IF jsonb_typeof(entry) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_map_refinement'; END IF;
   IF axis='conditions' AND entry->>'type' IS DISTINCT FROM 'audience' THEN CONTINUE; END IF;
   SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO projected FROM jsonb_each(entry) t(k,v) WHERE k=ANY(allowed);
   IF projected ? 'intervals' THEN
    IF jsonb_typeof(projected->'intervals') IS DISTINCT FROM 'array' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_map_refinement'; END IF;
    SELECT coalesce(jsonb_agg((SELECT coalesce(jsonb_object_agg(k,v),'{}') FROM jsonb_each(slot) t(k,v)
     WHERE k IN ('weekday','start','end','overnight'))),'[]') INTO entry FROM jsonb_array_elements(projected->'intervals') slot;
    projected:=jsonb_set(projected,'{intervals}',entry);
   END IF;
   values_out:=values_out||jsonb_build_array(projected);
  END LOOP;
  result:=result||jsonb_build_object(axis,values_out);
 END LOOP;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_refinement(jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_published_refinement(revision uuid,language text) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT jsonb_build_object(
 'conditions',coalesce((SELECT jsonb_agg(jsonb_build_object('type','audience','code',p.term_id,'scope','service','text',api.resolve_text(p.name_content_id,language)->>'text'))
  FROM taxonomy.assignments a JOIN api.public_taxonomy p ON p.term_id=a.term_id AND p.release_id=a.release_id WHERE a.revision_id=s.revision_id AND p.axis_code='audience'),'[]'),
 'costs',jsonb_build_array(jsonb_build_object('state',s.cost_state,'scope','service')),
 'canonical_hours',coalesce((SELECT jsonb_agg(to_jsonb(w)-'entity_id'-'revision_id' ORDER BY w.schedule_id,w.iso_weekday,w.opens_at) FROM api.weekly_hours w WHERE w.revision_id=s.revision_id),'[]'),
 'operational_status',s.operational_status,
 'canonical_schedules',coalesce((SELECT jsonb_agg(jsonb_build_object('schedule_id',q.component_id,'scope_code',q.scope_code,'timezone_name',q.timezone_name,'valid_from',q.valid_from,'valid_until',q.valid_until,'completeness',q.completeness)) FROM data.schedules q WHERE q.revision_id=s.revision_id AND q.scope_code='service'),'[]'),
 'canonical_opening',api.opening(s.entity_id,statement_timestamp()),
 'calendar_events',coalesce((SELECT jsonb_agg(jsonb_build_object('schedule_id',link.schedule_id,'date_from',event.date_from,'date_until',event.date_until,'event_kind',event.event_kind,
  'effect_kind',effect.effect_kind,'intervals',coalesce((SELECT jsonb_agg(jsonb_build_object('opens',i.opens_at,'closes',i.closes_at,'end_day_offset',i.end_day_offset)) FROM data.exception_intervals i WHERE i.revision_id=effect.revision_id AND i.effect_id=effect.component_id),'[]')))
  FROM data.schedule_calendar_links link JOIN governance.calendar_event_versions event USING(calendar_id)
  JOIN governance.published_heads h ON h.revision_id=event.revision_id
  LEFT JOIN data.schedule_exception_effects effect ON effect.revision_id=link.revision_id AND effect.schedule_id=link.schedule_id AND effect.event_version_id=event.revision_id
  WHERE link.revision_id=s.revision_id),'[]'))
 FROM data.service_revisions s JOIN governance.published_heads h USING(revision_id) WHERE s.revision_id=revision
$$;
REVOKE ALL ON FUNCTION editorial.catalogue_published_refinement(uuid,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE OR REPLACE FUNCTION editorial.catalogue_map_root_rows(pid uuid) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library;
BEGIN
 entry:=editorial.library_authorize(pid);
 IF NOT editorial.catalogue_plain_root(pid) THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 -- Materialize the owned revision set before EXISTS applies its early-row goal;
 -- otherwise a missing >200 match can cause repeated scans of every catalogue head.
 IF EXISTS(WITH owned AS MATERIALIZED(
  SELECT m.item_id,h.revision_id FROM editorial.preparation_members m
  JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=pid)
  SELECT FROM owned o JOIN data.service_places p ON p.revision_id=o.revision_id
  GROUP BY o.item_id HAVING count(*)>200) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid_owned_site_snapshot'; END IF;
 IF to_regprocedure('editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_site_projection_unavailable'; END IF;
 RETURN QUERY
 WITH roots AS MATERIALIZED(SELECT m.item_id,m.source_key,m.canonical_service_id,h.revision_id,
  coalesce(h.draft#>>'{edits,name}',c.summary->>'name','') name,
  coalesce(h.draft#>>'{edits,operational_status}',c.summary->>'status','unknown') status,
  editorial.catalogue_categories(c.summary,h.draft) categories,
  jsonb_build_object('delivery_mode',sr.delivery_mode,'primary_category_code',c.summary#>'{category,code}',
   'organization',c.summary->'organization','source_names',c.summary->'sources') display,
  -- Preserve zero-site common offers without a per-item membership/display lookup.
  CASE WHEN NOT EXISTS(SELECT FROM data.service_places p WHERE p.revision_id=h.revision_id) THEN
   (SELECT coalesce(jsonb_agg(jsonb_build_object('code',offer->>'code','label',offer->>'label','need',offer->>'category')),'[]')
    FROM jsonb_array_elements(coalesce(h.draft#>'{edits,prestations}',c.summary#>'{contract,service,prestations}','[]')) offer
    WHERE offer->>'code' IS NOT NULL) END common_offers,
  -- Project before materialization: retained text/search/evidence never enter the root store.
  editorial.catalogue_compact_places(jsonb_build_array(jsonb_build_object('filter_facts',jsonb_build_object(
   'prestations',coalesce(h.draft#>'{edits,prestations}',c.original#>'{r2_detail,prestations}','[]'),
   'conditions',coalesce(h.draft#>'{edits,conditions}',c.original#>'{r2_detail,conditions}','[]')))))#>'{0,filter_facts}' facts,
  editorial.catalogue_map_refinement(jsonb_build_object(
   'conditions',coalesce(h.draft#>'{edits,conditions}',c.original#>'{r2_detail,conditions}','[]'),
   'costs',coalesce(h.draft#>'{edits,costs}',c.original#>'{r2_detail,costs}','[]'),
   'schedules',coalesce(h.draft#>'{edits,schedules}',c.original#>'{r2_detail,schedules}','[]'))) refinement,
  CASE WHEN entry.active_archive IS NULL THEN 0 ELSE editorial.catalogue_active_proposals(pid,m.source_key) END proposals
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key) JOIN data.service_revisions sr ON sr.revision_id=h.revision_id
  WHERE m.preparation_id=pid),
 bindings AS MATERIALIZED(SELECT r.item_id,r.revision_id,p.component_id,
  coalesce(p.location_id,p.component_id) site_id,coalesce(l.revision_id,p.revision_id) site_version,
  coalesce(n.original_text,a.formatted,area.original_text,'') label,coalesce(a.formatted,area.original_text,'') address,
  l.latitude,l.longitude,r.refinement||editorial.catalogue_map_refinement(coalesce(d.specific,'{}')) refinement,
  CASE WHEN coalesce(d.specific,'{}') ?| ARRAY['prestations','conditions'] THEN
   editorial.catalogue_compact_places(jsonb_build_array(jsonb_build_object('filter_facts',jsonb_build_object(
    'prestations',coalesce(d.specific->'prestations',r.facts->'prestations'),
    'conditions',coalesce(d.specific->'conditions',r.facts->'conditions')))))#>'{0,filter_facts}'
  ELSE r.facts END facts
  FROM roots r JOIN data.service_places p ON p.revision_id=r.revision_id
  LEFT JOIN data.service_place_details d ON d.revision_id=p.revision_id AND d.component_id=p.component_id
  LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
  LEFT JOIN i18n.content_units n ON n.content_id=l.name_content_id
  LEFT JOIN i18n.content_units area ON area.content_id=p.area_description_content_id
  LEFT JOIN LATERAL(SELECT formatted FROM data.addresses WHERE revision_id=l.revision_id ORDER BY component_id LIMIT 1) a ON true),
 projected AS MATERIALIZED(SELECT b.*,editorial.catalogue_map_geography(
  editorial.geographic_site_projection(pid,b.item_id,b.component_id,b.site_id,b.site_version,
   jsonb_build_object('latitude',b.latitude,'longitude',b.longitude,'address',b.address,
    'address_fingerprint',preparation.digest(jsonb_build_object('address',b.address)))),false) geo
  FROM bindings b)
 -- Aggregate only once, in final name/UUID order: sort the relational group input,
 -- not already constructed full output documents and then their site aggregate.
 SELECT jsonb_build_object('id',r.item_id,'item_version_id',r.revision_id,'service_id',r.canonical_service_id,
  'service_revision_id',r.revision_id,'publication_id',NULL,'name',r.name,'status',r.status,'categories',r.categories,
  'address',CASE WHEN count(b.component_id)=1 THEN to_jsonb(min(b.address)) ELSE to_jsonb(''::text) END,
  'active_proposals',r.proposals,'refinement',r.refinement,
  'display_fields',CASE WHEN count(b.component_id)=0 THEN r.display||jsonb_build_object('offers',r.common_offers) ELSE r.display END,
  'sites',coalesce(jsonb_agg(jsonb_build_object('binding_id',b.component_id,'binding_version_id',b.revision_id,
   'site_id',b.site_id,'site_version_id',b.site_version,'site_namespace','canonical','label',b.label,'address',b.address,
   'geometry',CASE WHEN b.geo->>'latitude' IS NOT NULL AND b.geo->>'longitude' IS NOT NULL THEN
    jsonb_build_object('type','Point','coordinates',jsonb_build_array(b.geo->'longitude',b.geo->'latitude')) END,
   'geography',b.geo,'refinement',b.refinement,'filter_facts',b.facts||jsonb_build_object('access',
    (SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(condition->>'type'),
     'label',CASE condition->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE condition->>'type' END)),'[]')
     FROM jsonb_array_elements(b.facts->'conditions') condition WHERE condition->>'type' IS NOT NULL)))
   ORDER BY b.component_id) FILTER(WHERE b.component_id IS NOT NULL),'[]'))
 FROM roots r LEFT JOIN projected b ON b.item_id=r.item_id
 GROUP BY r.name,r.item_id::text,r.item_id,r.revision_id,r.canonical_service_id,r.status,r.categories,r.proposals,r.display,r.common_offers,r.refinement
 ORDER BY r.name,r.item_id::text;
END $$;

CREATE OR REPLACE FUNCTION editorial.catalogue_map_rows(mode text,pid uuid,expected jsonb,language text DEFAULT 'it') RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;raw jsonb;sites jsonb;site jsonb;envelope jsonb;geo jsonb;point jsonb;namespace text;display jsonb;plain boolean:=false;common_refinement jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,pid);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 IF mode='trial' THEN plain:=editorial.catalogue_plain_root(pid); END IF;
 IF plain THEN
  RETURN QUERY SELECT v FROM editorial.catalogue_map_root_rows(pid) v;
  RETURN;
 END IF;
 FOR raw IN SELECT v FROM editorial.catalogue_filter_documents(mode,pid,language) v ORDER BY v->>'name',v->>'entry_id' LOOP
  IF mode='trial' THEN
   -- Private ownership normalization remains exclusively B115, never parent/source IDs.
   envelope:=editorial.read_preparation_sites(pid,(raw->>'entry_id')::uuid,(raw->>'item_version_id')::uuid);
   common_refinement:=editorial.catalogue_map_refinement(envelope->'common');
   sites:='[]';namespace:=CASE WHEN envelope->>'target_kind'='derived' THEN 'item/'||(raw->>'entry_id') ELSE 'canonical' END;
   FOR site IN SELECT v FROM jsonb_array_elements(envelope->'sites') t(v) LOOP
    geo:=editorial.geographic_site_projection(pid,(raw->>'entry_id')::uuid,(site->>'binding_id')::uuid,
     (site->>'site_id')::uuid,(site->>'site_version_id')::uuid,
     coalesce(site->'geography','{}')||jsonb_build_object('address',site->'address','addresses',coalesce(site->'addresses','[]'),
      'address_fingerprint',preparation.digest(jsonb_build_object('address',site->'address'))));
    geo:=editorial.catalogue_map_geography(geo,envelope->>'target_kind'='derived');
    point:=CASE WHEN geo->>'latitude' IS NOT NULL AND geo->>'longitude' IS NOT NULL THEN
     jsonb_build_object('type','Point','coordinates',jsonb_build_array(geo->'longitude',geo->'latitude')) END;
    sites:=sites||jsonb_build_array(jsonb_build_object('binding_id',site->'binding_id','binding_version_id',site->'binding_version_id',
     'site_id',site->'site_id','site_version_id',site->'site_version_id','site_namespace',namespace,
     'label',site->'label','address',site->'address','geometry',point,'geography',geo,
     'refinement',editorial.catalogue_map_refinement(site->'effective'),
     'filter_facts',(SELECT p->'filter_facts' FROM jsonb_array_elements(raw->'places') p WHERE p->'binding_id'=site->'binding_id')));
   END LOOP;
  ELSE
   -- Released public geometry and protected specifics remain in the existing reader.
   common_refinement:=editorial.catalogue_published_refinement((raw->>'service_revision_id')::uuid,language);
   SELECT coalesce(jsonb_agg(place||jsonb_build_object('refinement',
    CASE WHEN coalesce(specific,'{}') ? 'schedules' THEN common_refinement-'canonical_hours'-'canonical_schedules'-'canonical_opening'-'calendar_events' ELSE common_refinement END
    ||editorial.catalogue_map_refinement(coalesce(specific,'{}')))),'[]') INTO sites
    FROM jsonb_array_elements(editorial.catalogue_compact_places(raw->'places')) place
    LEFT JOIN data.service_place_details d ON d.revision_id=(raw->>'service_revision_id')::uuid AND d.component_id=(place->>'binding_id')::uuid;
  END IF;
  display:=editorial.catalogue_display_fields(raw);
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO display FROM jsonb_each(display) t(k,v)
   WHERE k IN ('delivery_mode','primary_category_code','organization','source_names','offers');
  IF jsonb_array_length(sites)>0 THEN display:=display-'offers'; END IF;
  IF display ? 'offers' THEN
   SELECT jsonb_set(display,'{offers}',coalesce(jsonb_agg(
    (SELECT coalesce(jsonb_object_agg(k,v),'{}') FROM jsonb_each(offer) t(k,v)
     WHERE k IN ('code','key','label','need','term_id','mapping_status'))),'[]')) INTO display
    FROM jsonb_array_elements(display->'offers') offer;
  END IF;
  SELECT coalesce(jsonb_agg((SELECT jsonb_object_agg(k,v) FROM jsonb_each(owned_site) t(k,v)
   WHERE k IN ('binding_id','binding_version_id','site_id','site_version_id','site_namespace','label','address','geometry','geography','filter_facts','refinement'))),'[]')
   INTO sites FROM jsonb_array_elements(sites) owned_site;
  RETURN NEXT jsonb_build_object('id',raw->'entry_id','item_version_id',raw->'item_version_id','service_id',raw->'service_id',
   'service_revision_id',raw->'service_revision_id','publication_id',raw->'publication_id',
   'name',raw->'name','address',CASE WHEN jsonb_array_length(sites)=1 THEN sites#>'{0,address}' ELSE to_jsonb(''::text) END,'status',raw->'status','categories',raw->'categories','active_proposals',raw->'proposal_count',
   'display_fields',display,'refinement',common_refinement,'sites',sites);
 END LOOP;
END $$;
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
