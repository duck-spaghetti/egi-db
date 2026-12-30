-- Deploy egi_database:110_catalogue_reads
-- requires: 101_preparation_bindings 102_preparation_derivation
BEGIN;

CREATE TABLE editorial.catalogue_read_revisions (
 singleton boolean PRIMARY KEY DEFAULT true CHECK(singleton),
 epoch uuid NOT NULL DEFAULT gen_random_uuid(),
 data_revision bigint NOT NULL DEFAULT 1,
 metadata_revision bigint NOT NULL DEFAULT 1,
 vocabulary_revision bigint NOT NULL DEFAULT 1
);
INSERT INTO editorial.catalogue_read_revisions DEFAULT VALUES;
REVOKE ALL ON editorial.catalogue_read_revisions FROM PUBLIC,egi_writer,egi_editorial;

CREATE FUNCTION editorial.bump_catalogue_read_revision() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 UPDATE editorial.catalogue_read_revisions SET
  data_revision=data_revision+CASE WHEN TG_ARGV[0]='data' THEN 1 ELSE 0 END,
  metadata_revision=metadata_revision+CASE WHEN TG_ARGV[0]='metadata' THEN 1 ELSE 0 END,
  vocabulary_revision=vocabulary_revision+CASE WHEN TG_ARGV[0]='vocabulary' THEN 1 ELSE 0 END;
 RETURN NULL;
END $$;
DO $$ DECLARE name text; kind text; BEGIN
 FOR name,kind IN SELECT * FROM (VALUES
 ('editorial.catalogue_cards','data'),('editorial.catalogue_versions','data'),
 ('editorial.catalogue_findings','data'),('editorial.catalogue_events','data'),
 ('editorial.preparation_work_heads','data'),('editorial.preparation_work_versions','data'),
 ('governance.working_heads','data'),('governance.published_heads','data'),
 ('governance.contact_protections','data'),('governance.contact_protection_scopes','data'),('governance.contact_protection_resolutions','data'),
 ('editorial.preparation_library','metadata'),('editorial.preparation_members','metadata'),
 ('editorial.preparation_library_grants','metadata'),('governance.actors','metadata'),('governance.actor_grants','metadata'),
 ('editorial.catalogue_archives','vocabulary'),('taxonomy.assignments','vocabulary'),
 ('taxonomy.territory_adoptions','vocabulary'),('taxonomy.release_terms','vocabulary'),
 ('i18n.translation_heads','vocabulary'),('i18n.territory_language_priorities','vocabulary')
 ) changes(name,kind) LOOP
  EXECUTE format('CREATE TRIGGER catalogue_read_revision AFTER INSERT OR UPDATE OR DELETE ON %s FOR EACH STATEMENT EXECUTE FUNCTION editorial.bump_catalogue_read_revision(%L)',name,kind);
 END LOOP;
END $$;

CREATE FUNCTION editorial.catalogue_geo_revision() RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE result text;
BEGIN
 -- A owns this optional metadata-only seam. No journal table privileges are added.
 IF to_regprocedure('editorial.geographic_catalogue_revision()') IS NULL OR
    to_regprocedure('editorial.read_item_geography(uuid,uuid)') IS NULL THEN RETURN NULL; END IF;
 EXECUTE 'SELECT editorial.geographic_catalogue_revision()' INTO result;
 IF result IS NULL OR length(result) NOT BETWEEN 1 AND 256 THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_revision_unavailable'; END IF;
 RETURN result;
END $$;

