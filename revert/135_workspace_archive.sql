BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM preparation.archive_links) OR EXISTS(SELECT FROM evidence_archive.flow_intents WHERE authority='workspace') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='workspace_archive_populated'; END IF;
END $$;
DROP FUNCTION preparation.fail_extraction(uuid,text,jsonb);
DROP FUNCTION preparation.start_extraction(uuid);
DROP FUNCTION preparation.flow_status(uuid);
DROP FUNCTION preparation.begin_acquisition(uuid,bigint,uuid,jsonb),preparation.complete_acquisition(uuid,jsonb),
 preparation.read_acquisition(uuid,uuid),preparation.request_extraction(uuid,uuid,bigint,uuid,jsonb),
 preparation.complete_extraction(uuid,jsonb),preparation.fail_extraction(uuid,text),preparation.archive_writer();
DROP TABLE preparation.archive_links;
DROP FUNCTION preparation.check_archive_link_input();
ALTER TABLE preparation.inputs ALTER COLUMN original_bytes SET NOT NULL;
ALTER TABLE preparation.edition_members ALTER COLUMN original SET NOT NULL;
COMMIT;
