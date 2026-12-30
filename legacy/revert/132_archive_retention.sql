BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM evidence_archive.uses) OR EXISTS(SELECT FROM evidence_archive.suppressions) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_retention_populated'; END IF; END $$;
DROP FUNCTION evidence_archive.read_acquisition(uuid,uuid,uuid);
ALTER FUNCTION evidence_archive.read_acquisition_before_retention(uuid,uuid,uuid) RENAME TO read_acquisition;
DROP FUNCTION evidence_archive.finish_write(uuid,jsonb,jsonb);
ALTER FUNCTION evidence_archive.finish_write_before_uses(uuid,jsonb,jsonb) RENAME TO finish_write;
GRANT EXECUTE ON FUNCTION evidence_archive.finish_write(uuid,jsonb,jsonb) TO egi_archive_writer;
DROP FUNCTION evidence_archive.use_acquisition(uuid,text,text,boolean),evidence_archive.retention_plan();
DROP TABLE evidence_archive.uses,evidence_archive.suppressions;
COMMIT;
