-- Compact fields needed by existing map filters; no original/detail scan.
-- requires: 111_publication_contributors
BEGIN;
CREATE FUNCTION editorial.catalogue_display_fields(row_value jsonb) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE summary jsonb; draft jsonb; mode text; offers jsonb; item uuid:=(row_value->>'item_id')::uuid;
BEGIN
 IF item IS NULL THEN
  SELECT delivery_mode INTO mode FROM data.service_revisions WHERE revision_id=(row_value->>'service_revision_id')::uuid;
  RETURN jsonb_build_object('delivery_mode',mode);
 END IF;
 SELECT c.summary,coalesce(v.draft,h.draft),s.delivery_mode INTO summary,draft,mode
 FROM editorial.preparation_members m LEFT JOIN editorial.preparation_item_origins o USING(item_id)
 JOIN editorial.catalogue_cards c ON c.source_key=coalesce(m.source_key,o.base_source_key)
 LEFT JOIN editorial.catalogue_heads h ON h.source_key=m.source_key
 LEFT JOIN editorial.preparation_work_versions v ON v.item_id=m.item_id AND v.version_id=(row_value->>'item_version_id')::uuid
 JOIN data.service_revisions s ON s.revision_id=coalesce((row_value->>'service_revision_id')::uuid,o.base_revision_id)
 WHERE m.item_id=item;
 SELECT coalesce(jsonb_agg(jsonb_build_object('code',p->>'code','label',p->>'label','need',p->>'category')),'[]') INTO offers
 FROM jsonb_array_elements(coalesce(draft#>'{edits,prestations}',summary#>'{contract,service,prestations}','[]')) p
 WHERE p->>'code' IS NOT NULL;
 RETURN jsonb_build_object('delivery_mode',mode,'primary_category_code',summary#>'{category,code}',
  'organization',summary->'organization','source_names',summary->'sources','offers',offers);
END $$;
REVOKE ALL ON FUNCTION editorial.catalogue_display_fields(jsonb) FROM PUBLIC,egi_writer,egi_editorial;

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

CREATE OR REPLACE FUNCTION editorial.catalogue_taxonomy(mode text,preparation uuid,expected jsonb,language text DEFAULT 'it') RETURNS jsonb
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
  SELECT jsonb_build_object('categories',coalesce(jsonb_agg(jsonb_build_object('code',term_id,'label',api.resolve_text(name_content_id,language)->>'text','axis',axis_code)),'[]'),'concepts','[]'::jsonb)
  INTO value FROM api.public_taxonomy;
 END IF;
 RETURN snapshot||jsonb_build_object('vocabulary',value);
END $$;

UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
