BEGIN;
DO $$ BEGIN
 IF EXISTS(SELECT FROM editorial.private_report_classifications) OR EXISTS(SELECT FROM editorial.private_report_events) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='private_report_management_retained'; END IF;
END $$;
DROP FUNCTION editorial.list_managed_private_reports(uuid,uuid,integer,integer);
DROP FUNCTION editorial.manage_private_report(uuid,uuid,integer,text,jsonb,uuid,text,uuid);
DROP FUNCTION editorial.read_private_report_management(uuid,uuid,integer,integer);
DROP FUNCTION editorial.private_report_current(uuid);
DROP FUNCTION editorial.submit_classified_private_report(uuid,uuid,uuid,text,jsonb,uuid);
DROP FUNCTION editorial.private_report_classification(uuid,uuid,uuid,jsonb);
DROP FUNCTION editorial.private_report_management_context(uuid,uuid,boolean);
DROP TABLE editorial.private_report_events;
DROP TABLE editorial.private_report_classifications;
COMMIT;
