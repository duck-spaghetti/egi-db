BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.private_report_bundles) OR EXISTS(SELECT FROM editorial.private_report_entry_events) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='contextual_reports_not_empty'; END IF;
END $$;
DROP FUNCTION editorial.decide_private_report_entry(uuid,uuid,integer,integer,text,text,uuid);
DROP FUNCTION editorial.list_contextual_private_reports(uuid,uuid,integer,integer);
DROP FUNCTION editorial.read_contextual_private_report(uuid,uuid,integer,integer);
DROP FUNCTION editorial.submit_contextual_private_report(uuid,uuid,uuid,jsonb,uuid);
DROP FUNCTION editorial.list_private_report_entry_events(uuid,uuid,integer,integer,integer);
DROP FUNCTION editorial.private_report_entry_history(uuid,integer,integer,integer);
DROP FUNCTION editorial.map_report_targets(uuid,uuid,uuid,uuid);
DROP FUNCTION editorial.map_report_value(text,jsonb);
DROP TABLE editorial.private_report_entry_events,editorial.private_report_bundles;
COMMIT;
