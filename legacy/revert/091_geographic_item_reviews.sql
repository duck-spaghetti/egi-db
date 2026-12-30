BEGIN;
-- Retained editorial history is not disposable migration scaffolding.
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.geographic_reviews WHERE service_id IS NULL) OR
    EXISTS(SELECT FROM editorial.geographic_applications) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_derived_history_present';
 END IF;
END $$;
DROP FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.read_geographic_review,editorial.read_item_geography,editorial.geographic_civic_evidence,editorial.list_geographic_reviews;
ALTER FUNCTION editorial.geographic_root_start(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO start_geographic_review;
ALTER FUNCTION editorial.geographic_root_decide(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO decide_geographic_review;
ALTER FUNCTION editorial.geographic_root_read(uuid,integer,integer) RENAME TO read_geographic_review;
ALTER FUNCTION editorial.geographic_root_item(uuid,uuid) RENAME TO read_item_geography;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.read_geographic_review,editorial.read_item_geography TO egi_writer;
DROP TABLE editorial.geographic_applications;
DROP INDEX editorial.geographic_reviews_item;
ALTER TABLE editorial.geographic_reviews DROP CONSTRAINT geographic_subject_kind;
ALTER TABLE editorial.geographic_reviews ALTER COLUMN source_key SET NOT NULL,ALTER COLUMN service_id SET NOT NULL;
ALTER TABLE editorial.geographic_decisions ALTER COLUMN service_revision_id SET NOT NULL;
COMMIT;
