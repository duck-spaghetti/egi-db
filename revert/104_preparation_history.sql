BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.preparation_recovery_previews) OR EXISTS(SELECT FROM editorial.preparation_recovery_origins) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='recovery_history_retained'; END IF;
END $$;
DROP FUNCTION editorial.read_preparation_item_lineage(uuid,uuid,uuid);
DROP FUNCTION editorial.read_preparation_recovery_origins(uuid,uuid,uuid);
DROP FUNCTION editorial.confirm_preparation_recovery(uuid,uuid,uuid,uuid,text,text,uuid);
DROP FUNCTION editorial.prepare_preparation_recovery(uuid,uuid,uuid,jsonb,uuid);
DROP FUNCTION editorial.read_preparation_recovery_preview(uuid,uuid,uuid);
DROP FUNCTION editorial.compare_preparation_item_versions(uuid,uuid,uuid,uuid);
DROP FUNCTION editorial.preparation_version_fields(uuid,uuid,uuid);
DROP FUNCTION editorial.preparation_recovery_geography_current(uuid,uuid,jsonb);
DROP FUNCTION editorial.preparation_history_geography(uuid,uuid,uuid,uuid);
DROP FUNCTION editorial.list_preparation_item_versions(uuid,uuid,integer,integer);
DROP FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid);
ALTER FUNCTION editorial.save_sites_before_history(uuid,uuid,uuid,jsonb,text,uuid) RENAME TO save_preparation_sites;
GRANT EXECUTE ON FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid) TO egi_writer;
DROP FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid);
ALTER FUNCTION editorial.read_sites_before_history(uuid,uuid,uuid) RENAME TO read_preparation_sites;
GRANT EXECUTE ON FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid) TO egi_writer;
CREATE OR REPLACE FUNCTION editorial.commit_preparation_sites(pid uuid,item uuid,expected uuid,sites jsonb,next_draft jsonb,note text,rkey uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE context jsonb;
BEGIN
 context:=editorial.resolve_preparation_item(pid,item,expected,'edit');
 IF context->>'target_kind'='derived' THEN sites:=editorial.normalise_private_sites(item,sites); END IF;
 RETURN editorial.commit_sites_before_owned_identity(pid,item,expected,sites,next_draft,note,rkey);
END $$;
DROP FUNCTION editorial.preparation_sites_body(jsonb,jsonb,text,text);
DROP TABLE editorial.preparation_recovery_origins;
DROP TABLE editorial.preparation_recovery_sources;
DROP TABLE editorial.preparation_recovery_previews;
COMMIT;
