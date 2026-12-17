BEGIN;
DROP FUNCTION editorial.catalogue_detail(text,uuid,uuid,jsonb,text);
ALTER FUNCTION editorial.catalogue_detail_before_published_sites(text,uuid,uuid,jsonb,text) RENAME TO catalogue_detail;
DROP FUNCTION editorial.catalogue_owned_sites(text,uuid,uuid,uuid,text);
ALTER FUNCTION editorial.catalogue_sites_before_published(text,uuid,uuid,uuid,text) RENAME TO catalogue_owned_sites;
DROP FUNCTION editorial.catalogue_filter(jsonb);
ALTER FUNCTION editorial.catalogue_filter_before_published(jsonb) RENAME TO catalogue_filter;
DROP FUNCTION editorial.catalogue_site_matches(jsonb,jsonb);
ALTER FUNCTION editorial.catalogue_site_matches_before_published(jsonb,jsonb) RENAME TO catalogue_site_matches;
DROP FUNCTION editorial.catalogue_map_published_prestations(jsonb,text),editorial.catalogue_released_alias(text,text,text,text);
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
UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1,vocabulary_revision=vocabulary_revision+1;
COMMIT;
