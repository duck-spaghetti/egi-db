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
CREATE FUNCTION editorial.catalogue_root_filter_places(pid uuid,item uuid,target_revision uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE source text;original jsonb;draft jsonb;current_version uuid;result jsonb;
BEGIN
 PERFORM editorial.library_authorize(pid);
 SELECT source_key INTO source FROM editorial.preparation_members WHERE preparation_id=pid AND item_id=item;
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='preparation_item_not_found'; END IF;
 IF source IS NULL THEN RETURN NULL; END IF;
 SELECT c.original,v.draft,h.revision_id INTO original,draft,current_version
 FROM editorial.catalogue_cards c JOIN editorial.catalogue_heads h USING(source_key)
 JOIN editorial.catalogue_versions v ON v.source_key=c.source_key AND v.revision_id=target_revision WHERE c.source_key=source;
 IF NOT FOUND OR current_version IS DISTINCT FROM target_revision THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 SELECT coalesce(jsonb_agg(jsonb_build_object('site_namespace','canonical','site_id',coalesce(p.location_id,p.component_id),
  'binding_id',p.component_id,'address',coalesce(a.formatted,area.original_text,''),
  'geometry',CASE WHEN l.latitude IS NOT NULL AND l.longitude IS NOT NULL THEN
   jsonb_build_object('type','Point','coordinates',jsonb_build_array(l.longitude,l.latitude)) END,
  'filter_facts',jsonb_build_object('prestations',coalesce(d.specific->'prestations',draft#>'{edits,prestations}',original#>'{r2_detail,prestations}','[]'),
   'conditions',facts.conditions,'access',access_values.tags)) ORDER BY p.component_id),'[]') INTO result
 FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
 LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
 LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
 LEFT JOIN i18n.content_units area ON area.content_id=p.area_description_content_id
 LEFT JOIN LATERAL(SELECT formatted FROM data.addresses WHERE revision_id=l.revision_id ORDER BY component_id LIMIT 1) a ON true
 CROSS JOIN LATERAL(SELECT coalesce(d.specific->'conditions',draft#>'{edits,conditions}',original#>'{r2_detail,conditions}','[]') conditions) facts
 CROSS JOIN LATERAL(SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(c->>'type'),
  'label',CASE c->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE c->>'type' END)),'[]') tags
  FROM jsonb_array_elements(facts.conditions) c WHERE c->>'type' IS NOT NULL) access_values
 WHERE p.revision_id=target_revision;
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

CREATE OR REPLACE FUNCTION editorial.catalogue_page(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',skip integer DEFAULT 0,lim integer DEFAULT 50,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; counts jsonb; rows jsonb; total bigint; docs jsonb; scope_count bigint;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 filters:=editorial.catalogue_filter(filters);
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 OR language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_page'; END IF;
 SELECT coalesce(jsonb_agg(editorial.catalogue_filter_document(to_jsonb(r),mode,preparation,language)),'[]') INTO docs FROM editorial.catalogue_rows(mode,preparation,language) r;
 scope_count:=jsonb_array_length(docs);
 SELECT coalesce(jsonb_agg(v||jsonb_build_object('matching_binding_ids',(SELECT coalesce(jsonb_agg(p->'binding_id'),'[]') FROM jsonb_array_elements(v->'places') p WHERE editorial.catalogue_binding_matches(p,filters)))),'[]') INTO docs FROM jsonb_array_elements(docs) t(v);
 WITH selected AS MATERIALIZED(SELECT v FROM jsonb_array_elements(docs) t(v) WHERE editorial.catalogue_matches(v,filters))
 SELECT count(*),jsonb_build_object('services_total',scope_count,'services_filtered',count(*),
  'services_with_point',count(*) FILTER(WHERE EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'services_without_point',count(*) FILTER(WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'markers',(SELECT count(DISTINCT (p->>'site_namespace')||'/'||(p->>'site_id')) FROM selected CROSS JOIN LATERAL jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id')),
  'active_proposals',coalesce(sum((v->>'proposal_count')::bigint),0),
  'services_with_active_proposals',count(*) FILTER(WHERE (v->>'proposal_count')::bigint>0),
  'ready_for_publication',NULL,'blocked_for_publication',NULL)
 INTO total,counts FROM selected;
 SELECT coalesce(jsonb_agg(editorial.catalogue_summary(editorial.catalogue_row_document(v,mode,preparation,language)||jsonb_build_object('matching_binding_ids',v->'matching_binding_ids'),snapshot) ORDER BY v->>'name',v->>'entry_id'),'[]') INTO rows
 FROM(SELECT v FROM jsonb_array_elements(docs) t(v) WHERE editorial.catalogue_matches(v,filters) ORDER BY v->>'name',v->>'entry_id' LIMIT lim OFFSET skip) page;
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
  FROM(SELECT DISTINCT condition->>'type' AS kind FROM editorial.catalogue_rows(mode,preparation,language) r
   CROSS JOIN LATERAL jsonb_array_elements(editorial.catalogue_filter_document(to_jsonb(r),mode,preparation,language)->'places') site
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
 WITH selected AS MATERIALIZED(SELECT r.* FROM editorial.catalogue_rows(mode,preparation,language) r
  WHERE editorial.catalogue_matches(editorial.catalogue_filter_document(to_jsonb(r),mode,preparation,language),filters))
 SELECT jsonb_build_object('statuses',coalesce((SELECT jsonb_agg(jsonb_build_object('value',status,'count',n) ORDER BY status) FROM (SELECT status,count(*) n FROM selected GROUP BY status) s),'[]'),
  'categories',coalesce((SELECT jsonb_agg(jsonb_build_object('value',category,'count',n) ORDER BY category) FROM (SELECT category,count(*) n FROM selected CROSS JOIN LATERAL unnest(categories) category GROUP BY category) c),'[]'))
 INTO result;
 RETURN snapshot||jsonb_build_object('facets',result);
END $$;

UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
