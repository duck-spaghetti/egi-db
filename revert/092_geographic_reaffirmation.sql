BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.geographic_reviews WHERE activity_order IS NOT NULL OR purpose<>'legacy') OR
    EXISTS(SELECT FROM editorial.geographic_decisions WHERE activity_order IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='geographic_reaffirmation_history_present';
 END IF;
END $$;
DROP FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,editorial.geographic_projection,
 editorial.geographic_choice_projection,editorial.geographic_reaffirmation_source,editorial.geographic_review_conflict,editorial.read_item_geography,
 editorial.match_geographic_candidates,editorial.list_geographic_reviews;
ALTER FUNCTION editorial.geographic_start_before_reaffirmation(jsonb,uuid,uuid,jsonb,jsonb,jsonb,uuid) RENAME TO start_geographic_review;
ALTER FUNCTION editorial.geographic_decide_before_reaffirmation(uuid,jsonb,jsonb,jsonb,uuid) RENAME TO decide_geographic_review;
ALTER FUNCTION editorial.geographic_projection_before_reaffirmation(uuid,uuid,uuid) RENAME TO geographic_projection;
ALTER FUNCTION editorial.geographic_item_before_reaffirmation(uuid,uuid) RENAME TO read_item_geography;
ALTER FUNCTION editorial.geographic_list_before_reaffirmation(uuid,uuid,integer,integer) RENAME TO list_geographic_reviews;
GRANT EXECUTE ON FUNCTION editorial.start_geographic_review,editorial.decide_geographic_review,
 editorial.read_item_geography,editorial.list_geographic_reviews TO egi_writer;
DROP INDEX editorial.geographic_doubt_root,editorial.geographic_doubt_item;
ALTER TABLE editorial.geographic_reviews DROP COLUMN purpose,DROP COLUMN activity_order;
ALTER TABLE editorial.geographic_decisions DROP COLUMN activity_order;
DROP SEQUENCE editorial.geographic_activity_order;
COMMIT;
