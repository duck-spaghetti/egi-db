BEGIN;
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
  'geography',geography,'active_proposals',row_value->'proposal_count');
END $$;

DROP FUNCTION editorial.catalogue_display_fields(jsonb);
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
  SELECT jsonb_build_object('categories',coalesce(jsonb_agg(jsonb_build_object('code',term_id,'label',name,'axis',axis_code)),'[]'),'concepts','[]'::jsonb)
  INTO value FROM api.public_taxonomy;
 END IF;
 RETURN snapshot||jsonb_build_object('vocabulary',value);
END $$;

UPDATE editorial.catalogue_read_revisions SET data_revision=data_revision+1;
COMMIT;
