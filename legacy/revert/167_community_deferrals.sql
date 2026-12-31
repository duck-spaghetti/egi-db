BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM community.deferrals) THEN RAISE EXCEPTION 'retained_deferrals'; END IF;
END $$;
DROP TABLE community.deferrals;
COMMIT;
