-- Published site facts use only published service revisions and released taxonomy.
-- requires: 113_catalogue_site_reads
BEGIN;
CREATE FUNCTION editorial.catalogue_released_alias(axis text,code text,need text DEFAULT NULL,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE matches jsonb;
BEGIN
 SELECT coalesce(jsonb_agg(DISTINCT jsonb_build_object('term_id',term_id,'axis',axis_code,
   'code',coalesce(presentation_metadata->>'code',term_id::text),'need',presentation_metadata->'need',
   'label',api.resolve_text(name_content_id,language)->>'text','mapping_status','mapped')),'[]') INTO matches
 FROM api.public_taxonomy WHERE axis_code=axis
 AND (presentation_metadata->>'code'=code OR term_id::text=code OR presentation_metadata->'original_codes' ? code)
 AND (need IS NULL OR presentation_metadata->>'need'=need);
 IF jsonb_array_length(matches)>1 THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='ambiguous_catalogue_semantics'; END IF;
 RETURN matches->0;
END $$;

CREATE FUNCTION editorial.catalogue_map_published_prestations(values_in jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb:='[]'; value jsonb; need jsonb; term jsonb;
BEGIN
 FOR value IN SELECT v FROM jsonb_array_elements(coalesce(values_in,'[]')) t(v) LOOP
  need:=editorial.catalogue_released_alias('need',value->>'category',NULL,language);
  term:=editorial.catalogue_released_alias('offer',value->>'code',coalesce(need->>'code',value->>'category'),language);
  result:=result||jsonb_build_array(value||jsonb_build_object('source_code',value->'code',
   'code',coalesce(term->>'code','unmapped/offer/'||coalesce(value->>'category','')||'/'||coalesce(value->>'code','')),
   'category',coalesce(need->'code',value->'category'),'term_id',term->'term_id',
   'label',coalesce(term->'label',value->'label'),'mapping_status',CASE WHEN term IS NULL THEN 'unmapped' ELSE 'mapped' END));
 END LOOP;
 RETURN result;
END $$;

ALTER FUNCTION editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text) RENAME TO catalogue_sites_before_published;
CREATE FUNCTION editorial.catalogue_owned_sites(mode text,pid uuid,entry uuid,revision uuid,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE places jsonb; result jsonb:='[]'; place jsonb; specific jsonb; base_p jsonb; base_access jsonb;
 effective_p jsonb; conditions jsonb; access_values jsonb; condition_value jsonb; mapped jsonb;
BEGIN
 places:=editorial.catalogue_sites_before_published(mode,pid,entry,revision,language);
 IF mode='trial' THEN
  FOR place IN SELECT v FROM jsonb_array_elements(places) t(v) LOOP
   SELECT coalesce(jsonb_agg(jsonb_build_object('code','cm-condition/'||(c->>'type'),'label',CASE c->>'type' WHEN 'appointment' THEN 'Su appuntamento' WHEN 'documents' THEN 'Documenti richiesti' ELSE c->>'type' END)),'[]') INTO access_values
    FROM jsonb_array_elements(coalesce(place#>'{filter_facts,conditions}','[]')) c WHERE c->>'type' IS NOT NULL;
   result:=result||jsonb_build_array(jsonb_set(place,'{filter_facts,access}',access_values));
  END LOOP;
  RETURN result;
 END IF;
 IF NOT EXISTS(SELECT FROM governance.published_heads h JOIN data.service_revisions s USING(revision_id) WHERE s.revision_id=revision AND s.entity_id=entry) THEN
  RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='published_service_not_found'; END IF;
 SELECT coalesce(jsonb_agg(DISTINCT jsonb_build_object('code',coalesce(p.presentation_metadata->>'code',p.term_id::text),
   'label',api.resolve_text(p.name_content_id,language)->>'text','category',p.presentation_metadata->'need')),'[]') INTO base_p
 FROM taxonomy.assignments a JOIN api.public_taxonomy p ON p.term_id=a.term_id AND p.release_id=a.release_id WHERE a.revision_id=revision AND p.axis_code='offer';
 SELECT coalesce(jsonb_agg(DISTINCT jsonb_build_object('code',coalesce(p.presentation_metadata->>'code',p.term_id::text),
   'term_id',p.term_id,'label',api.resolve_text(p.name_content_id,language)->>'text')),'[]') INTO base_access
 FROM taxonomy.assignments a JOIN api.public_taxonomy p ON p.term_id=a.term_id AND p.release_id=a.release_id WHERE a.revision_id=revision AND p.axis_code='access';
 FOR place IN SELECT v FROM jsonb_array_elements(places) t(v) LOOP
  SELECT coalesce(d.specific,'{}') INTO specific FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
   WHERE p.revision_id=revision AND p.component_id=(place->>'binding_id')::uuid;
  specific:=coalesce(specific,'{}');
  effective_p:=editorial.catalogue_map_published_prestations(coalesce(specific->'prestations',base_p),language);
  IF specific ? 'conditions' THEN
   conditions:=specific->'conditions';access_values:='[]';
   FOR condition_value IN SELECT v FROM jsonb_array_elements(conditions) t(v) LOOP
    mapped:=editorial.catalogue_released_alias('access',condition_value->>'type',NULL,language);
    access_values:=access_values||jsonb_build_array(jsonb_build_object('code',coalesce(mapped->>'code','cm-condition/'||(condition_value->>'type')),
     'term_id',mapped->'term_id','label',coalesce(mapped->>'label',condition_value->>'type'),
     'mapping_status',CASE WHEN mapped IS NULL THEN 'unmapped' ELSE 'mapped' END));
   END LOOP;
  ELSE
   access_values:=base_access;
   SELECT coalesce(jsonb_agg(jsonb_build_object('type',c.condition_kind,'text',api.resolve_text(c.details_content_id,language)->>'text')),'[]') INTO conditions
    FROM data.access_conditions c WHERE c.revision_id=revision;
  END IF;
  result:=result||jsonb_build_array(place||jsonb_build_object('filter_facts',jsonb_build_object('prestations',effective_p,'conditions',conditions,'access',access_values)));
 END LOOP;
 RETURN result;
END $$;

ALTER FUNCTION editorial.catalogue_filter(jsonb) RENAME TO catalogue_filter_before_published;
CREATE FUNCTION editorial.catalogue_filter(filters jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE access_values jsonb;
BEGIN
 PERFORM editorial.catalogue_filter_before_published(CASE WHEN filters#>'{site_filters,access}' IS NOT NULL THEN jsonb_set(filters,'{site_filters}',(filters->'site_filters')-'access') ELSE filters END);
 access_values:=filters#>'{site_filters,access}';
 IF access_values IS NOT NULL AND (jsonb_typeof(access_values)<>'array' OR jsonb_array_length(access_values)>100 OR
  EXISTS(SELECT FROM jsonb_array_elements(access_values) v WHERE jsonb_typeof(v)<>'string' OR length(v#>>'{}') NOT BETWEEN 1 AND 200)) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_filters'; END IF;
 RETURN filters;
END $$;
ALTER FUNCTION editorial.catalogue_site_matches(jsonb,jsonb) RENAME TO catalogue_site_matches_before_published;
CREATE FUNCTION editorial.catalogue_site_matches(site jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT editorial.catalogue_site_matches_before_published(site,filters-'access')
 AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(coalesce(filters->'access','[]')) wanted WHERE NOT EXISTS(
  SELECT FROM jsonb_array_elements(coalesce(site#>'{filter_facts,access}','[]')) tag WHERE tag->>'code'=wanted))
$$;

ALTER FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) RENAME TO catalogue_detail_before_published_sites;
CREATE FUNCTION editorial.catalogue_detail(mode text,preparation uuid,entry uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb; specifics jsonb; binding_key text; specific_value jsonb; filtered_contacts jsonb; protection_state jsonb;
BEGIN
 result:=editorial.catalogue_detail_before_published_sites(mode,preparation,entry,expected,language);
 IF mode='published' THEN
  SELECT coalesce(jsonb_object_agg(p.component_id::text,coalesce(d.specific,'{}')),'{}') INTO specifics
   FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
   JOIN governance.published_heads h ON h.revision_id=p.revision_id
   WHERE p.revision_id=(result#>>'{item,service_revision_id}')::uuid AND h.entity_id=entry;
  protection_state:=governance.effective_contact_protections(entry);
  FOR binding_key,specific_value IN SELECT k,v FROM jsonb_each(specifics) t(k,v) LOOP
   IF specific_value ? 'contacts' THEN
    SELECT coalesce(jsonb_agg(c),'[]') INTO filtered_contacts FROM jsonb_array_elements(specific_value->'contacts') c
     WHERE governance.contact_allowed_by_protection(protection_state,CASE c->>'channel' WHEN 'website' THEN 'web' ELSE c->>'channel' END,
      c->>'value',coalesce(c->>'display',c->>'value'),false);
    specifics:=jsonb_set(specifics,ARRAY[binding_key,'contacts'],filtered_contacts);
   END IF;
  END LOOP;
  result:=result||jsonb_build_object('published_site_specifics',specifics);
 END IF;
 RETURN result;
END $$;
DO $$ DECLARE signature text; BEGIN
 FOR signature IN SELECT oid::regprocedure::text FROM pg_proc WHERE pronamespace='editorial'::regnamespace AND proname IN
  ('catalogue_released_alias','catalogue_map_published_prestations','catalogue_sites_before_published','catalogue_owned_sites',
   'catalogue_filter_before_published','catalogue_filter','catalogue_site_matches_before_published','catalogue_site_matches',
   'catalogue_detail_before_published_sites','catalogue_detail') LOOP
  EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC,egi_writer,egi_editorial',signature);
 END LOOP;
END $$;
GRANT EXECUTE ON FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) TO egi_writer;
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
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1,vocabulary_revision=vocabulary_revision+1;
COMMIT;
