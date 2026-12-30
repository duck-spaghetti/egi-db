BEGIN;
CREATE FUNCTION editorial.catalogue_compact_places(places jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE place jsonb;facts jsonb;axis text;rows jsonb;row_value jsonb;allowed text[];projected jsonb;compact jsonb;result jsonb:='[]';
BEGIN
 IF jsonb_typeof(places) IS DISTINCT FROM 'array' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_places'; END IF;
 FOR place IN SELECT v FROM jsonb_array_elements(places) t(v) LOOP
  IF NOT place ? 'filter_facts' THEN result:=result||jsonb_build_array(place);CONTINUE; END IF;
  facts:=place->'filter_facts';compact:='{}';
  IF jsonb_typeof(facts) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filter_facts'; END IF;
  FOREACH axis IN ARRAY ARRAY['prestations','conditions','access'] LOOP
   IF NOT facts ? axis THEN CONTINUE; END IF;
   IF jsonb_typeof(facts->axis) IS DISTINCT FROM 'array' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filter_facts'; END IF;
   allowed:=CASE axis WHEN 'prestations' THEN ARRAY['code','label','category','term_id','mapping_status']
     WHEN 'conditions' THEN ARRAY['type'] ELSE ARRAY['code','label','term_id','mapping_status'] END;
   rows:='[]';
   FOR row_value IN SELECT v FROM jsonb_array_elements(facts->axis) t(v) LOOP
    IF jsonb_typeof(row_value) IS DISTINCT FROM 'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filter_fact'; END IF;
    SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO projected FROM jsonb_each(row_value) t(k,v) WHERE k=ANY(allowed);
    rows:=rows||jsonb_build_array(projected);
   END LOOP;
   compact:=compact||jsonb_build_object(axis,rows);
  END LOOP;
  result:=result||jsonb_build_array(place||jsonb_build_object('filter_facts',compact));
 END LOOP;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_compact_places(jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE OR REPLACE FUNCTION editorial.catalogue_summary(row_value jsonb,snapshot jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; places jsonb;
BEGIN
 value:=CASE WHEN row_value ? 'places' THEN row_value ELSE editorial.catalogue_row_document(row_value,snapshot->>'mode',(snapshot->>'preparation_id')::uuid) END;
 places:=editorial.catalogue_compact_places(value->'places');
 RETURN jsonb_build_object('id',value->'entry_id','item_id',value->'item_id','service_id',value->'service_id',
  'preparation_id',snapshot->'preparation_id','item_version_id',value->'item_version_id','service_revision_id',value->'service_revision_id',
  'publication_id',value->'publication_id','context_key',snapshot->'context_key','row_schema_version',1,'mode',snapshot->'mode',
  'name',value->'name','address',value->'address','status',value->'status','categories',value->'categories',
  'places',places,'site_count',jsonb_array_length(places),'matching_binding_ids',value->'matching_binding_ids',
  'place',CASE WHEN jsonb_array_length(places)=1 THEN places->0 WHEN jsonb_array_length(places)=0 THEN jsonb_build_object('id',NULL,'address',value->'address','geometry',NULL) ELSE NULL END,
  'geography',CASE WHEN jsonb_array_length(places)=1 AND (snapshot->>'geography_available')::boolean THEN places#>'{0,geography}' ELSE NULL END,
  'active_proposals',value->'proposal_count','display_fields',editorial.catalogue_display_fields(value));
END $$;

-- Filter/count coordinates are geometric facts from the same authorized B115
-- snapshot. Editorial state/proof is obtained through A095 only for returned rows.
-- No fallback from resolver errors, source places, or a first site is permitted.

-- Root-only facts are projected from the same authorized pinned aggregate as B115.
-- Derived normalization/history remains exclusively in read_preparation_sites.
-- Select only text candidates before building semantic filter documents. The query
-- remains global name plus ordered site addresses, including cross-field matches.
CREATE FUNCTION editorial.catalogue_root_query_ids(pid uuid,query text) RETURNS uuid[]
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE ids uuid[];
BEGIN
 PERFORM editorial.library_authorize(pid);
 IF coalesce(query,'')='' THEN RETURN NULL; END IF;
 WITH roots AS MATERIALIZED(SELECT m.item_id,h.revision_id,
  coalesce(h.draft#>>'{edits,name}',c.summary->>'name','') name
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=pid),
 addresses AS MATERIALIZED(SELECT r.item_id,r.name,string_agg(coalesce(a.formatted,area.original_text,''),' ' ORDER BY p.component_id) address
  FROM roots r LEFT JOIN data.service_places p ON p.revision_id=r.revision_id
  LEFT JOIN data.service_place_details d ON d.revision_id=p.revision_id AND d.component_id=p.component_id
  LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
  LEFT JOIN i18n.content_units area ON area.content_id=p.area_description_content_id
  LEFT JOIN LATERAL(SELECT formatted FROM data.addresses WHERE revision_id=l.revision_id ORDER BY component_id LIMIT 1) a ON true
  GROUP BY r.item_id,r.name)
 SELECT coalesce(array_agg(item_id),ARRAY[]::uuid[]) INTO ids FROM addresses
  WHERE position(lower(query) IN lower(name||' '||coalesce(address,'')))>0;
 RETURN ids;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_root_query_ids(uuid,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_root_filter_site_rows(pid uuid,item uuid DEFAULT NULL,candidates uuid[] DEFAULT NULL)
RETURNS TABLE(entry_id uuid,item_revision uuid,places jsonb)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM editorial.library_authorize(pid);
 RETURN QUERY
 WITH roots AS MATERIALIZED(SELECT m.item_id,h.revision_id,
  coalesce(h.draft#>'{edits,prestations}',c.original#>'{r2_detail,prestations}','[]') prestations,
  coalesce(h.draft#>'{edits,conditions}',c.original#>'{r2_detail,conditions}','[]') conditions
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key)
  WHERE m.preparation_id=pid AND (item IS NULL OR m.item_id=item) AND (candidates IS NULL OR m.item_id=ANY(candidates)))
 SELECT r.item_id,r.revision_id,owned.value FROM roots r CROSS JOIN LATERAL(
  SELECT coalesce(jsonb_agg(jsonb_build_object('site_namespace','canonical','site_id',coalesce(p.location_id,p.component_id),
   'binding_id',p.component_id,'address',coalesce(a.formatted,area.original_text,''),
   'geometry',CASE WHEN l.latitude IS NOT NULL AND l.longitude IS NOT NULL THEN
    jsonb_build_object('type','Point','coordinates',jsonb_build_array(l.longitude,l.latitude)) END,
   'filter_facts',jsonb_build_object('prestations',coalesce(d.specific->'prestations',r.prestations),
    'conditions',facts.conditions,'access',access_values.tags)) ORDER BY p.component_id),'[]') value
  FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
  LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
  LEFT JOIN i18n.content_units area ON area.content_id=p.area_description_content_id
  LEFT JOIN LATERAL(SELECT formatted FROM data.addresses WHERE revision_id=l.revision_id ORDER BY component_id LIMIT 1) a ON true
  CROSS JOIN LATERAL(SELECT coalesce(d.specific->'conditions',r.conditions) conditions) facts
  CROSS JOIN LATERAL(SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(c->>'type'),
   'label',CASE c->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE c->>'type' END)),'[]') tags
   FROM jsonb_array_elements(facts.conditions) c WHERE c->>'type' IS NOT NULL) access_values
  WHERE p.revision_id=r.revision_id) owned;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_root_filter_site_rows(uuid,uuid,uuid[]) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_root_filter_places(pid uuid,item uuid,target_revision uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE source text;result jsonb;current_revision uuid;
BEGIN
 PERFORM editorial.library_authorize(pid);
 SELECT source_key INTO source FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 IF source IS NULL THEN RETURN NULL; END IF;
 SELECT item_revision,places INTO current_revision,result FROM editorial.catalogue_root_filter_site_rows(pid,item);
 IF NOT FOUND OR current_revision IS DISTINCT FROM target_revision THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_root_filter_places(uuid,uuid,uuid) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_filter_document(row_value jsonb,mode text,pid uuid,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE envelope jsonb;site jsonb;places jsonb:='[]';point jsonb;namespace text;conditions jsonb;access_values jsonb;
BEGIN
 IF mode<>'trial' THEN RETURN editorial.catalogue_row_document(row_value,mode,pid,language); END IF;
 places:=editorial.catalogue_root_filter_places(pid,(row_value->>'entry_id')::uuid,(row_value->>'item_version_id')::uuid);
 IF places IS NOT NULL THEN RETURN row_value||jsonb_build_object('places',editorial.catalogue_compact_places(places)); END IF;
 places:='[]';
 envelope:=editorial.read_preparation_sites(pid,(row_value->>'entry_id')::uuid,NULL);
 IF envelope->>'item_version_id' IS DISTINCT FROM row_value->>'item_version_id' THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 namespace:=CASE WHEN envelope->>'target_kind'='derived' THEN 'item/'||(row_value->>'entry_id') ELSE 'canonical' END;
 FOR site IN SELECT v FROM jsonb_array_elements(envelope->'sites') t(v) LOOP
  point:=NULL;
  IF site#>>'{geography,latitude}' IS NOT NULL AND site#>>'{geography,longitude}' IS NOT NULL THEN
   point:=jsonb_build_object('type','Point','coordinates',jsonb_build_array(site#>'{geography,longitude}',site#>'{geography,latitude}')); END IF;
  conditions:=site#>'{effective,conditions}';
  SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(c->>'type'),'label',CASE c->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE c->>'type' END)),'[]') INTO access_values
   FROM jsonb_array_elements(coalesce(conditions,'[]')) c WHERE c->>'type' IS NOT NULL;
  places:=places||jsonb_build_array(jsonb_build_object('site_namespace',namespace,'site_id',site->'site_id','binding_id',site->'binding_id',
   'address',site->'address','geometry',point,'filter_facts',jsonb_build_object('prestations',site#>'{effective,prestations}','conditions',conditions,'access',access_values)));
 END LOOP;
 RETURN row_value||jsonb_build_object('places',editorial.catalogue_compact_places(places));
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_filter_document(jsonb,text,uuid,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;


CREATE FUNCTION editorial.catalogue_plain_root(pid uuid) RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library;
BEGIN
 entry:=editorial.library_authorize(pid);
 IF entry.binding_kind<>'cm_catalogue' OR EXISTS(SELECT FROM editorial.preparation_members m
  LEFT JOIN editorial.preparation_work_heads h USING(item_id) WHERE m.preparation_id=pid AND (m.source_key IS NULL OR h.item_id IS NOT NULL)) THEN RETURN false; END IF;
 IF EXISTS(SELECT FROM editorial.preparation_members m LEFT JOIN editorial.catalogue_heads h USING(source_key)
  WHERE m.preparation_id=pid AND h.revision_id IS NULL) THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 RETURN true;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_plain_root(uuid) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE FUNCTION editorial.catalogue_filter_documents(mode text,pid uuid,language text DEFAULT 'it',query text DEFAULT NULL) RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library;candidates uuid[];
BEGIN
 IF mode<>'trial' THEN
  RETURN QUERY SELECT editorial.catalogue_row_document(to_jsonb(r),mode,pid,language) FROM editorial.catalogue_rows(mode,pid,language) r;
  RETURN;
 END IF;
 IF editorial.catalogue_plain_root(pid) THEN
  entry:=editorial.library_authorize(pid);
  candidates:=editorial.catalogue_root_query_ids(pid,query);
  RETURN QUERY WITH roots AS MATERIALIZED(SELECT * FROM editorial.catalogue_root_filter_site_rows(pid,NULL,candidates))
  SELECT jsonb_build_object('entry_id',m.item_id,'item_id',m.item_id,'service_id',m.canonical_service_id,
   'item_version_id',h.revision_id,'service_revision_id',h.revision_id,'publication_id',NULL,
   'name',coalesce(h.draft#>>'{edits,name}',c.summary->>'name',''),
   'address',coalesce(h.draft#>>'{edits,address}',c.summary->>'address',''),
   'status',coalesce(h.draft#>>'{edits,operational_status}',c.summary->>'status','unknown'),
   'categories',editorial.catalogue_categories(c.summary,h.draft),'longitude',NULL,'latitude',NULL,'place_key',NULL,
   'proposal_count',CASE WHEN entry.active_archive IS NULL THEN 0 ELSE editorial.catalogue_active_proposals(pid,m.source_key) END,
   'places',editorial.catalogue_compact_places(roots.places))
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key) JOIN roots ON roots.entry_id=m.item_id AND roots.item_revision=h.revision_id
  WHERE m.preparation_id=pid;
  RETURN;
 END IF;
 RETURN QUERY WITH roots AS MATERIALIZED(SELECT * FROM editorial.catalogue_root_filter_site_rows(pid,NULL))
 SELECT CASE WHEN roots.item_revision=r.item_version_id THEN
  to_jsonb(r)||jsonb_build_object('places',editorial.catalogue_compact_places(roots.places))
 ELSE editorial.catalogue_filter_document(to_jsonb(r),mode,pid,language) END
 FROM editorial.catalogue_rows(mode,pid,language) r LEFT JOIN roots ON roots.entry_id=r.entry_id;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_filter_documents(text,uuid,text,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

-- A page's geographic constraints and semantic site criteria refer to one binding.
CREATE FUNCTION editorial.catalogue_binding_matches(site jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.catalogue_site_matches(site,coalesce(filters->'site_filters','{}'))
 AND (filters->>'has_point' IS NULL OR coalesce(site->'geometry'<>'null',false)=(filters->>'has_point')::boolean)
 AND (filters->>'bounds' IS NULL OR (
  (site#>>'{geometry,coordinates,0}')::float8 BETWEEN (filters#>>'{bounds,0}')::float8 AND (filters#>>'{bounds,2}')::float8
  AND (site#>>'{geometry,coordinates,1}')::float8 BETWEEN (filters#>>'{bounds,1}')::float8 AND (filters#>>'{bounds,3}')::float8))
$$;
REVOKE ALL ON FUNCTION editorial.catalogue_binding_matches(jsonb,jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE OR REPLACE FUNCTION editorial.catalogue_matches(row_value jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.catalogue_matches_before_sites(row_value,filters-ARRAY['query','has_point','bounds','site_filters'])
 AND (coalesce(filters->>'query','')='' OR position(lower(filters->>'query') IN lower(coalesce(row_value->>'name','')||' '||coalesce((SELECT string_agg(p->>'address',' ') FROM jsonb_array_elements(row_value->'places') p),'')))>0)
 AND (filters->>'has_point' IS NULL OR CASE WHEN (filters->>'has_point')::boolean THEN
  EXISTS(SELECT FROM jsonb_array_elements(row_value->'places') p WHERE editorial.catalogue_binding_matches(p,filters))
 ELSE NOT EXISTS(SELECT FROM jsonb_array_elements(row_value->'places') p
  WHERE editorial.catalogue_site_matches(p,coalesce(filters->'site_filters','{}')) AND p->'geometry'<>'null') END)
 AND ((filters->>'bounds' IS NULL AND (NOT filters ? 'site_filters' OR filters->'site_filters'='{}')) OR EXISTS(
  SELECT FROM jsonb_array_elements(row_value->'places') p WHERE editorial.catalogue_binding_matches(p,filters)))
$$;

-- Private default-page specialization: identities/geometries globally; detail only per page.
CREATE FUNCTION editorial.catalogue_root_unfiltered(pid uuid,snapshot jsonb,skip integer,lim integer,language text) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE entry editorial.preparation_library;total bigint;with_point bigint;markers bigint;proposals jsonb:='{}';active_count bigint:=0;active_services bigint:=0;counts jsonb;rows jsonb;
BEGIN
 entry:=editorial.library_authorize(pid);
 IF NOT editorial.catalogue_plain_root(pid) THEN RETURN NULL; END IF;
 WITH members AS MATERIALIZED(SELECT m.item_id,h.revision_id FROM editorial.preparation_members m
  JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=pid),
 places AS MATERIALIZED(SELECT m.item_id,coalesce(p.location_id,p.component_id) site_id,l.latitude,l.longitude
  FROM members m JOIN data.service_places p ON p.revision_id=m.revision_id
  LEFT JOIN data.service_place_details d ON d.revision_id=p.revision_id AND d.component_id=p.component_id
  LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id))
 SELECT (SELECT count(*) FROM members),count(DISTINCT item_id) FILTER(WHERE latitude IS NOT NULL AND longitude IS NOT NULL),
  count(DISTINCT site_id) FILTER(WHERE latitude IS NOT NULL AND longitude IS NOT NULL)
 INTO total,with_point,markers FROM places;
 IF entry.active_archive IS NOT NULL THEN
  WITH proposal_values AS MATERIALIZED(SELECT m.source_key,editorial.catalogue_active_proposals(pid,m.source_key) n
   FROM editorial.preparation_members m WHERE m.preparation_id=pid)
  SELECT coalesce(jsonb_object_agg(source_key,n) FILTER(WHERE n>0),'{}'),coalesce(sum(n),0),count(*) FILTER(WHERE n>0)
  INTO proposals,active_count,active_services FROM proposal_values;
 END IF;
 counts:=jsonb_build_object('services_total',total,'services_filtered',total,'services_with_point',with_point,'services_without_point',total-with_point,
  'markers',markers,'active_proposals',active_count,'services_with_active_proposals',active_services,'ready_for_publication',NULL,'blocked_for_publication',NULL);
 WITH selected AS MATERIALIZED(SELECT m.item_id,m.canonical_service_id,m.source_key,c.summary,h.draft,h.revision_id,
  coalesce(h.draft#>>'{edits,name}',c.summary->>'name','') name,
  coalesce(h.draft#>>'{edits,address}',c.summary->>'address','') address,
  coalesce(h.draft#>>'{edits,operational_status}',c.summary->>'status','unknown') status
  FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
  JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=pid
  ORDER BY coalesce(h.draft#>>'{edits,name}',c.summary->>'name',''),m.item_id::text LIMIT lim OFFSET skip),
 raw AS MATERIALIZED(SELECT jsonb_build_object('entry_id',item_id,'item_id',item_id,'service_id',canonical_service_id,
  'item_version_id',revision_id,'service_revision_id',revision_id,'publication_id',NULL,'name',name,'address',address,'status',status,
  'categories',editorial.catalogue_categories(summary,draft),'longitude',NULL,'latitude',NULL,'place_key',NULL,
  'proposal_count',coalesce((proposals->>source_key)::bigint,0)) value FROM selected),
 docs AS MATERIALIZED(SELECT editorial.catalogue_row_document(value,'trial',pid,language) value FROM raw)
 SELECT coalesce(jsonb_agg(editorial.catalogue_summary(value||jsonb_build_object('matching_binding_ids',
  (SELECT coalesce(jsonb_agg(p->'binding_id'),'[]') FROM jsonb_array_elements(value->'places') p)),snapshot)
  ORDER BY value->>'name',value->>'entry_id'),'[]') INTO rows FROM docs;
 IF octet_length(rows::text)>512*1024*greatest(1,(lim+49)/50) THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='catalogue_page_too_large'; END IF;
 RETURN snapshot||jsonb_build_object('items',rows,'result_counts',counts,'coverage',jsonb_build_object('kind','page','offset',skip,'limit',lim,
  'total',total,'returned',jsonb_array_length(rows),'next_offset',CASE WHEN skip+lim<total THEN skip+lim END,'complete',skip+lim>=total,'bounds',NULL));
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_root_unfiltered(uuid,jsonb,integer,integer,text) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

CREATE OR REPLACE FUNCTION editorial.catalogue_detail_before_published_sites(mode text,preparation uuid,entry uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; row_value jsonb; details jsonb; fields jsonb; value jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 -- A single root detail must not materialize every catalogue row. Keep the
 -- published-sites wrapper and all full-detail/site/protection readers unchanged.
 IF mode='trial' AND editorial.catalogue_plain_root(preparation) THEN
  SELECT editorial.catalogue_row_document(jsonb_build_object(
   'entry_id',m.item_id,'item_id',m.item_id,'service_id',m.canonical_service_id,
   'item_version_id',h.revision_id,'service_revision_id',h.revision_id,'publication_id',NULL,
   'name',coalesce(h.draft#>>'{edits,name}',c.summary->>'name',''),
   'address',coalesce(h.draft#>>'{edits,address}',c.summary->>'address',''),
   'status',coalesce(h.draft#>>'{edits,operational_status}',c.summary->>'status','unknown'),
   'categories',editorial.catalogue_categories(c.summary,h.draft),
   'longitude',NULL,'latitude',NULL,'place_key',NULL,
   'proposal_count',editorial.catalogue_active_proposals(preparation,m.source_key)),mode,preparation,language)
  INTO row_value FROM editorial.preparation_members m JOIN editorial.catalogue_cards c USING(source_key)
   JOIN editorial.catalogue_heads h USING(source_key) WHERE m.preparation_id=preparation AND m.item_id=entry;
 ELSE
  SELECT editorial.catalogue_row_document(to_jsonb(r),mode,preparation,language) INTO row_value
   FROM editorial.catalogue_rows(mode,preparation,language) r WHERE r.entry_id=entry;
 END IF;
 IF row_value IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_entry_not_found'; END IF;
 IF mode='trial' THEN
  value:=editorial.read_preparation_item(preparation,entry,(row_value->>'item_version_id')::uuid);
  fields:=coalesce(value#>'{original,r2_detail}','{}')||coalesce(value#>'{draft,edits}','{}');
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO details FROM jsonb_each(fields) t(k,v)
   WHERE k IN ('description','contacts','conditions','costs','schedules','prestations');
 ELSE details:=editorial.catalogue_canonical_detail(entry,language); END IF;
 RETURN snapshot||jsonb_build_object('item',editorial.catalogue_summary(row_value,snapshot),'details',details);
END $$;

CREATE OR REPLACE FUNCTION editorial.catalogue_page(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',skip integer DEFAULT 0,lim integer DEFAULT 50,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; counts jsonb; rows jsonb; total bigint; docs jsonb; scope_count bigint; fast jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 filters:=editorial.catalogue_filter(filters);
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 OR language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_page'; END IF;
 IF mode='trial' AND filters='{}'::jsonb THEN
  fast:=editorial.catalogue_root_unfiltered(preparation,snapshot,skip,lim,language);
  IF fast IS NOT NULL THEN RETURN fast; END IF;
 END IF;
 WITH raw AS MATERIALIZED(SELECT v FROM editorial.catalogue_filter_documents(mode,preparation,language,filters->>'query') v),
 selected AS MATERIALIZED(SELECT v FROM raw WHERE editorial.catalogue_matches(v,filters))
 SELECT (SELECT count(*) FROM raw),coalesce(jsonb_agg(v||jsonb_build_object('matching_binding_ids',
  (SELECT coalesce(jsonb_agg(p->'binding_id'),'[]') FROM jsonb_array_elements(v->'places') p WHERE editorial.catalogue_binding_matches(p,filters)))),'[]')
 INTO scope_count,docs FROM selected;
 IF mode='trial' AND coalesce(filters->>'query','')<>'' AND editorial.catalogue_plain_root(preparation) THEN
  SELECT count(*) INTO scope_count FROM editorial.preparation_members WHERE preparation_id=preparation;
 END IF;
 WITH selected AS MATERIALIZED(SELECT v FROM jsonb_array_elements(docs) t(v))
 SELECT count(*),jsonb_build_object('services_total',scope_count,'services_filtered',count(*),
  'services_with_point',count(*) FILTER(WHERE EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'services_without_point',count(*) FILTER(WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'markers',(SELECT count(DISTINCT (p->>'site_namespace')||'/'||(p->>'site_id')) FROM selected CROSS JOIN LATERAL jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id')),
  'active_proposals',coalesce(sum((v->>'proposal_count')::bigint),0),
  'services_with_active_proposals',count(*) FILTER(WHERE (v->>'proposal_count')::bigint>0),
  'ready_for_publication',NULL,'blocked_for_publication',NULL)
 INTO total,counts FROM selected;
 SELECT coalesce(jsonb_agg(editorial.catalogue_summary(editorial.catalogue_row_document(v,mode,preparation,language)||jsonb_build_object('matching_binding_ids',v->'matching_binding_ids'),snapshot) ORDER BY v->>'name',v->>'entry_id'),'[]') INTO rows
 FROM(SELECT v FROM jsonb_array_elements(docs) t(v) ORDER BY v->>'name',v->>'entry_id' LIMIT lim OFFSET skip) page;
 IF octet_length(rows::text)>512*1024*greatest(1,(lim+49)/50) THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='catalogue_page_too_large'; END IF;
 RETURN snapshot||jsonb_build_object('items',rows,'result_counts',counts,'coverage',jsonb_build_object('kind',CASE WHEN filters->>'bounds' IS NULL THEN 'page' ELSE 'viewport_page' END,
  'offset',skip,'limit',lim,'total',total,'returned',jsonb_array_length(rows),'next_offset',CASE WHEN skip+lim<total THEN skip+lim END,'complete',skip+lim>=total,'bounds',filters->'bounds'));
END $$;

CREATE OR REPLACE FUNCTION editorial.catalogue_taxonomy(mode text,preparation uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; value jsonb;
BEGIN
 IF mode='trial' THEN
  value:=editorial.catalogue_taxonomy_before_sites(mode,preparation,expected,language);
  SELECT jsonb_set(value,'{vocabulary,access}',coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||kind,'axis','access','label',CASE kind WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE kind END)),'[]')) INTO value
  FROM(SELECT DISTINCT condition->>'type' AS kind FROM editorial.catalogue_filter_documents(mode,preparation,language) doc
   CROSS JOIN LATERAL jsonb_array_elements(doc->'places') site
   CROSS JOIN LATERAL jsonb_array_elements(coalesce(site#>'{filter_facts,conditions}','[]')) condition WHERE condition->>'type' IS NOT NULL) kinds;
  RETURN value;
 END IF;
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 WITH terms AS MATERIALIZED(SELECT DISTINCT term_id,axis_code,presentation_metadata AS meta,
  api.resolve_text(name_content_id,language)->>'text' AS label FROM api.public_taxonomy)
 SELECT jsonb_build_object('categories',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('code',coalesce(meta->>'code',term_id::text),
  'term_id',term_id,'axis','need','label',label)) FROM terms WHERE axis_code='need'),'[]'),
  'concepts',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('key',coalesce(meta->>'code',term_id::text),
   'code',coalesce(meta->>'code',term_id::text),'term_id',term_id,'axis','offer','label',label,'category',meta->'need')) FROM terms WHERE axis_code='offer'),'[]'),
  'access',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('term_id',term_id,'label',label)) FROM terms WHERE axis_code='access'),'[]'),
  'audiences',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('term_id',term_id,'label',label)) FROM terms WHERE axis_code='audience'),'[]'),
  'meal_times',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('term_id',term_id,'label',label)) FROM terms WHERE axis_code='meal'),'[]'),
  'course_levels',coalesce((SELECT jsonb_agg(meta||jsonb_build_object('term_id',term_id,'label',label)) FROM terms WHERE axis_code='level'),'[]')) INTO value;
 RETURN snapshot||jsonb_build_object('vocabulary',value);
END $$;
CREATE OR REPLACE FUNCTION editorial.catalogue_facets(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; result jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 filters:=editorial.catalogue_filter(filters);
 WITH selected AS MATERIALIZED(SELECT v->>'status' status,v->'categories' categories FROM editorial.catalogue_filter_documents(mode,preparation,language) v
  WHERE editorial.catalogue_matches(v,filters))
 SELECT jsonb_build_object('statuses',coalesce((SELECT jsonb_agg(jsonb_build_object('value',status,'count',n) ORDER BY status) FROM (SELECT status,count(*) n FROM selected GROUP BY status) s),'[]'),
  'categories',coalesce((SELECT jsonb_agg(jsonb_build_object('value',category,'count',n) ORDER BY category) FROM (SELECT category,count(*) n FROM selected CROSS JOIN LATERAL jsonb_array_elements_text(categories) category GROUP BY category) c),'[]'))
 INTO result;
 RETURN snapshot||jsonb_build_object('facets',result);
END $$;

UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
