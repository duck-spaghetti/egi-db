BEGIN;
CREATE OR REPLACE FUNCTION editorial.catalogue_summary(row_value jsonb,snapshot jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; places jsonb;
BEGIN
 value:=CASE WHEN row_value ? 'places' THEN row_value ELSE editorial.catalogue_row_document(row_value,snapshot->>'mode',(snapshot->>'preparation_id')::uuid) END;
 places:=value->'places';
 RETURN jsonb_build_object('id',value->'entry_id','item_id',value->'item_id','service_id',value->'service_id',
  'preparation_id',snapshot->'preparation_id','item_version_id',value->'item_version_id','service_revision_id',value->'service_revision_id',
  'publication_id',value->'publication_id','context_key',snapshot->'context_key','row_schema_version',1,'mode',snapshot->'mode',
  'name',value->'name','address',value->'address','status',value->'status','categories',value->'categories',
  'places',places,'site_count',jsonb_array_length(places),'matching_binding_ids',value->'matching_binding_ids',
  'place',CASE WHEN jsonb_array_length(places)=1 THEN places->0 WHEN jsonb_array_length(places)=0 THEN jsonb_build_object('id',NULL,'address',value->'address','geometry',NULL) ELSE NULL END,
  'geography',CASE WHEN jsonb_array_length(places)=1 AND (snapshot->>'geography_available')::boolean THEN places#>'{0,geography}' ELSE NULL END,
  'active_proposals',value->'proposal_count','display_fields',editorial.catalogue_display_fields(value));
END $$;
CREATE OR REPLACE FUNCTION editorial.catalogue_page(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',skip integer DEFAULT 0,lim integer DEFAULT 50,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; counts jsonb; rows jsonb; total bigint; docs jsonb; scope_count bigint;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 filters:=editorial.catalogue_filter(filters);
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 OR language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_page'; END IF;
 SELECT coalesce(jsonb_agg(editorial.catalogue_row_document(to_jsonb(r),mode,preparation,language)),'[]') INTO docs FROM editorial.catalogue_rows(mode,preparation,language) r;
 scope_count:=jsonb_array_length(docs);
 SELECT coalesce(jsonb_agg(v||jsonb_build_object('matching_binding_ids',(SELECT coalesce(jsonb_agg(p->'binding_id'),'[]') FROM jsonb_array_elements(v->'places') p WHERE editorial.catalogue_site_matches(p,coalesce(filters->'site_filters','{}'))))),'[]') INTO docs FROM jsonb_array_elements(docs) t(v);
 WITH selected AS MATERIALIZED(SELECT v FROM jsonb_array_elements(docs) t(v) WHERE editorial.catalogue_matches(v,filters))
 SELECT count(*),jsonb_build_object('services_total',scope_count,'services_filtered',count(*),
  'services_with_point',count(*) FILTER(WHERE EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'services_without_point',count(*) FILTER(WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id'))),
  'markers',(SELECT count(DISTINCT (p->>'site_namespace')||'/'||(p->>'site_id')) FROM selected CROSS JOIN LATERAL jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null' AND (v->'matching_binding_ids') ? (p->>'binding_id')),
  'active_proposals',coalesce(sum((v->>'proposal_count')::bigint),0),
  'services_with_active_proposals',count(*) FILTER(WHERE (v->>'proposal_count')::bigint>0),
  'ready_for_publication',NULL,'blocked_for_publication',NULL)
 INTO total,counts FROM selected;
 SELECT coalesce(jsonb_agg(editorial.catalogue_summary(v,snapshot) ORDER BY v->>'name',v->>'entry_id'),'[]') INTO rows
 FROM(SELECT v FROM jsonb_array_elements(docs) t(v) WHERE editorial.catalogue_matches(v,filters) ORDER BY v->>'name',v->>'entry_id' LIMIT lim OFFSET skip) page;
 IF octet_length(rows::text)>512*1024*greatest(1,(lim+49)/50) THEN RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='catalogue_page_too_large'; END IF;
 RETURN snapshot||jsonb_build_object('items',rows,'result_counts',counts,'coverage',jsonb_build_object('kind',CASE WHEN filters->>'bounds' IS NULL THEN 'page' ELSE 'viewport_page' END,
  'offset',skip,'limit',lim,'total',total,'returned',jsonb_array_length(rows),'next_offset',CASE WHEN skip+lim<total THEN skip+lim END,'complete',skip+lim>=total,'bounds',filters->'bounds'));
END $$;

CREATE OR REPLACE FUNCTION editorial.catalogue_matches(row_value jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.catalogue_matches_before_sites(row_value,filters-ARRAY['query','has_point','bounds','site_filters'])
 AND (coalesce(filters->>'query','')='' OR position(lower(filters->>'query') IN lower(coalesce(row_value->>'name','')||' '||coalesce((SELECT string_agg(p->>'address',' ') FROM jsonb_array_elements(row_value->'places') p),'')))>0)
 AND (filters->>'has_point' IS NULL OR EXISTS(SELECT FROM jsonb_array_elements(row_value->'places') p WHERE p->'geometry'<>'null')=(filters->>'has_point')::boolean)
 AND (filters->>'bounds' IS NULL OR EXISTS(SELECT FROM jsonb_array_elements(row_value->'places') p
  WHERE (p#>>'{geometry,coordinates,0}')::float8 BETWEEN (filters#>>'{bounds,0}')::float8 AND (filters#>>'{bounds,2}')::float8
   AND (p#>>'{geometry,coordinates,1}')::float8 BETWEEN (filters#>>'{bounds,1}')::float8 AND (filters#>>'{bounds,3}')::float8))
 AND (NOT filters ? 'site_filters' OR filters->'site_filters'='{}'::jsonb OR EXISTS(
  SELECT FROM jsonb_array_elements(row_value->'places') p WHERE editorial.catalogue_site_matches(p,filters->'site_filters')))
$$;


CREATE OR REPLACE FUNCTION editorial.catalogue_taxonomy(mode text,preparation uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; value jsonb;
BEGIN
 IF mode='trial' THEN
  value:=editorial.catalogue_taxonomy_before_sites(mode,preparation,expected,language);
  SELECT jsonb_set(value,'{vocabulary,access}',coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||kind,'axis','access','label',CASE kind WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE kind END)),'[]')) INTO value
  FROM(SELECT DISTINCT condition->>'type' AS kind FROM editorial.catalogue_rows(mode,preparation,language) r
   CROSS JOIN LATERAL jsonb_array_elements(editorial.catalogue_owned_sites(mode,preparation,r.entry_id,r.item_version_id,language)) site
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
  WHERE editorial.catalogue_matches(editorial.catalogue_row_document(to_jsonb(r),mode,preparation,language),filters))
 SELECT jsonb_build_object('statuses',coalesce((SELECT jsonb_agg(jsonb_build_object('value',status,'count',n) ORDER BY status) FROM (SELECT status,count(*) n FROM selected GROUP BY status) s),'[]'),
  'categories',coalesce((SELECT jsonb_agg(jsonb_build_object('value',category,'count',n) ORDER BY category) FROM (SELECT category,count(*) n FROM selected CROSS JOIN LATERAL unnest(categories) category GROUP BY category) c),'[]'))
 INTO result;
 RETURN snapshot||jsonb_build_object('facets',result);
END $$;

CREATE OR REPLACE FUNCTION editorial.catalogue_detail_before_published_sites(mode text,preparation uuid,entry uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; row_value jsonb; details jsonb; fields jsonb; value jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 SELECT editorial.catalogue_row_document(to_jsonb(r),mode,preparation,language) INTO row_value FROM editorial.catalogue_rows(mode,preparation,language) r WHERE r.entry_id=entry;
 IF row_value IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_entry_not_found'; END IF;
 IF mode='trial' THEN
  value:=editorial.read_preparation_item(preparation,entry,(row_value->>'item_version_id')::uuid);
  fields:=coalesce(value#>'{original,r2_detail}','{}')||coalesce(value#>'{draft,edits}','{}');
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO details FROM jsonb_each(fields) t(k,v)
   WHERE k IN ('description','contacts','conditions','costs','schedules','prestations');
 ELSE details:=editorial.catalogue_canonical_detail(entry,language); END IF;
 RETURN snapshot||jsonb_build_object('item',editorial.catalogue_summary(row_value,snapshot),'details',details);
END $$;

DROP FUNCTION editorial.catalogue_root_unfiltered(uuid,jsonb,integer,integer,text);
DROP FUNCTION editorial.catalogue_binding_matches(jsonb,jsonb);
DROP FUNCTION editorial.catalogue_filter_documents(text,uuid,text,text);
DROP FUNCTION editorial.catalogue_plain_root(uuid);
DROP FUNCTION editorial.catalogue_filter_document(jsonb,text,uuid,text);
DROP FUNCTION editorial.catalogue_root_filter_places(uuid,uuid,uuid);
DROP FUNCTION editorial.catalogue_root_filter_site_rows(uuid,uuid,uuid[]);
DROP FUNCTION editorial.catalogue_root_query_ids(uuid,text);
DROP FUNCTION editorial.catalogue_compact_places(jsonb);
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
