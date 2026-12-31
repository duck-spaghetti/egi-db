BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM evidence_archive.intents) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_populated_revert_refused'; END IF; END $$;
DROP FUNCTION evidence_archive.finish_extraction(uuid,jsonb),evidence_archive.resolve_cm(uuid,text,text),evidence_archive.read_acquisition(uuid,uuid,uuid),
 evidence_archive.finish_write(uuid,jsonb,jsonb),evidence_archive.register_content(text,text,bigint,text,text,text,text),
 evidence_archive.begin_write(uuid,uuid,jsonb),evidence_archive.writer();
DROP TABLE evidence_archive.intents;
COMMIT;
