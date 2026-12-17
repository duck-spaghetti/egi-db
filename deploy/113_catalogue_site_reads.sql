-- Site-aware private catalogue reads; no public writer or manifest is introduced.
-- requires: 115_preparation_sites
BEGIN;
ALTER FUNCTION editorial.catalogue_rows(text,uuid,text) RENAME TO catalogue_rows_before_sites;
ALTER FUNCTION editorial.catalogue_matches(jsonb,jsonb) RENAME TO catalogue_matches_before_sites;
ALTER FUNCTION editorial.catalogue_filter(jsonb) RENAME TO catalogue_filter_before_sites;
ALTER FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) RENAME TO catalogue_detail_before_sites;

CREATE FUNCTION editorial.catalogue_owned_sites(mode text,pid uuid,entry uuid,revision uuid,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result jsonb:='[]'; site jsonb; envelope jsonb; geo jsonb; point jsonb; r record; namespace text;
BEGIN
 IF mode='trial' THEN
  envelope:=editorial.read_preparation_sites(pid,entry,revision);
  namespace:=CASE WHEN envelope->>'target_kind'='derived' THEN 'item/'||entry::text ELSE 'canonical' END;
  FOR site IN SELECT value FROM jsonb_array_elements(envelope->'sites') LOOP
   geo:=site->'geography';
   IF to_regprocedure('editorial.read_geographic_site(uuid,uuid,uuid)') IS NOT NULL THEN
    EXECUTE 'SELECT editorial.read_geographic_site($1,$2,$3)' INTO geo USING pid,entry,(site->>'binding_id')::uuid;
    geo:=geo->'geography';
   ELSIF jsonb_array_length(envelope->'sites')=1 AND to_regprocedure('editorial.read_item_geography(uuid,uuid)') IS NOT NULL THEN
    -- Compatibility is safe only for one explicit binding, never a first of many.
    EXECUTE 'SELECT editorial.read_item_geography($1,$2)' INTO geo USING pid,entry;
    geo:=geo->'geography';
   END IF;
   IF jsonb_typeof(geo) IS DISTINCT FROM 'object' OR geo->>'state' IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_site_projection_unavailable'; END IF;
   SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO geo FROM jsonb_each(geo) t(k,v)
    WHERE k IN ('state','valid','latitude','longitude','precision','method','directions','banner','useful','declared_doubt_pending','staged');
   point:=NULL;
   IF geo->>'latitude' IS NOT NULL AND geo->>'longitude' IS NOT NULL THEN
    point:=jsonb_build_object('type','Point','coordinates',jsonb_build_array(geo->'longitude',geo->'latitude')); END IF;
   result:=result||jsonb_build_array(jsonb_build_object('id',site->'site_id','site_id',site->'site_id',
    'site_namespace',namespace,'binding_id',site->'binding_id','binding_version_id',site->'binding_version_id',
    'site_version_id',site->'site_version_id','label',site->'label','address',site->'address',
    'geometry',point,'geography',geo,'filter_facts',jsonb_build_object('prestations',site#>'{effective,prestations}','conditions',site#>'{effective,conditions}')));
  END LOOP;
 ELSE
  FOR r IN SELECT sp.component_id,l.entity_id,l.revision_id,l.latitude,l.longitude,
    coalesce((SELECT string_agg(a.formatted,' · ' ORDER BY a.component_id) FROM data.addresses a WHERE a.revision_id=l.revision_id),'') address
   FROM data.service_places sp JOIN governance.published_heads h ON h.entity_id=sp.location_id
   JOIN data.location_revisions l ON l.revision_id=h.revision_id
   WHERE sp.revision_id=revision ORDER BY sp.component_id LOOP
   point:=CASE WHEN r.latitude IS NOT NULL AND r.longitude IS NOT NULL THEN
    jsonb_build_object('type','Point','coordinates',jsonb_build_array(r.longitude,r.latitude)) END;
   -- Read only actually published location heads, never a private frozen work revision.
   result:=result||jsonb_build_array(jsonb_build_object('id',r.entity_id,'site_id',r.entity_id,'site_namespace','canonical',
    'binding_id',r.component_id,'binding_version_id',revision,'site_version_id',r.revision_id,
    'label',r.address,'address',r.address,'geometry',point,'geography',NULL));
  END LOOP;
 END IF;
 RETURN result;
END $$;

CREATE FUNCTION editorial.catalogue_rows(mode text,preparation uuid,language text DEFAULT 'it')
RETURNS TABLE(entry_id uuid,item_id uuid,service_id uuid,item_version_id uuid,service_revision_id uuid,
 publication_id uuid,name text,address text,status text,categories text[],longitude float8,latitude float8,place_key text,proposal_count bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT DISTINCT ON (r.entry_id) r.entry_id,r.item_id,r.service_id,r.item_version_id,r.service_revision_id,r.publication_id,
 r.name,r.address,r.status,CASE WHEN mode='published' THEN coalesce((SELECT array_agg(DISTINCT coalesce(p.presentation_metadata->>'code',p.term_id::text))
  FROM taxonomy.assignments a JOIN api.public_taxonomy p ON p.term_id=a.term_id AND p.release_id=a.release_id
  WHERE a.revision_id=r.service_revision_id AND p.axis_code='need'),ARRAY[]::text[]) ELSE r.categories END,
 r.longitude,r.latitude,r.place_key,r.proposal_count FROM editorial.catalogue_rows_before_sites(mode,preparation,language) r
 ORDER BY r.entry_id,r.place_key NULLS LAST
$$;

CREATE FUNCTION editorial.catalogue_row_document(row_value jsonb,mode text,pid uuid,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE places jsonb;
BEGIN
 places:=editorial.catalogue_owned_sites(mode,pid,(row_value->>'entry_id')::uuid,
  coalesce((row_value->>'item_version_id')::uuid,(row_value->>'service_revision_id')::uuid),language);
 RETURN row_value||jsonb_build_object('places',places,'address',CASE WHEN jsonb_array_length(places)=1 THEN places#>'{0,address}' ELSE to_jsonb(''::text) END,
  'longitude',CASE WHEN jsonb_array_length(places)=1 THEN places#>'{0,geometry,coordinates,0}' END,
  'latitude',CASE WHEN jsonb_array_length(places)=1 THEN places#>'{0,geometry,coordinates,1}' END);
END $$;

CREATE FUNCTION editorial.catalogue_filter(filters jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; key text;
BEGIN
 PERFORM editorial.catalogue_filter_before_sites(filters-'site_filters');
 IF filters ? 'site_filters' THEN
  value:=filters->'site_filters';
  IF jsonb_typeof(value) IS DISTINCT FROM 'object' OR EXISTS(SELECT FROM jsonb_object_keys(value) k WHERE k NOT IN ('prestations','conditions')) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_filters'; END IF;
  FOR key IN SELECT jsonb_object_keys(value) LOOP
   IF jsonb_typeof(value->key) IS DISTINCT FROM 'array' OR jsonb_array_length(value->key)>100 OR
    EXISTS(SELECT FROM jsonb_array_elements(value->key) v WHERE jsonb_typeof(v)<>'string' OR length(v#>>'{}') NOT BETWEEN 1 AND 200) THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_site_filters'; END IF;
  END LOOP;
 END IF;
 RETURN filters;
END $$;

CREATE FUNCTION editorial.catalogue_site_matches(site jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT NOT EXISTS(SELECT FROM jsonb_array_elements_text(coalesce(filters->'prestations','[]')) wanted
   WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(coalesce(site#>'{filter_facts,prestations}','[]')) p WHERE p->>'code'=wanted))
 AND NOT EXISTS(SELECT FROM jsonb_array_elements_text(coalesce(filters->'conditions','[]')) wanted
   WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(coalesce(site#>'{filter_facts,conditions}','[]')) c WHERE c->>'type'=wanted))
$$;

CREATE FUNCTION editorial.catalogue_matches(row_value jsonb,filters jsonb) RETURNS boolean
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
  'services_with_point',count(*) FILTER(WHERE EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null')),
  'services_without_point',count(*) FILTER(WHERE NOT EXISTS(SELECT FROM jsonb_array_elements(v->'places') p WHERE p->'geometry'<>'null')),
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
CREATE FUNCTION editorial.catalogue_canonical_detail(service uuid,preferred text DEFAULT NULL,instant timestamptz DEFAULT statement_timestamp(),review_after interval DEFAULT NULL) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 WITH guard AS MATERIALIZED (SELECT governance.effective_contact_protections(service) AS state)
 SELECT jsonb_build_object('service_id',s.entity_id,'revision_id',s.revision_id,'publication_id',h.publication_id,'snapshot_sequence',(SELECT snapshot_sequence FROM api.public_sequence),
 'name',api.resolve_text(s.name_content_id,preferred),'description',api.resolve_text(s.description_content_id,preferred),'delivery_mode',s.delivery_mode,'operational_status',s.operational_status,'cost',jsonb_build_object('state',s.cost_state,'note',api.resolve_text(s.cost_note_content_id,preferred)),
 'valid_from',s.valid_from,'valid_until',s.valid_until,'closure_date',s.closure_date,'closure_reason',api.resolve_text(s.closure_reason_content_id,preferred),
 'places',(SELECT COALESCE(jsonb_agg(jsonb_build_object('location_id',p.location_id,'territory_id',p.territory_id,'area_description',api.resolve_text(p.area_description_content_id,preferred),'location_revision_id',l.revision_id,'name',api.resolve_text(l.name_content_id,preferred),'coordinate_state',l.coordinate_state,'latitude',l.latitude,'longitude',l.longitude,'parent_location_id',l.parent_location_id,'addresses',COALESCE((SELECT jsonb_agg(jsonb_build_object('kind',a.address_kind,'formatted',a.formatted,'line1',a.line1,'locality',a.locality,'postal_code',a.postal_code,'administrative_area',a.administrative_area,'country_code',a.country_code) ORDER BY a.component_id) FROM data.addresses a WHERE a.revision_id=l.revision_id),'[]'::jsonb))),'[]'::jsonb) FROM data.service_places p LEFT JOIN governance.published_heads lh ON lh.entity_id=p.location_id LEFT JOIN data.location_revisions l ON l.revision_id=lh.revision_id WHERE p.revision_id=s.revision_id),
 'organizations',COALESCE((SELECT jsonb_agg(jsonb_build_object('organization_id',o.organization_id,'role',o.role_code,'revision_id',org.revision_id,'name',api.resolve_text(org.name_content_id,preferred),'description',api.resolve_text(org.description_content_id,preferred),'website',org.website) ORDER BY o.component_id) FROM data.service_organizations o JOIN governance.published_heads oh ON oh.entity_id=o.organization_id JOIN data.organization_revisions org ON org.revision_id=oh.revision_id WHERE o.revision_id=s.revision_id),'[]'::jsonb),
 'contacts',COALESCE((SELECT jsonb_agg(jsonb_build_object('component_id',ep.component_id,'link_component_id',ep.link_component_id,'subject_entity_id',ep.subject_entity_id,'scope',ep.subject_scope,'channel',ep.channel_type,'value',ep.value,'purpose',ep.purpose_code,'label',api.resolve_text(ep.label_content_id,preferred),'opening',api.opening(ep.subject_entity_id,instant,'contact',ep.component_id),
 'verification',COALESCE((SELECT jsonb_agg(jsonb_build_object('scope',v.scope_kind,'component_id',v.component_id,'field',v.field_code,'checked_at',v.checked_at,'outcome',v.outcome,'warning',CASE WHEN review_after IS NULL THEN 'threshold_not_configured' WHEN v.checked_at+review_after<instant THEN 'review_due' ELSE NULL END)) FROM governance.verifications v JOIN governance.published_heads vh ON vh.revision_id=v.revision_id WHERE vh.entity_id=ep.subject_entity_id AND (v.scope_kind='page' OR v.component_id=ep.component_id OR (v.scope_kind='field' AND v.field_code='contact'))),'[]'::jsonb)) ORDER BY ep.sort_order,ep.component_id,ep.link_component_id)
 FROM (
 SELECT c.component_id,c.entity_id AS subject_entity_id,'service'::text AS subject_scope,c.channel_type,c.value,c.purpose_code,c.label_content_id,c.sort_order,NULL::uuid AS link_component_id FROM data.contact_entries c WHERE c.revision_id=s.revision_id AND c.is_public
 UNION ALL
 SELECT c.component_id,c.entity_id,e.entity_kind,c.channel_type,c.value,COALESCE(link.purpose_code,c.purpose_code),COALESCE(link.label_content_id,c.label_content_id),c.sort_order,link.component_id FROM data.service_contact_links link JOIN governance.published_heads target ON target.entity_id=link.target_entity_id JOIN data.contact_entries c ON c.revision_id=target.revision_id AND c.component_id=link.target_contact_component_id JOIN data.entities e ON e.entity_id=c.entity_id WHERE link.revision_id=s.revision_id AND c.is_public
 )ep WHERE governance.contact_allowed_by_protection((SELECT state FROM guard),ep.channel_type,ep.value,
 (SELECT original_text FROM i18n.content_units WHERE content_id=ep.label_content_id),false)),'[]'::jsonb),
 'conditions',COALESCE((SELECT jsonb_agg(jsonb_build_object('component_id',c.component_id,'kind',c.condition_kind,'state',c.requirement_state,'details',api.resolve_text(c.details_content_id,preferred)) ORDER BY c.component_id) FROM data.access_conditions c WHERE c.revision_id=s.revision_id),'[]'::jsonb),
 'service_languages',COALESCE((SELECT jsonb_agg(jsonb_build_object('language',l.language_code,'availability',l.availability_kind,'note',api.resolve_text(l.note_content_id,preferred))) FROM data.service_languages l WHERE l.revision_id=s.revision_id),'[]'::jsonb),
 'territories',COALESCE((SELECT jsonb_agg(m.territory_id ORDER BY m.territory_id) FROM geo.service_memberships m WHERE m.revision_id=s.revision_id),'[]'::jsonb),
 'coverage',COALESCE((SELECT jsonb_agg(jsonb_build_object('territory_id',c.territory_id,'geometry',public.ST_AsGeoJSON(c.geometry)::jsonb,'description',api.resolve_text(c.description_content_id,preferred))) FROM geo.service_coverage c WHERE c.revision_id=s.revision_id),'[]'::jsonb),
 'classifications',COALESCE((SELECT jsonb_agg(jsonb_build_object('territory_id',a.territory_id,'adoption_id',a.adoption_id,'release_id',a.release_id,'term_id',a.term_id,'axis',ax.code,'label',api.resolve_text(l.content_id,preferred))) FROM taxonomy.assignments a JOIN taxonomy.release_terms rt USING(release_id,term_id) JOIN taxonomy.terms t ON t.entity_id=a.term_id JOIN taxonomy.axes ax ON ax.axis_id=t.axis_id JOIN i18n.revision_content_links l ON l.revision_id=rt.term_revision_id AND l.field_code='name' WHERE a.revision_id=s.revision_id),'[]'::jsonb),
 'weekly_hours',COALESCE((SELECT jsonb_agg(to_jsonb(w)-'entity_id'-'revision_id' ORDER BY w.schedule_id,w.iso_weekday,w.opens_at) FROM api.weekly_hours w WHERE w.revision_id=s.revision_id),'[]'::jsonb),'opening',api.opening(s.entity_id,instant),
 'sources',COALESCE((SELECT jsonb_agg(to_jsonb(a)-'entity_id'-'revision_id') FROM api.source_attributions a WHERE a.entity_id=s.entity_id),'[]'::jsonb),
 'verification',jsonb_build_object('checks',COALESCE((SELECT jsonb_agg(jsonb_build_object('scope',v.scope_kind,'field',v.field_code,'component_id',v.component_id,'checked_at',v.checked_at,'outcome',v.outcome,'warning',CASE WHEN review_after IS NULL THEN 'threshold_not_configured' WHEN v.checked_at+review_after<instant THEN 'review_due' ELSE NULL END) ORDER BY v.checked_at) FROM governance.verifications v WHERE v.revision_id=s.revision_id),'[]'::jsonb),'page_state',CASE WHEN EXISTS(SELECT FROM governance.verifications v WHERE v.revision_id=s.revision_id AND v.scope_kind='page' AND v.outcome='confirmed') THEN 'verified_with_scope' ELSE 'unverified' END,'warning',CASE WHEN NOT EXISTS(SELECT FROM governance.verifications v WHERE v.revision_id=s.revision_id) THEN 'no_verification' WHEN review_after IS NULL THEN 'threshold_not_configured' ELSE NULL END))
 FROM governance.published_heads h JOIN data.service_revisions s USING(revision_id) WHERE s.entity_id=service
$$;
CREATE FUNCTION editorial.catalogue_detail(mode text,preparation uuid,entry uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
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
DO $$ DECLARE signature text; BEGIN
 FOR signature IN SELECT oid::regprocedure::text FROM pg_proc WHERE pronamespace='editorial'::regnamespace AND proname IN
  ('catalogue_owned_sites','catalogue_row_document','catalogue_canonical_detail','catalogue_rows','catalogue_filter','catalogue_site_matches','catalogue_matches') LOOP
  EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC,egi_writer,egi_editorial',signature);
 END LOOP;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION editorial.catalogue_detail_before_sites(text,uuid,uuid,jsonb,text) FROM egi_writer;
GRANT EXECUTE ON FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) TO egi_writer;

ALTER FUNCTION editorial.catalogue_display_fields(jsonb) RENAME TO catalogue_display_before_sites;
CREATE FUNCTION editorial.catalogue_display_fields(row_value jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; offers jsonb; names jsonb;
BEGIN
 value:=editorial.catalogue_display_before_sites(row_value);
 IF row_value->>'item_id' IS NOT NULL THEN RETURN value; END IF;
 SELECT coalesce(jsonb_agg(DISTINCT p.presentation_metadata||jsonb_build_object('code',coalesce(p.presentation_metadata->>'code',p.term_id::text),
  'term_id',p.term_id,'axis','offer','need',p.presentation_metadata->'need','label',api.resolve_text(p.name_content_id,'it')->>'text')),'[]') INTO offers
 FROM taxonomy.assignments a JOIN api.public_taxonomy p ON p.term_id=a.term_id AND p.release_id=a.release_id
 WHERE a.revision_id=(row_value->>'service_revision_id')::uuid AND p.axis_code='offer';
 SELECT coalesce(jsonb_agg(DISTINCT name),'[]') INTO names FROM api.source_attributions WHERE entity_id=(row_value->>'service_id')::uuid;
 RETURN value||jsonb_build_object('offers',offers,'source_names',names);
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_display_fields(jsonb),editorial.catalogue_display_before_sites(jsonb) FROM PUBLIC,egi_writer,egi_editorial;

ALTER FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text) RENAME TO catalogue_taxonomy_before_sites;
CREATE FUNCTION editorial.catalogue_taxonomy(mode text,preparation uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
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
REVOKE ALL ON FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text) FROM PUBLIC;
REVOKE ALL ON FUNCTION editorial.catalogue_taxonomy_before_sites(text,uuid,jsonb,text) FROM egi_writer;
GRANT EXECUTE ON FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text) TO egi_writer;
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
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
