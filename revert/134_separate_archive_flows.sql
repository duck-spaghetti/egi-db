BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM evidence_archive.flow_intents) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='archive_flows_populated'; END IF;
END $$;
DROP FUNCTION evidence_archive.start_extraction(uuid);
DROP FUNCTION evidence_archive.flow_status(uuid);
DROP FUNCTION evidence_archive.begin_acquisition(uuid,uuid,jsonb),
 evidence_archive.complete_acquisition(uuid,jsonb),evidence_archive.request_extraction(uuid,uuid,uuid,jsonb),
 evidence_archive.complete_extraction(uuid,jsonb),evidence_archive.fail_extraction(uuid,text);
DROP FUNCTION evidence_archive.flow_content(text,jsonb),evidence_archive.validate_flow_ref(jsonb),
 evidence_archive.validate_flow_metadata(jsonb),evidence_archive.flow_intent(uuid,text,uuid,uuid,text,jsonb);
DROP TABLE evidence_archive.flow_intents;
COMMIT;
