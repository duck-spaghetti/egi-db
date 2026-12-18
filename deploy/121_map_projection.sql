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

CREATE FUNCTION editorial.catalogue_map_root_sites(pid uuid,raw jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE item uuid:=(raw->>'entry_id')::uuid;revision uuid:=(raw->>'item_version_id')::uuid;
 site jsonb;geo jsonb;point jsonb;result jsonb:='[]';location record;
BEGIN
 PERFORM editorial.library_authorize(pid);
 IF NOT EXISTS(SELECT FROM editorial.preparation_members m JOIN editorial.catalogue_heads h USING(source_key)
  WHERE m.preparation_id=pid AND m.item_id=item AND h.revision_id=revision) THEN
  RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='catalogue_item_changed'; END IF;
 IF to_regprocedure('editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb)') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_site_projection_unavailable'; END IF;
 FOR site IN SELECT v FROM jsonb_array_elements(raw->'places') t(v) LOOP
  SELECT coalesce(l.revision_id,p.revision_id) site_version,coalesce(n.original_text,site->>'address','') label
  INTO STRICT location FROM data.service_places p LEFT JOIN data.service_place_details d USING(revision_id,component_id)
  LEFT JOIN governance.working_heads h ON h.entity_id=p.location_id
  LEFT JOIN data.location_revisions l ON l.revision_id=coalesce(d.location_revision_id,h.revision_id)
  LEFT JOIN i18n.content_units n ON n.content_id=l.name_content_id
  WHERE p.revision_id=revision AND p.component_id=(site->>'binding_id')::uuid;
  -- Same owned B115 body/fence, A095 decides state. No current civic certainty is inferred.
  geo:=editorial.geographic_site_projection(pid,item,(site->>'binding_id')::uuid,(site->>'site_id')::uuid,location.site_version,
   jsonb_build_object('latitude',site#>'{geometry,coordinates,1}','longitude',site#>'{geometry,coordinates,0}',
    'address',site->'address','address_fingerprint',preparation.digest(jsonb_build_object('address',site->'address'))));
  geo:=editorial.catalogue_map_geography(geo,false);
  point:=CASE WHEN geo->>'latitude' IS NOT NULL AND geo->>'longitude' IS NOT NULL THEN
   jsonb_build_object('type','Point','coordinates',jsonb_build_array(geo->'longitude',geo->'latitude')) END;
  result:=result||jsonb_build_array(site||jsonb_build_object('binding_version_id',revision,
   'site_version_id',location.site_version,'label',location.label,'geography',geo,'geometry',point));
 END LOOP;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_map_root_sites(uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial,egi_library_operator;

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

CREATE FUNCTION editorial.catalogue_map_rows(mode text,pid uuid,expected jsonb,language text DEFAULT 'it') RETURNS SETOF jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE snapshot jsonb;raw jsonb;sites jsonb;site jsonb;envelope jsonb;geo jsonb;point jsonb;namespace text;display jsonb;plain boolean:=false;
BEGIN
 snapshot:=editorial.catalogue_snapshot(mode,pid);PERFORM editorial.check_catalogue_snapshot(expected,snapshot);
 IF language IS NULL OR language !~ '^[a-z]{2}(-[A-Z]{2})?$' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_catalogue_language'; END IF;
 IF mode='trial' THEN plain:=editorial.catalogue_plain_root(pid); END IF;
 FOR raw IN SELECT v FROM editorial.catalogue_filter_documents(mode,pid,language) v ORDER BY v->>'name',v->>'entry_id' LOOP
  IF plain THEN
   sites:=editorial.catalogue_map_root_sites(pid,raw);
  ELSIF mode='trial' THEN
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
