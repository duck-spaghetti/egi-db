BEGIN;
SELECT report_id,preparation_id,item_id,viewed_version_id,source_key,cm_revision_id,private_version_id,message,submitted_by,submitted_at,request_key,fingerprint
 FROM editorial.private_item_reports WHERE false;
DO $$ BEGIN
 IF has_table_privilege('egi_writer','editorial.private_item_reports','SELECT,INSERT,UPDATE,DELETE')
  OR has_function_privilege('egi_writer','editorial.private_report_context(uuid,uuid,boolean)','EXECUTE')
  OR NOT has_function_privilege('egi_writer','editorial.submit_private_item_report(uuid,uuid,uuid,text,uuid)','EXECUTE')
  OR NOT EXISTS(SELECT FROM pg_trigger WHERE tgrelid='editorial.private_item_reports'::regclass AND tgname='private_item_reports_immutable') THEN
  RAISE EXCEPTION 'private report boundary not installed'; END IF;
END $$;
ROLLBACK;
