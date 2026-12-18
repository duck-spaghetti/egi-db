-- Ephemeral private Map projection; full catalogue/detail contracts stay unchanged.
-- requires: 120_catalogue_compaction
BEGIN;
CREATE FUNCTION editorial.catalogue_map_geography(value jsonb,staged boolean) RETURNS jsonb
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT coalesce(jsonb_object_agg(k,v),'{}')||jsonb_build_object('staged',staged)
 FROM jsonb_each(value) t(k,v) WHERE k IN
  ('state','valid','latitude','longitude','precision','method','directions','banner','useful','declared_doubt_pending')
$$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_geography(jsonb,boolean) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

-- Revalidate without granting the old private comparator to database readers.
CREATE FUNCTION editorial.catalogue_map_check(mode text,pid uuid,expected jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,pid);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 RETURN snapshot;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_check(text,uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.catalogue_map_check(text,uuid,jsonb) TO egi_writer;

CREATE FUNCTION editorial.catalogue_map_header(mode text,pid uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;total bigint;vocabulary jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,pid);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 IF mode='trial' AND editorial.catalogue_plain_root(pid) THEN
  SELECT count(*) INTO total FROM editorial.preparation_members WHERE preparation_id=pid;
 ELSE SELECT count(*) INTO total FROM editorial.catalogue_rows(mode,pid,language); END IF;
 IF mode='trial' THEN
  -- Access vocabulary is collected from the same streamed site facts by the gateway.
  vocabulary:=editorial.catalogue_taxonomy_before_sites(mode,pid,expected,language)->'vocabulary';
 ELSE vocabulary:=editorial.catalogue_taxonomy(mode,pid,expected,language)->'vocabulary'; END IF;
 RETURN snapshot||jsonb_build_object('total',total,'vocabulary',vocabulary);
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_header(text,uuid,jsonb,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.catalogue_map_header(text,uuid,jsonb,text) TO egi_writer;

-- Read root identity/metadata/site facts once. Only A owns geographic decisions.
CREATE FUNCTION editorial.catalogue_map_root_rows(pid uuid) RETURNS SETOF jsonb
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
  CASE WHEN entry.active_archive IS NULL THEN 0 ELSE editorial.catalogue_active_proposals(pid,m.source_key) END proposals
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key) JOIN data.service_revisions sr ON sr.revision_id=h.revision_id
  WHERE m.preparation_id=pid),
 bindings AS MATERIALIZED(SELECT r.item_id,r.revision_id,p.component_id,
  coalesce(p.location_id,p.component_id) site_id,coalesce(l.revision_id,p.revision_id) site_version,
  coalesce(n.original_text,a.formatted,area.original_text,'') label,coalesce(a.formatted,area.original_text,'') address,
  l.latitude,l.longitude,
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
  'active_proposals',r.proposals,
  'display_fields',CASE WHEN count(b.component_id)=0 THEN r.display||jsonb_build_object('offers',r.common_offers) ELSE r.display END,
  'sites',coalesce(jsonb_agg(jsonb_build_object('binding_id',b.component_id,'binding_version_id',b.revision_id,
   'site_id',b.site_id,'site_version_id',b.site_version,'site_namespace','canonical','label',b.label,'address',b.address,
   'geometry',CASE WHEN b.geo->>'latitude' IS NOT NULL AND b.geo->>'longitude' IS NOT NULL THEN
    jsonb_build_object('type','Point','coordinates',jsonb_build_array(b.geo->'longitude',b.geo->'latitude')) END,
   'geography',b.geo,'filter_facts',b.facts||jsonb_build_object('access',
    (SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(condition->>'type'),
     'label',CASE condition->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE condition->>'type' END)),'[]')
     FROM jsonb_array_elements(b.facts->'conditions') condition WHERE condition->>'type' IS NOT NULL)))
   ORDER BY b.component_id) FILTER(WHERE b.component_id IS NOT NULL),'[]'))
 FROM roots r LEFT JOIN projected b ON b.item_id=r.item_id
 GROUP BY r.name,r.item_id::text,r.item_id,r.revision_id,r.canonical_service_id,r.status,r.categories,r.proposals,r.display,r.common_offers
 ORDER BY r.name,r.item_id::text;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_root_rows(uuid) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_map_rows(mode text,pid uuid,expected jsonb,language text DEFAULT 'it') RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;raw jsonb;sites jsonb;site jsonb;envelope jsonb;geo jsonb;point jsonb;namespace text;display jsonb;plain boolean:=false;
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
     'filter_facts',(SELECT p->'filter_facts' FROM jsonb_array_elements(raw->'places') p WHERE p->'binding_id'=site->'binding_id')));
   END LOOP;
  ELSE
   -- Released public geometry and protected specifics remain in the existing reader.
   sites:=editorial.catalogue_compact_places(raw->'places');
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
   WHERE k IN ('binding_id','binding_version_id','site_id','site_version_id','site_namespace','label','address','geometry','geography','filter_facts'))),'[]')
   INTO sites FROM jsonb_array_elements(sites) owned_site;
  RETURN NEXT jsonb_build_object('id',raw->'entry_id','item_version_id',raw->'item_version_id','service_id',raw->'service_id',
   'service_revision_id',raw->'service_revision_id','publication_id',raw->'publication_id',
   'name',raw->'name','address',CASE WHEN jsonb_array_length(sites)=1 THEN sites#>'{0,address}' ELSE to_jsonb(''::text) END,'status',raw->'status','categories',raw->'categories','active_proposals',raw->'proposal_count',
   'display_fields',display,'sites',sites);
 END LOOP;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_rows(text,uuid,jsonb,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;
GRANT EXECUTE ON FUNCTION editorial.catalogue_map_rows(text,uuid,jsonb,text) TO egi_writer;
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
