-- Preserve freshly created private binding identities; inherited sites still use B115 mapping.
BEGIN;
ALTER FUNCTION editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid) RENAME TO commit_sites_before_owned_identity;
REVOKE ALL ON FUNCTION editorial.commit_sites_before_owned_identity(uuid,uuid,uuid,jsonb,jsonb,text,uuid) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.normalise_private_sites(item uuid,sites jsonb) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog,pg_temp AS $$
DECLARE site jsonb; owned jsonb:='[]';
BEGIN
 IF item IS NULL OR jsonb_typeof(sites) IS DISTINCT FROM 'array' OR jsonb_array_length(sites)>200 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_owned_site_write'; END IF;
 FOR site IN SELECT value FROM jsonb_array_elements(sites) LOOP
  IF site->>'target_kind' IS DISTINCT FROM 'derived' OR site->>'location_id' IS NOT NULL
   OR site->>'owner_item_id' IS NOT NULL AND site->>'owner_item_id' IS DISTINCT FROM item::text THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='invalid_private_site_owner'; END IF;
  IF site->>'owner_item_id' IS NULL THEN
   IF site ? 'origin' OR site#>>'{geography,latitude}' IS NOT NULL OR site#>>'{geography,longitude}' IS NOT NULL THEN
    RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unowned_private_site_requires_review'; END IF;
   site:=site||jsonb_build_object('owner_item_id',item);
  END IF;
  owned:=owned||jsonb_build_array(site);
 END LOOP;
 RETURN owned;
END $$;
REVOKE ALL ON FUNCTION editorial.normalise_private_sites(uuid,jsonb) FROM PUBLIC,egi_writer,egi_editorial;
CREATE FUNCTION editorial.commit_preparation_sites(pid uuid,item uuid,expected uuid,sites jsonb,next_draft jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb;
BEGIN
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 IF context->>'target_kind'='derived' THEN sites:=editorial.normalise_private_sites(item,sites); END IF;
 RETURN editorial.commit_sites_before_owned_identity(pid,item,expected,sites,next_draft,note,rkey);
END $$;
REVOKE ALL ON FUNCTION editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid) FROM PUBLIC,egi_writer,egi_editorial;
COMMIT;
