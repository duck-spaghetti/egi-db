BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.geographic_reviews WHERE binding_id IS NOT NULL)
  OR EXISTS(SELECT FROM editorial.geographic_site_receipts) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_site_history_present'; END IF;
END $$;
DROP FUNCTION editorial.start_geographic_site_review(jsonb,jsonb,jsonb,jsonb,uuid),
 editorial.decide_geographic_site_review(uuid,jsonb,jsonb,jsonb,uuid),
 editorial.read_geographic_site(uuid,uuid,uuid),editorial.read_geographic_site_review(uuid,integer,integer),
 editorial.list_geographic_site_reviews(uuid,uuid,uuid,integer,integer),
 editorial.geographic_site_projection(uuid,uuid,uuid,uuid,uuid,jsonb),editorial.geographic_site_heads(jsonb);
DROP FUNCTION editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid),
 editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid);
ALTER FUNCTION editorial.geographic_start_before_sites(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO start_geographic_review;
ALTER FUNCTION editorial.geographic_decide_before_sites(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO decide_geographic_review;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid),
 editorial.decide_geographic_review(uuid,jsonb,jsonb,jsonb,uuid) TO egi_writer;
DROP TABLE editorial.geographic_site_receipts;
DROP INDEX editorial.geographic_reviews_binding;
ALTER TABLE editorial.geographic_reviews DROP CONSTRAINT geographic_site_target_complete,
 DROP COLUMN binding_id,DROP COLUMN binding_version_id,DROP COLUMN site_id,DROP COLUMN site_version_id;
COMMIT;
