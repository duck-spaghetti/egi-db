BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM evidence_archive.acquisitions) OR EXISTS(SELECT FROM evidence_archive.contents) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_populated_revert_refused'; END IF;
END $$;
DROP SCHEMA evidence_archive CASCADE;
-- Cluster role is deliberately retained; another database may use it.
COMMIT;
