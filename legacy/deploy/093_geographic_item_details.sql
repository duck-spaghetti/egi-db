-- Restricted geographical detail; no broad table grants or extra session.
BEGIN;
CREATE FUNCTION editorial.read_geographic_item_details(preparation uuid,item uuid,version uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE resolved jsonb; owned jsonb; service uuid; revision uuid; location uuid;
 places jsonb:='[]'; addresses jsonb:='[]'; published jsonb:='[]'; source_places jsonb:='[]'; result jsonb;
BEGIN
 resolved:=editorial.resolve_preparation_item(preparation,item,NULL,'read');
 owned:=editorial.read_preparation_item(preparation,item,version);
 -- These are retained source claims, never owned locations or a permission to
 -- write the bootstrap's first canonical place on behalf of every source site.
 IF jsonb_typeof(owned#>'{original,preview_places}')='array' THEN
  SELECT coalesce(jsonb_agg(jsonb_build_object('key',p->'key','name',p->'name','latitude',p->'latitude',
   'longitude',p->'longitude','address',p->'address','source_only',true) ORDER BY n),'[]') INTO source_places
   FROM jsonb_array_elements(owned#>'{original,preview_places}') WITH ORDINALITY AS claim(p,n);
 END IF;
 IF resolved->>'target_kind' IS DISTINCT FROM 'derived' THEN
  service:=(owned->>'canonical_service_id')::uuid;
  revision:=(owned->>'canonical_revision_id')::uuid;
  IF service IS NULL OR NOT EXISTS(SELECT FROM data.service_revisions WHERE revision_id=revision AND entity_id=service) THEN
   RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='geographic_item_binding_changed'; END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object('location_id',p.location_id,
   'location_work_revision_id',w.revision_id,'location_public_revision_id',h.revision_id,
   'latitude',l.latitude,'longitude',l.longitude) ORDER BY p.location_id),'[]') INTO places
   FROM data.service_places p LEFT JOIN governance.working_heads w ON w.entity_id=p.location_id
   LEFT JOIN governance.published_heads h ON h.entity_id=p.location_id
   LEFT JOIN data.location_revisions l ON l.revision_id=w.revision_id WHERE p.revision_id=revision;
  IF jsonb_array_length(places)=1 THEN location:=(places#>>'{0,location_id}')::uuid; END IF;
  SELECT coalesce(jsonb_agg(jsonb_build_object('location_id',p.location_id,'address_id',a.component_id,
   'formatted',a.formatted,'line1',a.line1,'municipality',a.locality,'country',a.country_code,
   'location_revision_id',a.revision_id) ORDER BY p.location_id,a.component_id),'[]') INTO addresses
   FROM data.service_places p JOIN governance.working_heads w ON w.entity_id=p.location_id
   JOIN data.addresses a ON a.revision_id=w.revision_id WHERE p.revision_id=revision;
  SELECT coalesce(jsonb_agg(jsonb_build_object('location_id',p.location_id,'location_revision_id',l.revision_id,
   'latitude',l.latitude,'longitude',l.longitude) ORDER BY p.location_id),'[]') INTO published
   FROM governance.published_heads s JOIN data.service_places p ON p.revision_id=s.revision_id
   JOIN governance.published_heads h ON h.entity_id=p.location_id JOIN data.location_revisions l ON l.revision_id=h.revision_id
   WHERE s.entity_id=service;
 END IF;
 result:=jsonb_build_object('schema_version',1,'preparation_id',preparation,'item_id',item,
  'item_version_id',owned->'item_version_id','target_kind',resolved->'target_kind','service_id',service,
  'location_id',location,'places',places,'addresses',addresses,'public_points',published,
  'source_places',source_places,'selection_required',jsonb_array_length(places)>1 OR jsonb_array_length(source_places)>1);
 IF octet_length(result::text)>524288 THEN
  RAISE EXCEPTION USING ERRCODE='54000',MESSAGE='geographic_item_details_too_large'; END IF;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION editorial.read_geographic_item_details(uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION editorial.read_geographic_item_details(uuid,uuid,uuid) TO egi_writer;
COMMIT;
