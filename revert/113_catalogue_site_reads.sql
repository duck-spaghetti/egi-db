BEGIN;
DROP FUNCTION editorial.catalogue_display_fields(jsonb);
ALTER FUNCTION editorial.catalogue_display_before_sites(jsonb) RENAME TO catalogue_display_fields;
DROP FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text);
ALTER FUNCTION editorial.catalogue_taxonomy_before_sites(text,uuid,jsonb,text) RENAME TO catalogue_taxonomy;
GRANT EXECUTE ON FUNCTION editorial.catalogue_taxonomy(text,uuid,jsonb,text) TO egi_writer;
DROP FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text);
ALTER FUNCTION editorial.catalogue_detail_before_sites(text,uuid,uuid,jsonb,text) RENAME TO catalogue_detail;
DROP FUNCTION editorial.catalogue_rows(text,uuid,text);
ALTER FUNCTION editorial.catalogue_rows_before_sites(text,uuid,text) RENAME TO catalogue_rows;
DROP FUNCTION editorial.catalogue_matches(jsonb,jsonb);
ALTER FUNCTION editorial.catalogue_matches_before_sites(jsonb,jsonb) RENAME TO catalogue_matches;
DROP FUNCTION editorial.catalogue_filter(jsonb);
ALTER FUNCTION editorial.catalogue_filter_before_sites(jsonb) RENAME TO catalogue_filter;
DROP FUNCTION editorial.catalogue_row_document(jsonb,text,uuid,text),editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text),editorial.catalogue_site_matches(jsonb,jsonb),editorial.catalogue_canonical_detail(uuid,text,timestamptz,interval);
CREATE OR REPLACE FUNCTION editorial.catalogue_summary(row_value jsonb,snapshot jsonb) RETURNS jsonb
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
  'geography',geography,'active_proposals',row_value->'proposal_count',
  'display_fields',editorial.catalogue_display_fields(row_value));
END $$;
CREATE OR REPLACE FUNCTION editorial.catalogue_page(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',skip integer DEFAULT 0,lim integer DEFAULT 50,language text DEFAULT 'it') RETURNS jsonb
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
GRANT EXECUTE ON FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text) TO egi_writer;
CREATE OR REPLACE FUNCTION editorial.catalogue_facets(mode text,preparation uuid,expected jsonb,filters jsonb DEFAULT '{}',language text DEFAULT 'it') RETURNS jsonb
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
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
