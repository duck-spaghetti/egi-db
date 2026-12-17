BEGIN;
-- Reject before changing any function when retained site-specific state would be lost.
DO $$ BEGIN
 IF EXISTS(SELECT FROM data.service_place_details) OR EXISTS(SELECT FROM data.service_places GROUP BY revision_id HAVING count(*)>1)
  OR EXISTS(SELECT FROM editorial.preparation_work_versions WHERE draft ? 'sites') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='owned_site_history_retained'; END IF;
END $$;
CREATE OR REPLACE FUNCTION editorial.local_geographic_actor(location uuid,writing boolean) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE actor uuid; bound editorial.local_request_context; context jsonb; session editorial.local_sessions;
BEGIN
 IF access.editorial_login() THEN RETURN preparation.actor(); END IF;
 actor:=editorial.local_operator_actor();
 SELECT * INTO bound FROM editorial.local_request_context WHERE transaction_id=pg_current_xact_id_if_assigned();
 SELECT * INTO session FROM editorial.local_sessions WHERE token_hash=bound.token_hash;
 IF bound.transaction_id IS NULL OR bound.purpose<>'geography' OR (writing AND NOT bound.mutation)
  OR session.epoch IS DISTINCT FROM (SELECT epoch FROM editorial.local_operator)
  OR session.instance_id IS DISTINCT FROM (SELECT instance_id FROM editorial.local_operator)
  OR session.expires_at<=clock_timestamp() THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_scope_required'; END IF;
 PERFORM editorial.library_authorize(bound.preparation_id,CASE WHEN writing THEN 'edit' ELSE 'read' END,writing);
 context:=editorial.resolve_preparation_item(bound.preparation_id,bound.item_id,NULL,'read');
 IF ((writing OR location IS NOT NULL) AND (context->>'canonical_write_allowed'='false' OR context->>'source_key' IS NULL))
  OR (location IS NOT NULL AND (context->>'location_id')::uuid IS DISTINCT FROM location) THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='local_geographic_target_denied'; END IF;
 RETURN actor;
END $$;

DROP FUNCTION editorial.write_preparation_site_geography(uuid,uuid,uuid,uuid,uuid,uuid,text,jsonb,jsonb,uuid);
DROP FUNCTION editorial.validate_site_geography(jsonb);
DROP FUNCTION editorial.remap_site_components(jsonb,jsonb);
DROP FUNCTION editorial.read_preparation_site_impact(uuid,uuid,uuid,uuid,uuid,uuid,text);
DROP FUNCTION editorial.save_preparation_sites(uuid,uuid,uuid,jsonb,text,uuid);
DROP FUNCTION editorial.authorize_site_receipt(uuid,uuid,jsonb);
DROP FUNCTION editorial.commit_preparation_sites(uuid,uuid,uuid,jsonb,jsonb,text,uuid);
DROP FUNCTION editorial.resolve_preparation_site(uuid,uuid,uuid,uuid,uuid,uuid,text);
DROP FUNCTION editorial.read_preparation_item(uuid,uuid,uuid);
DROP FUNCTION editorial.read_preparation_sites(uuid,uuid,uuid);
ALTER FUNCTION editorial.read_item_before_sites(uuid,uuid,uuid) RENAME TO read_preparation_item;
DROP FUNCTION editorial.resolve_preparation_item(uuid,uuid,uuid,text);
ALTER FUNCTION editorial.resolve_item_before_sites(uuid,uuid,uuid,text) RENAME TO resolve_preparation_item;
DROP FUNCTION editorial.revision_body(uuid);
ALTER FUNCTION editorial.revision_body_before_sites(uuid) RENAME TO revision_body;
DELETE FROM governance.revision_extensions WHERE code='95_service_sites';
DROP FUNCTION governance.save_service_sites(uuid,uuid,text,jsonb,jsonb,text);
DROP FUNCTION editorial.validate_site_fields(jsonb);
DROP TABLE data.service_place_details;
ALTER TABLE data.service_places DROP CONSTRAINT service_places_pkey;
ALTER TABLE data.service_places ADD PRIMARY KEY(revision_id);
GRANT EXECUTE ON FUNCTION editorial.read_preparation_item(uuid,uuid,uuid),editorial.resolve_preparation_item(uuid,uuid,uuid,text) TO egi_writer;
GRANT EXECUTE ON FUNCTION editorial.revision_body(uuid) TO egi_editorial;
COMMIT;