CREATE FUNCTION editorial.catalogue_snapshot(mode text,preparation uuid DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid:=editorial.library_actor(); entry editorial.preparation_library;
 revisions editorial.catalogue_read_revisions; key text; geo_revision text; vocabulary jsonb;
BEGIN
 IF current_setting('transaction_isolation') NOT IN ('repeatable read','serializable') THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='catalogue_repeatable_read_required'; END IF;
 IF mode IS NULL OR mode NOT IN ('trial','published') OR (mode='trial' AND preparation IS NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_context'; END IF;
 IF mode='trial' THEN
  entry:=editorial.library_authorize(preparation);
  IF entry.state<>'working' OR entry.binding_kind NOT IN ('cm_catalogue','derived') THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_library_only'; END IF;
  key:='trial/'||preparation::text;
 ELSE
  IF preparation IS NOT NULL THEN
   PERFORM editorial.library_authorize(preparation);
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='publication_lineage_unavailable'; END IF;
  key:='published';
 END IF;
 SELECT * INTO STRICT revisions FROM editorial.catalogue_read_revisions;
 IF mode='trial' THEN
  SELECT payload INTO vocabulary FROM editorial.catalogue_archives WHERE archive='metadata';
  IF vocabulary IS NULL OR jsonb_typeof(vocabulary->'categories') IS DISTINCT FROM 'array' OR
    jsonb_typeof(vocabulary->'concepts') IS DISTINCT FROM 'array' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='catalogue_vocabulary_unavailable'; END IF;
  geo_revision:=editorial.catalogue_geo_revision();
 END IF;
 RETURN jsonb_build_object('schema_version',1,'row_schema_version',1,'access_scope','local',
  'context_key',key,'catalogue_id','egi-live','mode',mode,'preparation_id',preparation,
  'preparation_revision',entry.metadata_revision,
  'catalogue_revision',preparation.digest(jsonb_build_object('context',key,'epoch',revisions.epoch,'data',revisions.data_revision,
   'metadata',revisions.metadata_revision,'vocabulary',revisions.vocabulary_revision,'geography',geo_revision)),
  'vocabulary_revision',revisions.vocabulary_revision::text,'geography_revision',geo_revision,
  'geography_available',geo_revision IS NOT NULL,
  'geography_unavailable_reason',CASE WHEN mode='published' THEN 'publication_geography_snapshot_unavailable'
    WHEN geo_revision IS NULL THEN 'geographic_revision_provider_unavailable' END,
  'readiness',jsonb_build_object('available',false,'reason','publication_policy_unavailable'));
END $$;

CREATE FUNCTION editorial.check_catalogue_snapshot(expected jsonb,current_snapshot jsonb) RETURNS void
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE key text;
BEGIN
 IF jsonb_typeof(expected) IS DISTINCT FROM 'object' OR expected->>'row_schema_version' IS DISTINCT FROM '1'
  OR expected->>'catalogue_revision' IS NULL OR expected->>'context_key' IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_snapshot'; END IF;
 FOREACH key IN ARRAY ARRAY['context_key','mode','preparation_id','preparation_revision',
  'catalogue_revision','vocabulary_revision','geography_revision'] LOOP
  IF expected->key IS DISTINCT FROM current_snapshot->key THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_changed'; END IF;
 END LOOP;
END $$;

CREATE FUNCTION editorial.catalogue_filter(filters jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; key text;
BEGIN
 IF jsonb_typeof(filters) IS DISTINCT FROM 'object' OR EXISTS(SELECT FROM jsonb_object_keys(filters) k
  WHERE k NOT IN ('query','category','status','has_point','proposals','bounds')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filters'; END IF;
 FOREACH key IN ARRAY ARRAY['query','category','status'] LOOP
  IF filters ? key AND jsonb_typeof(filters->key) NOT IN ('null','string') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filters'; END IF;
 END LOOP;
 IF length(coalesce(filters->>'query',''))>200 OR length(coalesce(filters->>'category',''))>200 OR
  (filters->>'status' IS NOT NULL AND filters->>'status' NOT IN ('active','inactive','temporarily_closed','defunct','unknown')) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filters'; END IF;
 FOREACH key IN ARRAY ARRAY['has_point','proposals'] LOOP
  IF filters ? key AND jsonb_typeof(filters->key) NOT IN ('null','boolean') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_filters'; END IF;
 END LOOP;
 IF filters ? 'bounds' AND filters->'bounds'<>'null'::jsonb THEN
  value:=filters->'bounds';
  IF jsonb_typeof(value) IS DISTINCT FROM 'array' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_bounds'; END IF;
  IF jsonb_array_length(value)<>4 OR EXISTS(SELECT FROM jsonb_array_elements(value) v WHERE jsonb_typeof(v)<>'number') THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_bounds'; END IF;
  IF (value->>0)::numeric NOT BETWEEN -180 AND 180 OR (value->>2)::numeric NOT BETWEEN -180 AND 180 OR
     (value->>1)::numeric NOT BETWEEN -90 AND 90 OR (value->>3)::numeric NOT BETWEEN -90 AND 90 OR
     (value->>0)::numeric>(value->>2)::numeric OR (value->>1)::numeric>(value->>3)::numeric THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_bounds'; END IF;
 END IF;
 RETURN filters;
END $$;

CREATE FUNCTION editorial.catalogue_categories(summary jsonb,draft jsonb) RETURNS text[]
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE before_codes text[]; after_codes text[];
BEGIN
 SELECT coalesce(array_agg(DISTINCT value->>'category' ORDER BY value->>'category') FILTER(WHERE value->>'category' IS NOT NULL),ARRAY[]::text[])
 INTO before_codes FROM jsonb_array_elements(coalesce(summary#>'{contract,service,prestations}','[]'));
 IF draft#>'{edits,prestations}' IS NOT NULL THEN
  SELECT coalesce(array_agg(DISTINCT value->>'category' ORDER BY value->>'category') FILTER(WHERE value->>'category' IS NOT NULL),ARRAY[]::text[])
  INTO after_codes FROM jsonb_array_elements(draft#>'{edits,prestations}');
  IF after_codes IS DISTINCT FROM before_codes THEN RETURN after_codes; END IF;
 END IF;
 IF cardinality(before_codes)>0 THEN RETURN before_codes; END IF;
 RETURN CASE WHEN summary#>>'{category,code}' IS NOT NULL THEN ARRAY[summary#>>'{category,code}'] ELSE ARRAY[]::text[] END;
END $$;

CREATE FUNCTION editorial.catalogue_active_proposals(preparation uuid,k text) RETURNS bigint
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 SELECT count(*) FROM editorial.preparation_library p JOIN editorial.catalogue_findings f
 ON f.archive=p.active_archive AND f.run=p.active_run AND f.source_key=k
 LEFT JOIN LATERAL (SELECT e.decision FROM editorial.catalogue_events e
  WHERE (e.archive,e.run,e.finding,e.source_key)=(f.archive,f.run,f.finding,f.source_key)
  ORDER BY e.version DESC LIMIT 1) recent ON true
 WHERE p.preparation_id=preparation AND jsonb_array_length(f.payload->'options')>0
 AND coalesce(recent.decision,f.payload->'decision')->>'action' IN ('pending','deferred')
$$;
CREATE INDEX catalogue_findings_owned_run ON editorial.catalogue_findings(source_key,archive,run);

CREATE FUNCTION editorial.catalogue_rows(mode text,preparation uuid,language text DEFAULT 'it')
RETURNS TABLE(entry_id uuid,item_id uuid,service_id uuid,item_version_id uuid,service_revision_id uuid,
 publication_id uuid,name text,address text,status text,categories text[],longitude float8,latitude float8,place_key text,proposal_count bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
 WITH trial AS (
  SELECT m.*,c.summary,coalesce(v.draft,h.draft,'{}') AS draft,
   coalesce(v.version_id,h.revision_id) AS item_version,
   h.revision_id AS canonical_revision,coalesce(v.item_state,'active') AS state,
   l.longitude AS root_longitude,l.latitude AS root_latitude,l.entity_id AS location_id
  FROM editorial.preparation_members m LEFT JOIN editorial.catalogue_cards c USING(source_key)
  LEFT JOIN editorial.catalogue_heads h USING(source_key)
  LEFT JOIN editorial.preparation_work_heads ph USING(item_id)
  LEFT JOIN editorial.preparation_work_versions v ON v.item_id=ph.item_id AND v.version_id=ph.version_id
  LEFT JOIN editorial.preparation_item_origins origin ON origin.item_id=m.item_id
  LEFT JOIN editorial.catalogue_cards base ON base.source_key=origin.base_source_key
  LEFT JOIN data.service_places place ON place.revision_id=h.revision_id
  LEFT JOIN governance.working_heads lh ON lh.entity_id=place.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=lh.revision_id
  WHERE mode='trial' AND m.preparation_id=preparation
 ), owned AS (
  SELECT t.*,coalesce(t.summary,b.summary) AS base_summary,
   coalesce(t.draft->'geography',t.draft->'source_geography','{}') AS staged
  FROM trial t LEFT JOIN editorial.preparation_item_origins o USING(item_id)
  LEFT JOIN editorial.catalogue_cards b ON b.source_key=o.base_source_key
 )
 SELECT o.item_id,o.item_id,o.canonical_service_id,o.item_version,o.canonical_revision,NULL::uuid,
  coalesce(o.draft#>>'{edits,name}',o.base_summary->>'name',''),
  coalesce(o.draft#>>'{edits,address}',o.base_summary->>'address',''),
  coalesce(o.draft#>>'{edits,operational_status}',o.base_summary->>'status','unknown'),
  editorial.catalogue_categories(o.base_summary,o.draft),
  CASE WHEN o.source_key IS NULL THEN (o.staged->>'longitude')::float8 ELSE o.root_longitude END,
  CASE WHEN o.source_key IS NULL THEN (o.staged->>'latitude')::float8 ELSE o.root_latitude END,
  CASE WHEN o.source_key IS NULL THEN 'private/'||o.item_id::text ELSE o.location_id::text END,
  editorial.catalogue_active_proposals(preparation,o.source_key)
 FROM owned o WHERE o.state='active'
 UNION ALL
 SELECT s.entity_id,NULL::uuid,s.entity_id,NULL::uuid,s.revision_id,p.publication_id,
  coalesce(api.resolve_text(s.name_content_id,language)->>'text',''),
  coalesce((SELECT string_agg(a.formatted,' · ' ORDER BY a.component_id) FROM data.addresses a WHERE a.revision_id=l.revision_id),''),
  s.operational_status,coalesce((SELECT array_agg(DISTINCT a.term_id::text ORDER BY a.term_id::text)
    FROM taxonomy.assignments a WHERE a.revision_id=s.revision_id),ARRAY[]::text[]),
  l.longitude,l.latitude,l.entity_id::text,0::bigint
 FROM governance.published_heads p JOIN data.service_revisions s ON s.revision_id=p.revision_id
 LEFT JOIN data.service_places sp ON sp.revision_id=s.revision_id
 LEFT JOIN governance.published_heads lp ON lp.entity_id=sp.location_id
 LEFT JOIN data.location_revisions l ON l.revision_id=lp.revision_id
 WHERE mode='published' AND (
  l.latitude IS NOT NULL AND l.longitude IS NOT NULL OR
  s.delivery_mode='telephone' AND EXISTS(SELECT FROM api.service_contacts c WHERE c.service_id=s.entity_id AND c.channel_type IN ('phone','whatsapp') AND btrim(c.value)<>'') OR
  s.delivery_mode='online' AND EXISTS(SELECT FROM api.service_contacts c WHERE c.service_id=s.entity_id AND c.channel_type IN ('web','email') AND btrim(c.value)<>''))
$$;

CREATE FUNCTION editorial.catalogue_matches(row_value jsonb,filters jsonb) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
 SELECT (coalesce(filters->>'query','')='' OR position(lower(filters->>'query') IN lower(coalesce(row_value->>'name','')||' '||coalesce(row_value->>'address','')))>0)
 AND (filters->>'category' IS NULL OR row_value->'categories' ? (filters->>'category'))
 AND (filters->>'status' IS NULL OR row_value->>'status'=filters->>'status')
 AND (filters->>'has_point' IS NULL OR (row_value->>'latitude' IS NOT NULL AND row_value->>'longitude' IS NOT NULL)=(filters->>'has_point')::boolean)
 AND (filters->>'proposals' IS NULL OR ((row_value->>'proposal_count')::bigint>0)=(filters->>'proposals')::boolean)
 AND (filters->>'bounds' IS NULL OR (row_value->>'longitude')::float8 BETWEEN (filters#>>'{bounds,0}')::float8 AND (filters#>>'{bounds,2}')::float8
  AND (row_value->>'latitude')::float8 BETWEEN (filters#>>'{bounds,1}')::float8 AND (filters#>>'{bounds,3}')::float8)
$$;

CREATE FUNCTION editorial.catalogue_safe_geography(snapshot jsonb,item uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE value jsonb; result jsonb;
BEGIN
 IF snapshot->>'mode'<>'trial' OR NOT (snapshot->>'geography_available')::boolean THEN RETURN NULL; END IF;
 EXECUTE 'SELECT editorial.read_item_geography($1,$2)' INTO value
  USING (snapshot->>'preparation_id')::uuid,item;
 value:=value->'geography';
 IF jsonb_typeof(value) IS DISTINCT FROM 'object' OR value->>'state' IS NULL OR jsonb_typeof(value->'valid') IS DISTINCT FROM 'boolean' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_projection_unavailable'; END IF;
 SELECT jsonb_object_agg(k,v) INTO result FROM jsonb_each(value) payload(k,v)
 WHERE k IN ('state','valid','latitude','longitude','precision','method','directions','banner');
 RETURN result;
END $$;

CREATE FUNCTION editorial.catalogue_summary(row_value jsonb,snapshot jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE point jsonb; geography jsonb;
BEGIN
 IF row_value->>'latitude' IS NOT NULL AND row_value->>'longitude' IS NOT NULL THEN
  point:=jsonb_build_object('type','Point','coordinates',jsonb_build_array(row_value->'longitude',row_value->'latitude')); END IF;
 geography:=editorial.catalogue_safe_geography(snapshot,(row_value->>'item_id')::uuid);
 RETURN jsonb_build_object('id',row_value->'entry_id','item_id',row_value->'item_id','service_id',row_value->'service_id',
  'preparation_id',snapshot->'preparation_id','item_version_id',row_value->'item_version_id',
  'service_revision_id',row_value->'service_revision_id','publication_id',row_value->'publication_id',
  'context_key',snapshot->'context_key','row_schema_version',1,'mode',snapshot->'mode',
  'name',row_value->'name','address',row_value->'address','status',row_value->'status','categories',row_value->'categories',
  'place',jsonb_build_object('id',row_value->'place_key','address',row_value->'address','geometry',point),
  'geography',geography,'active_proposals',row_value->'proposal_count');
END $$;

CREATE FUNCTION editorial.catalogue_page(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',skip integer DEFAULT 0,lim integer DEFAULT 50,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; scope_count bigint; counts jsonb; rows jsonb; total bigint;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);
 PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 filters:=editorial.catalogue_filter(filters);
 IF skip IS NULL OR skip<0 OR lim IS NULL OR lim NOT BETWEEN 1 AND 200 OR language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_page'; END IF;
 WITH source AS MATERIALIZED(SELECT r.* FROM editorial.catalogue_rows(mode,preparation,language) r),
 selected AS MATERIALIZED(SELECT * FROM source r WHERE editorial.catalogue_matches(to_jsonb(r),filters))
 SELECT (SELECT count(*) FROM source),count(*),jsonb_build_object('services_total',(SELECT count(*) FROM source),'services_filtered',count(*),
  'services_with_point',count(*) FILTER(WHERE latitude IS NOT NULL AND longitude IS NOT NULL),
  'services_without_point',count(*) FILTER(WHERE latitude IS NULL OR longitude IS NULL),
  'markers',count(DISTINCT place_key) FILTER(WHERE latitude IS NOT NULL AND longitude IS NOT NULL),
  'active_proposals',coalesce(sum(proposal_count),0),'services_with_active_proposals',count(*) FILTER(WHERE proposal_count>0),
  'ready_for_publication',NULL,'blocked_for_publication',NULL)
 INTO scope_count,total,counts FROM selected;
 SELECT coalesce(jsonb_agg(editorial.catalogue_summary(to_jsonb(page),snapshot) ORDER BY page.name,page.entry_id),'[]') INTO rows
 FROM (SELECT * FROM editorial.catalogue_rows(mode,preparation,language) r
  WHERE editorial.catalogue_matches(to_jsonb(r),filters) ORDER BY r.name,r.entry_id LIMIT lim OFFSET skip) page;
 IF octet_length(rows::text)>512*1024*greatest(1,(lim+49)/50) THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='catalogue_page_too_large'; END IF;
 RETURN snapshot||jsonb_build_object('items',rows,'result_counts',counts,
  'coverage',jsonb_build_object('kind',CASE WHEN filters->>'bounds' IS NULL THEN 'page' ELSE 'viewport_page' END,
   'offset',skip,'limit',lim,'total',total,'returned',jsonb_array_length(rows),
   'next_offset',CASE WHEN skip+lim<total THEN skip+lim END,'complete',skip+lim>=total,'bounds',filters->'bounds'));
END $$;

CREATE FUNCTION editorial.catalogue_taxonomy(mode text,preparation uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; value jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 IF mode='trial' THEN
  SELECT jsonb_build_object('categories',payload->'categories','concepts',payload->'concepts') INTO value
  FROM editorial.catalogue_archives WHERE archive='metadata';
 ELSE
  SELECT jsonb_build_object('categories',coalesce(jsonb_agg(jsonb_build_object('code',term_id,'label',name,'axis',axis_code)),'[]'),'concepts','[]'::jsonb)
  INTO value FROM api.public_taxonomy;
 END IF;
 RETURN snapshot||jsonb_build_object('vocabulary',value);
END $$;

CREATE FUNCTION editorial.catalogue_facets(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; result jsonb;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 filters:=editorial.catalogue_filter(filters);
 WITH selected AS MATERIALIZED(SELECT r.* FROM editorial.catalogue_rows(mode,preparation,language) r
  WHERE editorial.catalogue_matches(to_jsonb(r),filters))
 SELECT jsonb_build_object('statuses',coalesce((SELECT jsonb_agg(jsonb_build_object('value',status,'count',n) ORDER BY status) FROM (SELECT status,count(*) n FROM selected GROUP BY status) s),'[]'),
  'categories',coalesce((SELECT jsonb_agg(jsonb_build_object('value',category,'count',n) ORDER BY category) FROM (SELECT category,count(*) n FROM selected CROSS JOIN LATERAL unnest(categories) category GROUP BY category) c),'[]'))
 INTO result;
 RETURN snapshot||jsonb_build_object('facets',result);
END $$;

CREATE FUNCTION editorial.catalogue_detail(mode text,preparation uuid,entry uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb; row_value jsonb; value jsonb; fields jsonb; result jsonb; key text;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,preparation);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 SELECT to_jsonb(r) INTO row_value FROM editorial.catalogue_rows(mode,preparation,language) r WHERE r.entry_id=entry;
 IF row_value IS NULL THEN RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='catalogue_entry_not_found'; END IF;
 IF mode='trial' THEN
  value:=editorial.read_preparation_item(preparation,entry,(row_value->>'item_version_id')::uuid);
  fields:=coalesce(value#>'{original,r2_detail}','{}')||coalesce(value#>'{draft,edits}','{}');
  fields:=fields||jsonb_build_object('name',row_value->'name','address',row_value->'address','operational_status',row_value->'status');
  SELECT coalesce(jsonb_object_agg(k,v),'{}') INTO result FROM jsonb_each(fields) fields(k,v)
   WHERE k IN ('name','description','address','operational_status','phones','contacts','conditions','costs','schedules','prestations');
 ELSE
  result:=api.service_detail(entry,language);
 END IF;
 RETURN snapshot||jsonb_build_object('item',editorial.catalogue_summary(row_value,snapshot),'details',result);
END $$;

DO $$ DECLARE signature text; BEGIN
 FOR signature IN SELECT oid::regprocedure::text FROM pg_proc WHERE pronamespace='editorial'::regnamespace AND proname IN
  ('bump_catalogue_read_revision','catalogue_geo_revision','catalogue_snapshot','check_catalogue_snapshot','catalogue_filter',
   'catalogue_categories','catalogue_active_proposals','catalogue_rows','catalogue_matches','catalogue_safe_geography',
   'catalogue_summary','catalogue_page','catalogue_taxonomy','catalogue_facets','catalogue_detail') LOOP
  EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC',signature);
 END LOOP;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_geo_revision(),editorial.check_catalogue_snapshot(jsonb,jsonb),
 editorial.catalogue_filter(jsonb),editorial.catalogue_categories(jsonb,jsonb),editorial.catalogue_active_proposals(uuid,text),
 editorial.catalogue_rows(text,uuid,text),editorial.catalogue_matches(jsonb,jsonb),editorial.catalogue_safe_geography(jsonb,uuid),
 editorial.catalogue_summary(jsonb,jsonb),editorial.bump_catalogue_read_revision() FROM egi_writer,egi_editorial;
GRANT EXECUTE ON FUNCTION editorial.catalogue_snapshot(text,uuid),
 editorial.catalogue_page(text,uuid,jsonb,jsonb,integer,integer,text),editorial.catalogue_taxonomy(text,uuid,jsonb,text),
 editorial.catalogue_facets(text,uuid,jsonb,jsonb,text),editorial.catalogue_detail(text,uuid,uuid,jsonb,text) TO egi_writer;
COMMIT;
