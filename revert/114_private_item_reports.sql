BEGIN;
DO $$ BEGIN IF EXISTS(SELECT FROM editorial.private_item_reports) THEN
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='private_reports_not_empty'; END IF; END $$;
DROP FUNCTION editorial.list_private_item_reports(uuid,uuid,integer,integer);
DROP FUNCTION editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid);
DROP FUNCTION editorial.private_report_context(uuid,uuid,boolean);
DROP TABLE editorial.private_item_reports;
COMMIT;
